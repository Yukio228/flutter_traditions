import 'package:flutter/material.dart';
import '../db/database_helper.dart';

class HomeScreen extends StatefulWidget {
  final String username;
  final String role;

  const HomeScreen({
    Key? key,
    required this.username,
    required this.role,
  }) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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

  Future<void> _deleteTradition(int id) async {
    await DatabaseHelper.instance.deleteTradition(id);
    _loadTraditions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Добро пожаловать, ${widget.username}!'),
      ),
      body: _traditions.isEmpty
          ? const Center(child: Text('Нет традиций.'))
          : ListView.builder(
        itemCount: _traditions.length,
        itemBuilder: (context, index) {
          final t = _traditions[index];
          return ListTile(
            leading: Image.asset(t.imagePath, width: 60, height: 60),
            title: Text(t.title),
            subtitle: Text(t.description),
            trailing: widget.role == 'admin'
                ? IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteTradition(t.id!),
            )
                : null,
          );
        },
      ),
    );
  }
}
