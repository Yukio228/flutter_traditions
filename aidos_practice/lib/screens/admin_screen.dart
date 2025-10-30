import 'package:flutter/material.dart';
import '../db/database_helper.dart';


class AdminScreen extends StatefulWidget {
  final String username;
  final String role;

  const AdminScreen({super.key, required this.username, required this.role});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}


class _AdminScreenState extends State<AdminScreen> {
  List<Tradition> _traditions = [];

  @override
  void initState() {
    super.initState();
    _loadTraditions();
  }

  Future<void> _loadTraditions() async {
    final data = await DatabaseHelper.instance.getAllTraditions();
    setState(() {
      _traditions = data;
    });
  }

  Future<void> _addTradition() async {
    final titleController = TextEditingController();
    final descController = TextEditingController();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Добавить традицию'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Название')),
            TextField(controller: descController, decoration: const InputDecoration(labelText: 'Описание')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
          TextButton(
            onPressed: () async {
              final newTradition = Tradition(
                title: titleController.text.trim(),
                description: descController.text.trim(),
                imagePath: 'assets/images/kazakh_traditions.jpg',
              );
              await DatabaseHelper.instance.insertTradition(newTradition);
              Navigator.pop(context);
              _loadTraditions();
            },
            child: const Text('Добавить'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteTradition(int id) async {
    await DatabaseHelper.instance.deleteTradition(id);
    _loadTraditions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Админ-панель'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _addTradition,
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: _traditions.length,
        itemBuilder: (context, index) {
          final t = _traditions[index];
          return ListTile(
            title: Text(t.title),
            subtitle: Text(t.description),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteTradition(t.id!),
            ),
          );
        },
      ),
    );
  }
}
