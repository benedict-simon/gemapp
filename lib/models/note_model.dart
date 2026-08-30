import 'dart:convert';

class NoteModel {
  final int? id;
  final String title;
  final String content;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime editedAt;

  NoteModel({
    this.id,
    required this.title,
    required this.content,
    required this.tags,
    required this.createdAt,
    required this.editedAt,
  });

  // FIRST TAG IS MAIN TAG
  String? get mainTag => tags.isNotEmpty ? tags.first : null;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'tags': jsonEncode(tags),
      'created_at': createdAt.toIso8601String(),
      'edited_at': editedAt.toIso8601String(),
    };
  }

  factory NoteModel.fromMap(Map<String, dynamic> map) {
    return NoteModel(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      tags: List<String>.from(jsonDecode(map['tags'] ?? '[]')),
      createdAt: DateTime.parse(map['created_at']),
      editedAt: DateTime.parse(map['edited_at']),
    );
  }

  NoteModel copyWith({
    int? id,
    String? title,
    String? content,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? editedAt,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      editedAt: editedAt ?? this.editedAt,
    );
  }
}