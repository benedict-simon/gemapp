import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../../providers/transaction_provider.dart';
import '../../db/database_helper.dart';
import '../../models/transaction_model.dart';

class ExportImportScreen extends StatefulWidget {
  const ExportImportScreen({super.key});

  @override
  State<ExportImportScreen> createState() => _ExportImportScreenState();
}

class _ExportImportScreenState extends State<ExportImportScreen> {
  bool _isLoading = false;
  String? _statusMessage;
  bool _isError = false;

  void _setStatus(String msg, {bool error = false}) {
    setState(() {
      _statusMessage = msg;
      _isError = error;
      _isLoading = false;
    });
  }

  // EXPORT
  Future<void> _export() async {
    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    try {
      final permission = await Permission.manageExternalStorage.request();
      if (!permission.isGranted) {
        final fallback = await Permission.storage.request();
        if (!fallback.isGranted) {
          _setStatus('Storage permission denied.', error: true);
          return;
        }
      }

      final all = await DatabaseHelper.instance.getAllTransactions();
      final jsonList = all.map((t) => t.toMap()).toList();
      final jsonString = jsonEncode(jsonList);

      final dir = Directory('/storage/emulated/0/Download');
      if (!await dir.exists()) {
        _setStatus('Downloads folder not found.', error: true);
        return;
      }

      final file = File('${dir.path}/gemapp_backup.json');
      await file.writeAsString(jsonString);

      _setStatus('Exported to Downloads/gemapp_backup.json');
    } catch (e) {
      _setStatus('Export failed: $e', error: true);
    }
  }

  // IMPORT
  Future<void> _import(bool merge) async {
    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result == null || result.files.single.path == null) {
        _setStatus('No file selected.', error: true);
        return;
      }

      final file = File(result.files.single.path!);
      final jsonString = await file.readAsString();
      final jsonList = jsonDecode(jsonString) as List<dynamic>;

      final transactions = jsonList
          .map((m) => TransactionModel.fromMap(Map<String, dynamic>.from(m)))
          .toList();

      final db = DatabaseHelper.instance;

      if (!merge) {
        // REPLACE — wipe then insert
        final existing = await db.getAllTransactions();
        for (final t in existing) {
          await db.deleteTransaction(t.id!);
        }
      }

      for (final t in transactions) {
        // INSERT WITHOUT ID so SQLite assigns a new one
        await db.insertTransaction(TransactionModel(
          type: t.type,
          customerName: t.customerName,
          total: t.total,
          createdAt: t.createdAt,
          paidAt: t.paidAt,
          status: t.status,
          printType: t.printType,
          gcashType: t.gcashType,
          charge: t.charge,
          description: t.description,
        ));
      }

      if (!mounted) return;
      context.read<TransactionProvider>().loadAll();
      _setStatus(
          '${transactions.length} transactions ${merge ? 'merged' : 'imported'} successfully.');
    } catch (e) {
      _setStatus('Import failed: $e', error: true);
    }
  }

  void _confirmImport(bool merge) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(merge ? 'Merge Data' : 'Replace Data'),
        content: Text(merge
            ? 'This will add all transactions from the file on top of your existing data. Continue?'
            : 'This will DELETE all your current transactions and replace them with the file\'s data. This cannot be undone. Continue?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _import(merge);
            },
            child: Text(
              merge ? 'Merge' : 'Replace',
              style: TextStyle(
                  color: merge ? const Color(0xFF1565C0) : Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Export / Import')),
      backgroundColor: const Color(0xFFF5F5F5),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // EXPORT SECTION
            const _CardLabel(label: 'EXPORT'),
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Save all transactions to a JSON file in your Downloads folder.',
                      style:
                          TextStyle(fontSize: 13, color: Colors.black54),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _export,
                        icon: const Icon(Icons.download_outlined),
                        label: const Text('Export to Downloads'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1565C0),
                          foregroundColor: Colors.white,
                          padding:
                              const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // IMPORT SECTION
            const _CardLabel(label: 'IMPORT'),
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pick a gemapp_backup.json file to restore or transfer data.',
                      style:
                          TextStyle(fontSize: 13, color: Colors.black54),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed:
                                _isLoading ? null : () => _confirmImport(true),
                            icon: const Icon(Icons.merge_outlined),
                            label: const Text('Merge'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF1565C0),
                              side: const BorderSide(
                                  color: Color(0xFF1565C0)),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isLoading
                                ? null
                                : () => _confirmImport(false),
                            icon: const Icon(Icons.restore_outlined),
                            label: const Text('Replace'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // STATUS MESSAGE
            if (_isLoading)
              const Center(child: CircularProgressIndicator()),
            if (_statusMessage != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _isError
                      ? Colors.red.withOpacity(0.08)
                      : Colors.green.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _isError
                        ? Colors.red.withOpacity(0.3)
                        : Colors.green.withOpacity(0.3),
                  ),
                ),
                child: Text(
                  _statusMessage!,
                  style: TextStyle(
                    color: _isError ? Colors.red : Colors.green,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CardLabel extends StatelessWidget {
  final String label;
  const _CardLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.black45,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}