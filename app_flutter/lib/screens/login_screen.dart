import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'paquetes_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool cargando = false;

  Future<void> login() async {
    setState(() => cargando = true);
    final response = await http.post(
      Uri.parse('http://127.0.0.1:8000/login'),
      body: {'email': emailCtrl.text, 'password': passCtrl.text},
    );
    setState(() => cargando = false);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      Navigator.pushReplacement(context, MaterialPageRoute(
        builder: (_) => PaquetesScreen(agenteId: data['agente_id'], nombre: data['nombre']),
      ));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Credenciales incorrectas')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paquexpress - Login')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.local_shipping, size: 80, color: Colors.blue),
            const SizedBox(height: 24),
            TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            TextField(controller: passCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Contraseña', border: OutlineInputBorder())),
            const SizedBox(height: 24),
            cargando
                ? const CircularProgressIndicator()
                : ElevatedButton(onPressed: login, child: const Text('Iniciar sesión')),
          ],
        ),
      ),
    );
  }
}