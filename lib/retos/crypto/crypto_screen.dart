import 'package:flutter/material.dart';

import 'crypto_service.dart';

class CryptoScreen extends StatefulWidget {
  const CryptoScreen({super.key});

  @override
  State<CryptoScreen> createState() => _CryptoScreenState();
}

class _CryptoScreenState extends State<CryptoScreen> {
  final _service = CryptoService();
  final _usdController = TextEditingController(text: '100');
  late Future<List<CotizacionCrypto>> _futuro;
  double _montoUsd = 100;

  @override
  void initState() {
    super.initState();
    _futuro = _service.obtenerPrecios();
  }

  @override
  void dispose() {
    _usdController.dispose();
    super.dispose();
  }

  void _refrescar() {
    setState(() => _futuro = _service.obtenerPrecios());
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
                controller: _usdController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Monto en USD',
                  prefixText: '\$ ',
                  border: OutlineInputBorder(),
                ),
                onChanged: (valor) {
                  setState(() {
                    _montoUsd = double.tryParse(valor.replaceAll(',', '.')) ?? 0;
                  });
                },
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonalIcon(
              onPressed: _refrescar,
              icon: const Icon(Icons.refresh),
              label: const Text('Actualizar'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        FutureBuilder<List<CotizacionCrypto>>(
          future: _futuro,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              );
            }
            if (snap.hasError) {
              return Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Error al cargar precios: ${snap.error}'),
                ),
              );
            }
            final lista = snap.data ?? const [];
            return Column(
              children: [
                for (final c in lista)
                  Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: CircleAvatar(child: Text(c.simbolo)),
                      title: Text(
                        '${c.nombre} (${c.simbolo})',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'Precio: \$${c.precioUsd.toStringAsFixed(2)} USD '
                        '(${c.cambio24h >= 0 ? '+' : ''}${c.cambio24h.toStringAsFixed(2)}% 24h)',
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            c.fraccionesPorUsd(_montoUsd).toStringAsFixed(6),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            c.simbolo,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
