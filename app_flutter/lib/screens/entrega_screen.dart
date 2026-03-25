import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'dart:html' as html;
import 'dart:typed_data';
import 'dart:convert';

class EntregaScreen extends StatefulWidget {
  final Map paquete;
  const EntregaScreen({super.key, required this.paquete});

  @override
  State<EntregaScreen> createState() => _EntregaScreenState();
}

class _EntregaScreenState extends State<EntregaScreen> {
  Uint8List? fotoBytes;
  String? fotoNombre;
  double? latitud;
  double? longitud;
  String direccionGPS = '';
  bool cargando = false;

  void tomarFoto() {
    final input = html.FileUploadInputElement()..accept = 'image/*';
    input.click();
    input.onChange.listen((e) {
      final file = input.files!.first;
      final reader = html.FileReader();
      reader.readAsArrayBuffer(file);
      reader.onLoadEnd.listen((_) {
        setState(() {
          fotoBytes = reader.result as Uint8List;
          fotoNombre = file.name;
        });
      });
    });
  }

  Future<void> obtenerNombreCalle(double lat, double lng) async {
    final url = Uri.parse(
      'https://nominatim.openstreetmap.org/reverse?lat=$lat&lon=$lng&format=json',
    );
    final response = await http.get(url, headers: {'User-Agent': 'paquexpress'});
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() {
        direccionGPS = data['display_name'] ?? 'Direccion no encontrada';
      });
    }
  }

  void obtenerUbicacion() {
    html.window.navigator.geolocation.getCurrentPosition().then((pos) {
      setState(() {
        latitud = pos.coords!.latitude!.toDouble();
        longitud = pos.coords!.longitude!.toDouble();
      });
      obtenerNombreCalle(latitud!, longitud!);
    });
  }

  Future<void> registrarEntrega() async {
    if (fotoBytes == null || latitud == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Necesitas foto y ubicacion GPS')),
      );
      return;
    }
    setState(() => cargando = true);
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('http://127.0.0.1:8000/entregas'),
    );
    request.fields['paquete_id'] = widget.paquete['id'].toString();
    request.fields['latitud'] = latitud.toString();
    request.fields['longitud'] = longitud.toString();
    request.files.add(
      http.MultipartFile.fromBytes(
        'foto',
        fotoBytes!,
        filename: fotoNombre ?? 'foto.jpg',
      ),
    );
    final response = await request.send();
    setState(() => cargando = false);
    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Entrega registrada!')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Entregar #${widget.paquete['id']}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Direccion: ${widget.paquete['direccion']}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 200,
              child: latitud == null
                  ? Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: Text('Obtén tu GPS para ver el mapa'),
                      ),
                    )
                  : FlutterMap(
                      options: MapOptions(
                        initialCenter: LatLng(latitud!, longitud!),
                        initialZoom: 15,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.paquexpress.app',
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: LatLng(latitud!, longitud!),
                              child: const Icon(
                                Icons.location_pin,
                                color: Colors.red,
                                size: 40,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: obtenerUbicacion,
              icon: const Icon(Icons.location_on),
              label: const Text('Obtener GPS'),
            ),
            if (latitud != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lat: ${latitud!.toStringAsFixed(5)}, Lng: ${longitud!.toStringAsFixed(5)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    if (direccionGPS.isNotEmpty)
                      Text(
                        '📍 $direccionGPS',
                        style: const TextStyle(fontSize: 12, color: Colors.blue),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: tomarFoto,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Seleccionar fotografia'),
            ),
            if (fotoBytes != null) ...[
              const SizedBox(height: 8),
              Image.memory(fotoBytes!, height: 100, fit: BoxFit.cover),
              Text('Foto: $fotoNombre', style: const TextStyle(fontSize: 12)),
            ],
            const Spacer(),
            cargando
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton.icon(
                    onPressed: registrarEntrega,
                    icon: const Icon(Icons.check_circle),
                    label: const Text('Paquete entregado'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}