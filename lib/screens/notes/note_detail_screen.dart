import 'package:flutter/material.dart';
import '../../db/database_helper.dart';
import '../../models/note_model.dart';
import '../../utils/helpers.dart';

class NoteDetailScreen extends StatefulWidget {
  final NoteModel? existing;
  const NoteDetailScreen({super.key, this.existing});

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late List<String> _tags;
  bool _hasChanges = false;

  bool get _isEdit => widget.existing != null;

  // AVAILABLE TAGS
  static const _availableTags = [
  // PRINT RELATED
    'PRINT', 'XEROX', 'BINDING', 'SCANNING',
    // GCASH RELATED
    'GCASH', 'CASH-IN', 'CASH-OUT',
    // GASTOS RELATED
    'GASTOS', 'SUPPLIES', 'UTILITIES', 'FOOD', 'COKE-SAKTO',
    // BUSINESS RELATED
    'CUSTOMER', 'REMINDER', 'IMPORTANT', 'FOLLOW-UP', 'PENDING',
    // GENERAL
    'GENERAL', 'PERSONAL', 'OTHER',
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleController = TextEditingController(text: e?.title ?? '');
    _contentController = TextEditingController(text: e?.content ?? '');
    _tags = List<String>.from(e?.tags ?? []);

    _titleController.addListener(() => setState(() => _hasChanges = true));
    _contentController.addListener(() => setState(() => _hasChanges = true));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  // WORD COUNT
  int get _wordCount {
    final text = _contentController.text.trim();
    if (text.isEmpty) return 0;
    return text.split(RegExp(r'\s+')).length;
  }

  void _toggleTag(String tag) {
    setState(() {
      _hasChanges = true;
      if (_tags.contains(tag)) {
        _tags.remove(tag);
      } else {
        _tags.add(tag);
      }
    });
  }

  Color _tagColor(String tag) {
  switch (tag) {
    case 'PRINT':
    case 'XEROX':
    case 'BINDING':
    case 'SCANNING':
      return kPrintColor;
    case 'GCASH':
    case 'CASH-IN':
      return kCashIn;
    case 'CASH-OUT':
      return kCashOut;
    case 'GASTOS':
    case 'SUPPLIES':
    case 'UTILITIES':
    case 'FOOD':
    case 'COKE-SAKTO':
      return kGastosColor;
    case 'IMPORTANT':
    case 'FOLLOW-UP':
    case 'PENDING':
      return kUnpaid;
    case 'CUSTOMER':
    case 'REMINDER':
      return kAccent;
    default:
      return kPrimary;
  }
}

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty && content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Note is empty.')),
      );
      return;
    }

    if (_wordCount > 500) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Note exceeds 500 words.')),
      );
      return;
    }

    final now = DateTime.now();

    if (_isEdit) {
      final updated = widget.existing!.copyWith(
        title: title,
        content: content,
        tags: _tags,
        editedAt: now,
      );
      await DatabaseHelper.instance.updateNote(updated);
    } else {
      final note = NoteModel(
        title: title,
        content: content,
        tags: _tags,
        createdAt: now,
        editedAt: now,
      );
      await DatabaseHelper.instance.insertNote(note);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  Future<bool> _onWillPop() async {
    if (!_hasChanges) return true;
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Discard Changes?'),
        content: const Text('You have unsaved changes.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep Editing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEdit ? 'Edit Note' : 'New Note'),
          actions: [
            TextButton(
              onPressed: _save,
              child: const Text(
                'Save',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFFF5F5F5),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // DATES
              if (_isEdit) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Created ${formatDateTime(widget.existing!.createdAt)}',
                      style: const TextStyle(
                          fontSize: 11, color: Colors.black38),
                    ),
                    Text(
                      'Edited ${formatDateTime(widget.existing!.editedAt)}',
                      style: const TextStyle(
                          fontSize: 11, color: Colors.black38),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],

              // TAGS
              const Text('Tags',
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: Colors.black54,
                      letterSpacing: 0.8)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _availableTags.map((tag) {
                  final selected = _tags.contains(tag);
                  final color = _tagColor(tag);
                  final isMain = _tags.isNotEmpty && _tags.first == tag;
                  return GestureDetector(
                    onTap: () => _toggleTag(tag),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: selected
                            ? color
                            : color.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: color,
                          width: isMain ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isMain) ...[
                            const Icon(Icons.star,
                                size: 10, color: Colors.white),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            tag,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: selected ? Colors.white : color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              
              const SizedBox(height: 16),

              // TITLE
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 4),
                  child: TextField(
                    controller: _titleController,
                    textCapitalization: TextCapitalization.sentences,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Title',
                      border: InputBorder.none,
                      hintStyle: TextStyle(color: Colors.black26),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // CONTENT
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _contentController,
                        textCapitalization: TextCapitalization.sentences,
                        maxLines: null,
                        minLines: 8,
                        style: const TextStyle(fontSize: 14, height: 1.6),
                        decoration: const InputDecoration(
                          hintText: 'Write your note here...',
                          border: InputBorder.none,
                          hintStyle: TextStyle(color: Colors.black26),
                        ),
                      ),
                      // WORD COUNT
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8, top: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '$_wordCount / 500 words',
                              style: TextStyle(
                                fontSize: 11,
                                color: _wordCount > 500
                                    ? Colors.red
                                    : Colors.black38,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}