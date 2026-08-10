import 'dart:io';
import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/db.dart';
import '../services/pdf_service.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late User user;
  List<Map<String, dynamic>> _punches = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)!.settings.arguments;
    if (arg is User) {
      user = arg;
      _loadToday();
    }
  }

  void _loadToday() async {
    final list = await DatabaseHelper.instance.getPunchesForUserOnDate(user.id!, DateTime.now());
    setState(() => _punches = list);
  }

  void _mark(String type) async {
    final ts = DateTime.now().millisecondsSinceEpoch;
    await DatabaseHelper.instance.addPunch(user.id!, type, ts);
    _loadToday();
  }

  void _exportPdf() async {
    final punches = await DatabaseHelper.instance.getPunchesForUserOnDate(user.id!, DateTime.now());
    final path = await generatePdf(user.fullName, punches);
    final bytes = await File(path).readAsBytes();
    await Printing.sharePdf(bytes: bytes, filename: path.split('/').last);
  }

  String fmt(int ms) => DateFormat('HH:mm:ss').format(DateTime.fromMillisecondsSinceEpoch(ms));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Bem-vindo ${user.fullName}')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Marcar ponto:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          SizedBox(height:8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            ElevatedButton(onPressed: () => _mark('Início'), child: Text('Início
08:00')),
            ElevatedButton(onPressed: () => _mark('Saída Almoço'), child: Text('Almoço
11:30')),
            ElevatedButton(onPressed: () => _mark('Retorno Almoço'), child: Text('Retorno
13:00')),
            ElevatedButton(onPressed: () => _mark('Fim'), child: Text('Fim
18:00')),
          ]),
          SizedBox(height: 16),
          Text('Registros de hoje:', style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height:8),
          Expanded(
            child: _punches.isEmpty
                ? Center(child: Text('Nenhum registro hoje'))
                : ListView.builder(
                    itemCount: _punches.length,
                    itemBuilder: (_, i) {
                      final p = _punches[i];
                      return ListTile(title: Text(p['type']), subtitle: Text(fmt(p['ts'])));
                    },
                  ),
          ),
          Row(children: [
            ElevatedButton(onPressed: _exportPdf, child: Text('Exportar PDF')),
            SizedBox(width: 8),
            ElevatedButton(onPressed: () => Navigator.pushReplacementNamed(context, '/login'), child: Text('Logout'))
          ])
        ]),
      ),
    );
  }
}
