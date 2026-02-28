import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Мои Заметки',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const NotesScreen(),
    );
  }
}


class Note {
  int id;
  String text;

  Note({required this.id, required this.text});
}


class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {

  final List<Note> _notes = [];

  final TextEditingController _controller = TextEditingController();

  int _nextId = 1;

  int? _editingId;

  void _saveNote() {
    final text = _controller.text.trim();

    if (text.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите текст заметки')),
      );
      return;
    }

    setState(() {
      if (_editingId == null) {

        _notes.add(Note(id: _nextId++, text: text));
      } else {
        final noteIndex = _notes.indexWhere((note) => note.id == _editingId);
        if (noteIndex != -1) {
          _notes[noteIndex].text = text;
        }
        _editingId = null;
      }
      
      _controller.clear();
    });
  }

  void _editNote(Note note) {
    setState(() {
      _controller.text = note.text;
      _editingId = note.id;
    });
  }

  void _deleteNote(int id) {
    setState(() {
      _notes.removeWhere((note) => note.id == id);
    });
    
    if (_editingId == id) {
      setState(() {
        _editingId = null;
        _controller.clear();
      });
    }
  }

  void _cancelEdit() {
    setState(() {
      _editingId = null;
      _controller.clear();
    });
  }

  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editingId == null ? 'Новая заметка' : 'Редактирование'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Введите текст заметки',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _saveNote,
                  child: Text(_editingId == null ? 'Сохранить' : 'OK'),
                ),
              ],
            ),
            

            if (_editingId != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: TextButton(
                  onPressed: _cancelEdit,
                  child: const Text('Отменить редактирование'),
                ),
              ),

            const Divider(height: 30),

            Expanded(
              child: _notes.isEmpty
                  ? const Center(child: Text('Заметок пока нет'))
                  : ListView.builder(
                      itemCount: _notes.length,
                      itemBuilder: (context, index) {
                        final note = _notes[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            title: Text(note.text),
                            subtitle: Text('ID: ${note.id}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () => _editNote(note),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _deleteNote(note.id),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}