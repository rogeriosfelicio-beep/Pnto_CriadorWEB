import 'package:flutter/material.dart';
import '../services/db.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _cpfEmailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String _error = '';

  void _login() async {
    final id = _cpfEmailCtrl.text.trim();
    final pass = _passCtrl.text;
    if (id.contains('@')) {
      // admin by email (stored as cpf)
      final u = await DatabaseHelper.instance.getUserByCpf(id);
      if (u != null) {
        final aut = await DatabaseHelper.instance.authenticateByCpf(id, pass);
        if (aut != null) {
          Navigator.pushReplacementNamed(context, '/home', arguments: aut);
          return;
        }
      }
    } else {
      final aut = await DatabaseHelper.instance.authenticateByCpf(id, pass);
      if (aut != null) {
        Navigator.pushReplacementNamed(context, '/home', arguments: aut);
        return;
      }
    }
    setState(() => _error = 'Credenciais inválidas');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Credenciais inválidas')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Login')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: _cpfEmailCtrl, decoration: InputDecoration(labelText: 'CPF ou email'), keyboardType: TextInputType.text),
          TextField(controller: _passCtrl, decoration: InputDecoration(labelText: 'Senha'), obscureText: true),
          SizedBox(height: 12),
          ElevatedButton(onPressed: _login, child: Text('Entrar')),
          TextButton(onPressed: () => Navigator.pushNamed(context, '/register'), child: Text('Registrar usuário')),
          if (_error.isNotEmpty) Padding(padding: EdgeInsets.only(top:8), child: Text(_error, style: TextStyle(color: Colors.red)))
        ]),
      ),
    );
  }
}
