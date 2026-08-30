import 'package:flutter/material.dart';
import '../../db/database_helper.dart';
import '../../models/note_model.dart';
import '../../utils/helpers.dart';
import 'note_detail_screen.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<NoteModel> _notes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    final notes = await DatabaseHelper.instance.getAllNotes();
    setState(() {
      _notes = notes;
      _loading = false;
    });
  }

  Future<void> _openNote({NoteModel? note}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NoteDetailScreen(existing: note),
      ),
    );
    _loadNotes();
  }

  Future<void> _deleteNote(NoteModel note) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Note'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await DatabaseHelper.instance.deleteNote(note.id!);
      _loadNotes();
    }
  }

  Color _tagColor(String tag) {
    switch (tag.toUpperCase()) {
      case 'PRINT':
      case 'XEROX':
        return kPrintColor;
      case 'GCASH':
      case 'CASH-IN':
        return kCashIn;
      case 'CASH-OUT':
        return kCashOut;
      case 'GASTOS':
        return kGastosColor;
      default:
        return kPrimary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
      ),
      backgroundColor: const Color(0xFFF5F5F5),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _notes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.note_outlined,
                          size: 56, color: Colors.black26),
                      const SizedBox(height: 12),
                      const Text('No notes yet.',
                          style: TextStyle(
                              color: Colors.black38, fontSize: 14)),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () => _openNote(),
                        icon: const Icon(Icons.add),
                        label: const Text('Add Note'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(
                      vertical: 10, horizontal: 12),
                  itemCount: _notes.length,
                  itemBuilder: (context, i) {
                    final note = _notes[i];
                    final mainTag = note.mainTag;
                    final tagColor =
                        mainTag != null ? _tagColor(mainTag) : kPrimary;

                    return Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      margin: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _openNote(note: note),
                        onLongPress: () => _deleteNote(note),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  // MAIN TAG
                                  if (mainTag != null) ...[
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: tagColor.withOpacity(0.12),
                                        borderRadius:
                                            BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        mainTag,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: tagColor,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                  // EXTRA TAG COUNT
                                  if (note.tags.length > 1)
                                    Text(
                                      '+${note.tags.length - 1} more',
                                      style: const TextStyle(
                                          fontSize: 10,
                                          color: Colors.black38),
                                    ),
                                  const Spacer(),
                                  const Icon(Icons.chevron_right,
                                      color: Colors.black26, size: 18),
                                ],
                              ),
                              const SizedBox(height: 8),

                              // TITLE
                              Text(
                                note.title.isEmpty ? '(No title)' : note.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),

                              // CONTENT PREVIEW
                              Text(
                                note.content,
                                style: const TextStyle(
                                    fontSize: 13, color: Colors.black54),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),

                              // DATES
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Created ${formatDate(note.createdAt)}',
                                    style: const TextStyle(
                                        fontSize: 10,
                                        color: Colors.black38),
                                  ),
                                  Text(
                                    'Edited ${formatDate(note.editedAt)}',
                                    style: const TextStyle(
                                        fontSize: 10,
                                        color: Colors.black38),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: _notes.isEmpty
          ? null
          : FloatingActionButton(
              onPressed: () => _openNote(),
              backgroundColor: kPrimary,
              foregroundColor: Colors.white,
              shape: const CircleBorder(),
              child: const Icon(Icons.add),
            ),
    );
  }
}