import 'package:flutter/material.dart';

import 'clima.dart';
import 'clima_service.dart';

class ClimaScreen extends StatefulWidget {
  const ClimaScreen({super.key});

  @override
  State<ClimaScreen> createState() => _ClimaScreenState();
}

class _ClimaScreenState extends State<ClimaScreen> {
  final _service = ClimaService(
    openWeatherApiKey: const String.fromEnvironment('OPENWEATHER_API_KEY'),
  );
  final _ciudadController = TextEditingController(text: 'Dolores Hidalgo');
  ClimaActual? _clima;
  bool _cargando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _buscarCiudad();
  }

  @override
  void dispose() {
    _ciudadController.dispose();
    super.dispose();
  }

  Future<void> _buscarCiudad() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final clima = await _service.obtenerPorCiudad(_ciudadController.text);
      if (!mounted) return;
      setState(() {
        _clima = clima;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _cargando = false;
      });
    }
  }

  Future<void> _usarGps() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final clima = await _service.obtenerPorUbicacionActual();
      if (!mounted) return;
      setState(() {
        _clima = clima;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _ciudadController,
                decoration: const InputDecoration(
                  labelText: 'Ciudad',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_city),
                ),
                onSubmitted: (_) => _buscarCiudad(),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: _cargando ? null : _buscarCiudad,
              child: const Icon(Icons.search),
            ),
          ],
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _cargando ? null : _usarGps,
          icon: const Icon(Icons.my_location),
          label: const Text('Usar mi ubicación actual (GPS)'),
        ),
        const SizedBox(height: 24),
        if (_cargando)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(),
            ),
          )
        else if (_error != null)
          Card(
            color: Colors.red.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(_error!),
            ),
          )
        else if (_clima != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    _clima!.ciudad,
                    style: Theme.of(context).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(_clima!.emoji, style: const TextStyle(fontSize: 64)),
                  const SizedBox(height: 8),
                  Text(
                    '${_clima!.temperaturaC.toStringAsFixed(1)} °C',
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    _clima!.descripcion,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Divider(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _DatoClima(
                        etiqueta: 'Sensación',
                        valor: '${_clima!.sensacionC.toStringAsFixed(1)} °C',
                      ),
                      _DatoClima(
                        etiqueta: 'Humedad',
                        valor: '${_clima!.humedad}%',
                      ),
                      _DatoClima(
                        etiqueta: 'Viento',
                        valor: '${_clima!.vientoKmh.toStringAsFixed(0)} km/h',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _DatoClima extends StatelessWidget {
  final String etiqueta;
  final String valor;

  const _DatoClima({required this.etiqueta, required this.valor});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(etiqueta, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 4),
        Text(valor, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
