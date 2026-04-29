import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

enum Priority { tinggi, sedang, rendah }
enum Category { kuliah, pribadi, belanja, lainnya }

class TodoItem {
  String id;
  String title;
  String? note;
  bool isDone;
  Priority priority;
  Category category;

  TodoItem({
    required this.id,
    required this.title,
    this.note,
    this.isDone = false,
    this.priority = Priority.sedang,
    this.category = Category.lainnya,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'note': note,
    'isDone': isDone,
    'priority': priority.index,
    'category': category.index,
  };

  factory TodoItem.fromJson(Map<String, dynamic> json) => TodoItem(
    id: json['id'],
    title: json['title'],
    note: json['note'],
    isDone: json['isDone'],
    priority: Priority.values[json['priority']],
    category: Category.values[json['category']],
  );
}

class StatefulPage extends StatefulWidget {
  const StatefulPage({super.key});

  @override
  State<StatefulPage> createState() => _StatefulPageState();
}

class _StatefulPageState extends State<StatefulPage> {
  List<TodoItem> _todos = [];
  bool _isLoading = true;
  String _filterCategory = 'Semua';
  Category _selectedCategory = Category.kuliah;
  Priority _selectedPriority = Priority.sedang;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTodos();
  }

  Future<void> _loadTodos() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? savedData = prefs.getString('todos');
      if (savedData != null) {
        final List<dynamic> decoded = jsonDecode(savedData);
        setState(() {
          _todos = decoded.map((e) => TodoItem.fromJson(e)).toList();
        });
      }
    } catch (e) {
      debugPrint('Error load: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveTodos() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'todos', jsonEncode(_todos.map((e) => e.toJson()).toList()));
  }

  // ── Helper warna & label ─────────────────────────────────

  Color _priorityColor(Priority p) {
    switch (p) {
      case Priority.tinggi: return const Color(0xFFFF6B6B);
      case Priority.sedang: return const Color(0xFFFFB74D);
      case Priority.rendah: return const Color(0xFF69F0AE);
    }
  }

  String _priorityLabel(Priority p) {
    switch (p) {
      case Priority.tinggi: return 'Tinggi';
      case Priority.sedang: return 'Sedang';
      case Priority.rendah: return 'Rendah';
    }
  }

  Color _categoryColor(Category c) {
    switch (c) {
      case Category.kuliah:  return const Color(0xFF7C4DFF);
      case Category.pribadi: return const Color(0xFF03DAC6);
      case Category.belanja: return const Color(0xFFFFB74D);
      case Category.lainnya: return Colors.grey;
    }
  }

  String _categoryLabel(Category c) {
    switch (c) {
      case Category.kuliah:  return 'Kuliah';
      case Category.pribadi: return 'Pribadi';
      case Category.belanja: return 'Belanja';
      case Category.lainnya: return 'Lainnya';
    }
  }

  List<TodoItem> get _filteredTodos {
    if (_filterCategory == 'Semua') return _todos;
    return _todos
        .where((t) => _categoryLabel(t.category) == _filterCategory)
        .toList();
  }

  int get _doneCount => _todos.where((t) => t.isDone).length;

  // ── setState 1: Toggle selesai ───────────────────────────
  void _toggleDone(String id) {
    setState(() {
      final todo = _todos.firstWhere((t) => t.id == id);
      todo.isDone = !todo.isDone;
    });
    _saveTodos();
  }

  // ── setState 2: Hapus tugas ──────────────────────────────
  void _deleteTodo(String id) {
    setState(() => _todos.removeWhere((t) => t.id == id));
    _saveTodos();
  }

  // ── setState 3: Tambah tugas ─────────────────────────────
  void _addTodo() {
    if (_titleController.text.trim().isEmpty) return;
    setState(() {
      _todos.insert(
        0,
        TodoItem(
          id: DateTime.now().toString(),
          title: _titleController.text.trim(),
          note: _noteController.text.trim().isEmpty
              ? null
              : _noteController.text.trim(),
          priority: _selectedPriority,
          category: _selectedCategory,
        ),
      );
      _titleController.clear();
      _noteController.clear();
      _selectedPriority = Priority.sedang;
      _selectedCategory = Category.kuliah;
    });
    _saveTodos();
    Navigator.pop(context);
  }

  void _showAddSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1E2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 20, right: 20, top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Tambah Tugas Baru',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                // ── WIDGET 7: TextField - Judul ──────────────
                TextField(
                  controller: _titleController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Judul tugas...',
                    hintStyle: const TextStyle(color: Colors.white38),
                    filled: true,
                    fillColor: const Color(0xFF12121A),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon:
                    const Icon(Icons.title, color: Color(0xFF7C4DFF)),
                  ),
                ),
                const SizedBox(height: 12),

                // ── WIDGET 8: TextField - Catatan ────────────
                TextField(
                  controller: _noteController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Catatan (opsional)...',
                    hintStyle: const TextStyle(color: Colors.white38),
                    filled: true,
                    fillColor: const Color(0xFF12121A),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon:
                    const Icon(Icons.note, color: Color(0xFF03DAC6)),
                  ),
                ),
                const SizedBox(height: 16),

                const Text('Prioritas',
                    style:
                    TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 8),
                Row(
                  children: Priority.values.map((p) {
                    final isSelected = _selectedPriority == p;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        // ── setState 4: Pilih prioritas ────────
                        onTap: () {
                          setModalState(() => _selectedPriority = p);
                          setState(() => _selectedPriority = p);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? _priorityColor(p).withValues(alpha: 0.2)
                                : const Color(0xFF12121A),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected
                                  ? _priorityColor(p)
                                  : Colors.white24,
                            ),
                          ),
                          child: Text(
                            _priorityLabel(p),
                            style: TextStyle(
                              color: isSelected
                                  ? _priorityColor(p)
                                  : Colors.white54,
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                const Text('Kategori',
                    style:
                    TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 8),
                Row(
                  children: Category.values.map((c) {
                    final isSelected = _selectedCategory == c;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        // ── setState 5: Pilih kategori ─────────
                        onTap: () {
                          setModalState(() => _selectedCategory = c);
                          setState(() => _selectedCategory = c);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? _categoryColor(c).withValues(alpha: 0.2)
                                : const Color(0xFF12121A),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected
                                  ? _categoryColor(c)
                                  : Colors.white24,
                            ),
                          ),
                          child: Text(
                            _categoryLabel(c),
                            style: TextStyle(
                              color: isSelected
                                  ? _categoryColor(c)
                                  : Colors.white54,
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _addTodo,
                    icon: const Icon(Icons.add, color: Colors.white),
                    label: const Text('Tambah Tugas',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7C4DFF),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF12121A),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF7C4DFF)),
        ),
      );
    }

    final filtered = _filteredTodos;
    final categories = ['Semua','Kuliah','Pribadi','Belanja','Lainnya'];

    return Scaffold(
      backgroundColor: const Color(0xFF12121A),

      // ── WIDGET 1: AppBar ─────────────────────────────────
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E2E),
        title: const Text(
          'My Tasks',
          style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C4DFF).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF7C4DFF)),
                ),
                child: Text(
                  '$_doneCount/${_todos.length} selesai',
                  style: const TextStyle(
                      color: Color(0xFF7C4DFF),
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),

      body: Column(
        children: [

          // ── WIDGET 2: Container - Progress Bar ───────────
          Container(
            color: const Color(0xFF1E1E2E),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _todos.isEmpty
                          ? 'Belum ada tugas'
                          : _doneCount == _todos.length
                          ? 'Semua selesai!'
                          : '${_todos.length - _doneCount} tugas tersisa',
                      style: const TextStyle(
                          color: Colors.white54, fontSize: 12),
                    ),
                    Text(
                      '${_todos.isEmpty ? 0 : (_doneCount / _todos.length * 100).toInt()}%',
                      style: const TextStyle(
                          color: Color(0xFF7C4DFF),
                          fontSize: 12,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: _todos.isEmpty
                        ? 0
                        : _doneCount / _todos.length,
                    minHeight: 8,
                    backgroundColor: Colors.white12,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF7C4DFF)),
                  ),
                ),
              ],
            ),
          ),

          // ── WIDGET 3: ListView horizontal - Filter ───────
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final cat = categories[index];
                final isSelected = _filterCategory == cat;
                return GestureDetector(
                  // ── setState: Ganti filter aktif ───────────
                  onTap: () => setState(() => _filterCategory = cat),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding:
                    const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF7C4DFF)
                          : const Color(0xFF1E1E2E),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(
                        cat,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : Colors.white54,
                          fontSize: 13,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // ── WIDGET 4: Expanded + ListView - Daftar Tugas ─
          Expanded(
            child: filtered.isEmpty
                ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined,
                      color: Colors.white24, size: 64),
                  SizedBox(height: 12),
                  Text('Belum ada tugas di sini',
                      style: TextStyle(
                          color: Colors.white38, fontSize: 15)),
                  SizedBox(height: 6),
                  Text('Tap + untuk menambahkan tugas baru',
                      style: TextStyle(
                          color: Colors.white24, fontSize: 12)),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final todo = filtered[index];
                return Dismissible(
                  key: Key(todo.id),
                  direction: DismissDirection.endToStart,
                  // ── setState: Swipe hapus ──────────────
                  onDismissed: (_) => _deleteTodo(todo.id),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.delete_outline,
                        color: Colors.red),
                  ),

                  // ── WIDGET 5: Card - Item Tugas ────────
                  child: Card(
                    color: const Color(0xFF1E1E2E),
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: todo.isDone
                            ? Colors.white12
                            : _priorityColor(todo.priority)
                            .withValues(alpha: 0.3),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [

                          // ── WIDGET 6: GestureDetector - Checkbox ──
                          GestureDetector(
                            // ── setState: Toggle selesai ───
                            onTap: () => _toggleDone(todo.id),
                            child: AnimatedContainer(
                              duration: const Duration(
                                  milliseconds: 200),
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: todo.isDone
                                    ? const Color(0xFF7C4DFF)
                                    : Colors.transparent,
                                border: Border.all(
                                  color: todo.isDone
                                      ? const Color(0xFF7C4DFF)
                                      : Colors.white38,
                                  width: 2,
                                ),
                                borderRadius:
                                BorderRadius.circular(6),
                              ),
                              child: todo.isDone
                                  ? const Icon(Icons.check,
                                  color: Colors.white,
                                  size: 16)
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 14),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  todo.title,
                                  style: TextStyle(
                                    color: todo.isDone
                                        ? Colors.white38
                                        : Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    decoration: todo.isDone
                                        ? TextDecoration
                                        .lineThrough
                                        : null,
                                    decorationColor:
                                    Colors.white38,
                                  ),
                                ),
                                if (todo.note != null) ...[
                                  const SizedBox(height: 4),
                                  Text(todo.note!,
                                      style: const TextStyle(
                                          color: Colors.white38,
                                          fontSize: 12)),
                                ],
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets
                                          .symmetric(
                                          horizontal: 8,
                                          vertical: 3),
                                      decoration: BoxDecoration(
                                        color: _priorityColor(
                                            todo.priority)
                                            .withValues(
                                            alpha: 0.15),
                                        borderRadius:
                                        BorderRadius.circular(
                                            6),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(Icons.flag,
                                              color: _priorityColor(
                                                  todo.priority),
                                              size: 11),
                                          const SizedBox(width: 4),
                                          Text(
                                            _priorityLabel(
                                                todo.priority),
                                            style: TextStyle(
                                              color: _priorityColor(
                                                  todo.priority),
                                              fontSize: 11,
                                              fontWeight:
                                              FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets
                                          .symmetric(
                                          horizontal: 8,
                                          vertical: 3),
                                      decoration: BoxDecoration(
                                        color: _categoryColor(
                                            todo.category)
                                            .withValues(
                                            alpha: 0.15),
                                        borderRadius:
                                        BorderRadius.circular(
                                            6),
                                      ),
                                      child: Text(
                                        _categoryLabel(
                                            todo.category),
                                        style: TextStyle(
                                          color: _categoryColor(
                                              todo.category),
                                          fontSize: 11,
                                          fontWeight:
                                          FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.white24, size: 20),
                            // ── setState: Hapus tugas ──────
                            onPressed: () =>
                                _deleteTodo(todo.id),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      // ── WIDGET 8: FloatingActionButton - Buka Form ───────
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddSheet,
        backgroundColor: const Color(0xFF7C4DFF),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Tambah Tugas',
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}