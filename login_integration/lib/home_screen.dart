import 'package:flutter/material.dart';

import 'auth_screen.dart';
import 'services/api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.name, required this.userId});

  final String name;
  final int userId;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List items = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final res =
        await ApiService.send('GET', 'transactions?userId=${widget.userId}');
    if (!mounted) return;

    if (res['success'] == true) {
      setState(() => items = res['data']);
    } else {
      showMessage(res['message']);
    }
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // Add aur Edit dono ke liye
  Future<void> openForm([Map? item]) async {
    final title = TextEditingController(text: item?['Title']);
    final amount = TextEditingController(text: item?['Amount']?.toString());
    bool income = item?['Type'] == 'income';

    final save = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialog) => AlertDialog(
          title: Text(item == null ? 'Add' : 'Edit'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              TextField(
                controller: amount,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Amount'),
              ),
              SwitchListTile(
                title: const Text('Income'),
                value: income,
                onChanged: (v) => setDialog(() => income = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (save != true || !mounted) return;

    final value = double.tryParse(amount.text);
    if (title.text.trim().isEmpty || value == null) {
      showMessage('Sahi title aur amount likhein');
      return;
    }

    final res = await ApiService.send(
      item == null ? 'POST' : 'PUT',
      item == null ? 'transactions' : 'transactions/${item['Id']}',
      {
        'userId': widget.userId,
        'title': title.text.trim(),
        'amount': value,
        'type': income ? 'income' : 'expense',
      },
    );
    if (!mounted) return;

    if (res['success'] != true) showMessage(res['message']);
    load();
  }

  Future<void> delete(int id) async {
    final res = await ApiService.send(
        'DELETE', 'transactions/$id?userId=${widget.userId}');
    if (!mounted) return;

    if (res['success'] != true) showMessage(res['message']);
    load();
  }

  @override
  Widget build(BuildContext context) {
    num balance = 0;
    for (final t in items) {
      balance += t['Type'] == 'income' ? t['Amount'] : -t['Amount'];
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome, ${widget.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const AuthScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Balance: Rs $balance',
                style: const TextStyle(fontSize: 24)),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, i) {
                final t = items[i];
                return ListTile(
                  title: Text(t['Title']),
                  subtitle: Text('${t['Type']} - Rs ${t['Amount']}'),
                  onTap: () => openForm(t),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => delete(t['Id']),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}