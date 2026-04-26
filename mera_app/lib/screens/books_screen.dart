import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../main.dart';
import '../providers/store.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import 'package:uuid/uuid.dart';

// ══════════════════════════════════════════════════════════
// BOOKS SCREEN
// ══════════════════════════════════════════════════════════
class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  List<Book> _books = [];

  @override
  void initState() { super.initState(); _load(); }
  void _load() => setState(() => _books = Store.getBooks());

  void _openEditor({Book? book}) {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => _BookEditor(book: book, onSave: (b) async {
        if (book == null) {
          _books.add(b);
        } else {
          final i = _books.indexWhere((x) => x.id == b.id);
          if (i >= 0) _books[i] = b;
        }
        await Store.saveBooks(_books);
        _load();
      }),
    ));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(children: [
              const Text('📖 Meri Kitab', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const Spacer(),
              Text('${_books.length} books', style: const TextStyle(color: AppColors.muted, fontSize: 13)),
            ]),
          ),
          Expanded(
            child: _books.isEmpty
              ? const EmptyState(emoji: '📖', text: 'Koi kitab nahi', sub: '+ se nayi kitab shuru karo')
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _books.length,
                  itemBuilder: (_, i) {
                    final b = _books[i];
                    final color = AppColors.spineColors[i % AppColors.spineColors.length];
                    return AppCard(
                      onTap: () => _openEditor(book: b),
                      child: Row(children: [
                        Container(width: 6, height: 56, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(b.title.isEmpty ? 'Untitled' : b.title,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 3),
                          Text('${b.wordCount.toString()} words · ${DateFormat('d MMM yyyy').format(DateTime.fromMillisecondsSinceEpoch(b.updatedAt))}',
                            style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                        ])),
                        const Icon(Icons.chevron_right, color: AppColors.muted),
                      ]),
                    );
                  },
                ),
          ),
        ]),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditor(),
        backgroundColor: AppColors.accent2,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }
}

// ── Book Editor ───────────────────────────────────────────────────────────────
class _BookEditor extends StatefulWidget {
  final Book? book;
  final Function(Book) onSave;
  const _BookEditor({this.book, required this.onSave});

  @override
  State<_BookEditor> createState() => _BookEditorState();
}

class _BookEditorState extends State<_BookEditor> {
  late TextEditingController _titleCtrl;
  late TextEditingController _bodyCtrl;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.book?.title ?? '');
    _bodyCtrl  = TextEditingController(text: widget.book?.body ?? '');
    _bodyCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() { _titleCtrl.dispose(); _bodyCtrl.dispose(); super.dispose(); }

  int get _wordCount {
    final t = _bodyCtrl.text.trim();
    return t.isEmpty ? 0 : t.split(RegExp(r'\s+')).length;
  }

  Future<void> _save() async {
    final b = Book(
      id: widget.book?.id ?? const Uuid().v4(),
      title: _titleCtrl.text.trim().isEmpty ? 'Untitled' : _titleCtrl.text.trim(),
      body: _bodyCtrl.text,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await widget.onSave(b);
    setState(() => _saved = true);
    if (mounted) showToast(context, 'Kitab save ho gayi! 📖');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.accent), onPressed: () => Navigator.pop(context)),
        title: TextField(
          controller: _titleCtrl,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.text),
          decoration: const InputDecoration.collapsed(hintText: 'Kitab ka naam...', hintStyle: TextStyle(color: AppColors.muted)),
        ),
        actions: [
          TextButton(onPressed: _save, child: const Text('Save ✓', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700))),
        ],
      ),
      body: Column(children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _bodyCtrl,
              maxLines: null, expands: true,
              style: const TextStyle(fontSize: 16, color: AppColors.text, height: 1.75),
              decoration: const InputDecoration.collapsed(
                hintText: 'Apni kahani yahan likho...\n\nAaj se shuru karo — ek lafz, ek jumla, ek duniya...',
                hintStyle: TextStyle(color: AppColors.muted),
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: AppColors.surface,
          child: Text(
            '$_wordCount words · ${_bodyCtrl.text.length} characters',
            style: const TextStyle(fontSize: 11, color: AppColors.muted),
          ),
        ),
      ]),
    );
  }
}

// ══════════════════════════════════════════════════════════
// NOTES SCREEN
// ══════════════════════════════════════════════════════════
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  List<Note> _notes = [];

  @override
  void initState() { super.initState(); _load(); }
  void _load() => setState(() => _notes = Store.getNotes());

  void _openEditor({Note? note}) {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => _NoteEditor(note: note, onSave: (n) async {
        if (note == null) {
          _notes.add(n);
        } else {
          final i = _notes.indexWhere((x) => x.id == n.id);
          if (i >= 0) _notes[i] = n;
        }
        await Store.saveNotes(_notes);
        _load();
      }, onDelete: note == null ? null : (id) async {
        _notes.removeWhere((x) => x.id == id);
        await Store.saveNotes(_notes);
        _load();
      }),
    ));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(children: [
              const Text('🔒 Private Notes', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const Spacer(),
              Text('${_notes.length} notes', style: const TextStyle(color: AppColors.muted, fontSize: 13)),
            ]),
          ),
          Expanded(
            child: _notes.isEmpty
              ? const EmptyState(emoji: '🔒', text: 'Koi note nahi', sub: '+ se naya note banao')
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _notes.length,
                  itemBuilder: (_, i) {
                    final n = _notes[i];
                    return GestureDetector(
                      onTap: () => _openEditor(note: n),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Container(width: 3, height: 36, decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(2))),
                            const SizedBox(width: 10),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(n.title.isEmpty ? 'Untitled' : n.title,
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                              Text(n.body.isEmpty ? '...' : n.body,
                                maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                            ])),
                            const Icon(Icons.lock, size: 14, color: AppColors.muted),
                          ]),
                          const SizedBox(height: 8),
                          Text(DateFormat('d MMM yyyy').format(DateTime.fromMillisecondsSinceEpoch(n.updatedAt)),
                            style: const TextStyle(fontSize: 10, color: AppColors.muted)),
                        ]),
                      ),
                    );
                  },
                ),
          ),
        ]),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditor(),
        backgroundColor: AppColors.accent2,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }
}

// ── Note Editor ───────────────────────────────────────────────────────────────
class _NoteEditor extends StatefulWidget {
  final Note? note;
  final Function(Note) onSave;
  final Function(String)? onDelete;
  const _NoteEditor({this.note, required this.onSave, this.onDelete});

  @override
  State<_NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<_NoteEditor> {
  late TextEditingController _titleCtrl;
  late TextEditingController _bodyCtrl;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.note?.title ?? '');
    _bodyCtrl  = TextEditingController(text: widget.note?.body ?? '');
  }

  @override
  void dispose() { _titleCtrl.dispose(); _bodyCtrl.dispose(); super.dispose(); }

  Future<void> _save() async {
    final n = Note(
      id: widget.note?.id ?? const Uuid().v4(),
      title: _titleCtrl.text.trim().isEmpty ? 'Untitled' : _titleCtrl.text.trim(),
      body: _bodyCtrl.text,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await widget.onSave(n);
    if (mounted) { showToast(context, 'Note save ho gaya! 🔒'); Navigator.pop(context); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.accent), onPressed: () => Navigator.pop(context)),
        title: TextField(
          controller: _titleCtrl,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.text),
          decoration: const InputDecoration.collapsed(hintText: 'Note ka title...', hintStyle: TextStyle(color: AppColors.muted)),
        ),
        actions: [
          if (widget.onDelete != null)
            IconButton(icon: const Icon(Icons.delete_outline, color: AppColors.red), onPressed: () {
              widget.onDelete!(widget.note!.id);
              Navigator.pop(context);
            }),
          TextButton(onPressed: _save, child: const Text('Save ✓', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700))),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: TextField(
          controller: _bodyCtrl,
          maxLines: null, expands: true,
          style: const TextStyle(fontSize: 15, color: AppColors.text, height: 1.75),
          decoration: const InputDecoration.collapsed(
            hintText: 'Apni personal baat yahan likho...\n\nYeh sirf aapke liye hai 🔒',
            hintStyle: TextStyle(color: AppColors.muted),
          ),
        ),
      ),
    );
  }
}
