import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'entrega_screen.dart';

class PaquetesScreen extends StatefulWidget {
  final int agenteId;
  final String nombre;
  const PaquetesScreen({super.key, required this.agenteId, required this.nombre});
  @override
  State<PaquetesScreen> createState() => _PaquetesScreenState();
}

class _PaquetesScreenState extends State<PaquetesScreen> {
  List paquetes = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarPaquetes();
  }

  Future<void> cargarPaquetes() async {
    final response = await http.get(
      Uri.parse('http://127.0.0.1:8000/paquetes/${widget.agenteId}'),
    );
    if (response.statusCode == 200) {
      setState(() {
        paquetes = jsonDecode(response.body);
        cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Hola, ${widget.nombre}')),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : paquetes.isEmpty
              ? const Center(child: Text('No hay paquetes pendientes'))
              : ListView.builder(
                  itemCount: paquetes.length,
                  itemBuilder: (_, i) {
                    final p = paquetes[i];
                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ListTile(
                        leading: const Icon(Icons.inventory, color: Colors.blue),
                        title: Text('Paquete #${p['id']}'),
                        subtitle: Text(p['direccion']),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EntregaScreen(paquete: p),
                          ),
                        ).then((_) => cargarPaquetes()),
                      ),
                    );
                  },
                ),
    );
  }
}