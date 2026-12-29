import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(
      MaterialApp(
        title: 'Notes',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.orange),
        home: const HomeScreen(),
      ),
    );

/// Model class with JSON serialization.
class Note {
  Note({
    required this.title,
    required this.body,
    required this.time,
    this.pinned = false,
    this.done = false,
  });

  String title;
  String body;
  DateTime time;
  bool pinned;
  bool done;

  Map<String, dynamic> toJson() => {
        'title': title,
        'body': body,
        'time': time.toIso8601String(),
        'pinned': pinned,
        'done': done,
      };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
        title: json['title'] as String,
        body: json['body'] as String,
        time: DateTime.parse(json['time'] as String),
        pinned: json['pinned'] as bool,
        done: json['done'] as bool,
      );
}

String stamp(DateTime t) =>
    '${t.day}/${t.month}/${t.year} ${t.hour}:${t.minute.toString().padLeft(2, '0')}';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Note> notes = [];
  String query = '';
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('notes');
      if (saved != null) {
        notes = [
          for (final item in jsonDecode(saved) as List)
            Note.fromJson(item as Map<String, dynamic>),
        ];
      }
    } catch (e) {
      debugPrint('Could not load notes: $e');
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'notes',
        jsonEncode([for (final n in notes) n.toJson()]),
      );
    } catch (e) {
      debugPrint('Could not save notes: $e');
    }
  }

  void change(VoidCallback action) {
    setState(action);
    save();
  }

  // Creates a new note, or updates the one passed in.
  Future<void> edit([Note? note]) async {
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (_) => EditScreen(note: note)),
    );
    if (result == null) return;
    change(() {
      if (note == null) {
        notes.insert(0, result);
      } else {
        note
          ..title = result.title
          ..body = result.body
          ..time = result.time;
      }
    });
  }

  List<Note> get visible {
    final q = query.toLowerCase();
    final found = notes.where((n) =>
        n.title.toLowerCase().contains(q) || n.body.toLowerCase().contains(q));
    // Pinned notes are listed first.
    return [
      ...found.where((n) => n.pinned),
      ...found.where((n) => !n.pinned),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final list = visible;
    return Scaffold(
      appBar: AppBar(title: const Text('My Notes')),
      floatingActionButton: loading
          ? null
          : FloatingActionButton(
              onPressed: () => edit(),
              tooltip: 'Add note',
              child: const Icon(Icons.add),
            ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search notes',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) => setState(() => query = v),
                  ),
                ),
                Expanded(
                  child: list.isEmpty
                      ? const Center(child: Text('No notes found'))
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 80),
                          itemCount: list.length,
                          itemBuilder: (context, i) => tile(list[i]),
                        ),
                ),
              ],
            ),
    );
  }

  Widget tile(Note note) {
    return ListTile(
      key: ObjectKey(note),
      onTap: () => edit(note),
      leading: Checkbox(
        value: note.done,
        onChanged: (v) => change(() => note.done = v!),
      ),
      title: Text(
        note.title,
        style: TextStyle(
          decoration: note.done ? TextDecoration.lineThrough : null,
        ),
      ),
      subtitle: Text(
        '${note.body}\n${stamp(note.time)}',
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(note.pinned ? Icons.push_pin : Icons.push_pin_outlined),
            tooltip: 'Pin note',
            onPressed: () => change(() => note.pinned = !note.pinned),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: 'Delete note',
            onPressed: () => change(() => notes.remove(note)),
          ),
        ],
      ),
    );
  }
}

class EditScreen extends StatefulWidget {
  const EditScreen({super.key, this.note});

  final Note? note;

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  final formKey = GlobalKey<FormState>();
  late final titleInput = TextEditingController(text: widget.note?.title);
  late final bodyInput = TextEditingController(text: widget.note?.body);

  @override
  void dispose() {
    titleInput.dispose();
    bodyInput.dispose();
    super.dispose();
  }

  void submit() {
    if (!formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Note(
        title: titleInput.text.trim(),
        body: bodyInput.text.trim(),
        time: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.note == null ? 'New Note' : 'Edit Note'),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: titleInput,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter a title' : null,
            ),
            TextFormField(
              controller: bodyInput,
              decoration: const InputDecoration(labelText: 'Note'),
              minLines: 4,
              maxLines: 10,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: submit, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
