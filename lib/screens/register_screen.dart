import 'package:flutter/material.dart';
import '../services/db.dart';
import '../models/user.dart';
import '../utils/validators.dart';
import 'package:flutter/services.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _cpfCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String _msg = '';

  void _register() async {
    final name = _nameCtrl.text.trim();
    final cpf = _cpfCtrl.text.trim();
    final pass = _passCtrl.text;
    if (name.isEmpty || cpf.isEmpty || pass.isEmpty) {
      setState(() => _msg = 'Preencha todos os campos');
      return;
    }
    if (!isValidCpf(cpf)) {
      setState(() => _msg = 'CPF inválido');
      return;
    }
    final count = await DatabaseHelper.instance.countNonAdminUsers();
    if (count >= 4) {
      setState(() => _msg = 'Limite de 4 usuários atingido');
      return;
    }
    final existing = await DatabaseHelper.instance.getUserByCpf(cpf);
    if (existing != null) {
      setState(() => _msg = 'CPF já cadastrado');
      return;
    }
    await DatabaseHelper.instance.createUser(User(fullName: name, cpf: cpf, password: pass));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Usuário registrado com sucesso')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Registrar Usuário')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: _nameCtrl, decoration: InputDecoration(labelText: 'Nome completo')),
          TextField(controller: _cpfCtrl, decoration: InputDecoration(labelText: 'CPF (somente números)'), keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly]),
          TextField(controller: _passCtrl, decoration: InputDecoration(labelText: 'Senha'), obscureText: true),
          SizedBox(height: 12),
          ElevatedButton(onPressed: _register, child: Text('Registrar')),
          if (_msg.isNotEmpty) Padding(padding: EdgeInsets.only(top:8), child: Text(_msg, style: TextStyle(color: Colors.red)))
        ]),
      ),
    );
  }
}
