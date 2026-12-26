import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'services/api_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  bool isLogin = true;
  bool loading = false;

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> submit() async {
    if (email.text.isEmpty ||
        password.text.isEmpty ||
        (!isLogin && name.text.isEmpty)) {
      showMessage('Tamam fields bharein');
      return;
    }

    setState(() => loading = true);

    final data = await ApiService.send('POST', isLogin ? 'login' : 'register', {
      'name': name.text.trim(),
      'email': email.text.trim(),
      'password': password.text,
    });
    if (!mounted) return;
    setState(() => loading = false);

    if (data['success'] != true) {
      showMessage(data['message']);
    } else if (isLogin) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomeScreen(
            name: '${data['user']['Name']}',
            userId: data['user']['UserID'],
          ),
        ),
      );
    } else {
      showMessage(data['message']);
      setState(() => isLogin = true);
    }
  }

  Widget field(TextEditingController controller, String label, IconData icon,
      {bool hide = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        obscureText: hide,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.account_circle, size: 90, color: Colors.indigo),
              Text(
                isLogin ? 'Welcome Back' : 'Create Account',
                style:
                    const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              if (!isLogin) field(name, 'Name', Icons.person),
              field(email, 'Email', Icons.email),
              field(password, 'Password', Icons.lock, hide: true),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: loading ? null : submit,
                  child: Text(loading
                      ? 'Please wait...'
                      : (isLogin ? 'Login' : 'Register')),
                ),
              ),
              TextButton(
                onPressed:
                    loading ? null : () => setState(() => isLogin = !isLogin),
                child: Text(isLogin ? 'Create New Account' : 'Go to Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}