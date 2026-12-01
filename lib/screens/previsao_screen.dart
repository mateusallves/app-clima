import 'package:flutter/material.dart';

import '../models/cidade.dart';
import '../models/clima.dart';
import '../services/clima_service.dart';

class PrevisaoScreen extends StatefulWidget {
  final Cidade cidade;

  const PrevisaoScreen({super.key, required this.cidade});

  @override
  State<PrevisaoScreen> createState() => _PrevisaoScreenState();
}

class _PrevisaoScreenState extends State<PrevisaoScreen> {
  late Future<Clima> _futureClima;

  @override
  void initState() {
    super.initState();
    _futureClima = buscarClima(widget.cidade.latitude, widget.cidade.longitude);
  }

  void _recarregar() {
    setState(() {
      _futureClima = buscarClima(widget.cidade.latitude, widget.cidade.longitude);
    });
  }

  String _formatarData(String data) {
    final partes = data.split('-');
    if (partes.length != 3) {
      return data;
    }
    return '${partes[2]}/${partes[1]}';
  }

  IconData _iconeDia(ClimaDia dia) {
    if (dia.probabilidadeChuva >= 60 || dia.precipitacao >= 5) {
      return Icons.umbrella_rounded;
    }
    if (dia.probabilidadeChuva >= 30) {
      return Icons.cloud_rounded;
    }
    return Icons.wb_sunny_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFD7ECFA),
              Color(0xFFF3F7FB),
              Color(0xFFF3F7FB),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                      color: const Color(0xFF0F2A3D),
                    ),
                    Expanded(
                      child: Text(
                        widget.cidade.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F2A3D),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      onPressed: _recarregar,
                      icon: const Icon(Icons.refresh_rounded),
                      tooltip: 'Recarregar',
                      color: const Color(0xFF0F2A3D),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FutureBuilder<Clima>(
                  future: _futureClima,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.cloud_off_rounded, size: 64, color: scheme.error),
                              const SizedBox(height: 16),
                              Text(
                                'Erro: ${snapshot.error}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Color(0xFF5B7386)),
                              ),
                              const SizedBox(height: 16),
                              FilledButton.icon(
                                onPressed: _recarregar,
                                icon: const Icon(Icons.refresh_rounded),
                                label: const Text('Tentar novamente'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final clima = snapshot.data;
                    if (clima == null) {
                      return const Center(
                        child: Text(
                          'Nenhum dado de clima encontrado.',
                          style: TextStyle(color: Color(0xFF5B7386)),
                        ),
                      );
                    }

                    final atual = clima.atual;

                    return ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF1A7FBF),
                                Color(0xFF3AA0D8),
                                Color(0xFF6BC4E8),
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: scheme.primary.withValues(alpha: 0.28),
                                blurRadius: 24,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.cidade.descricao,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 18),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${atual.temperatura.toStringAsFixed(1)}°',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 64,
                                        fontWeight: FontWeight.w300,
                                        height: 0.95,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    atual.precipitacao > 0
                                        ? Icons.grain_rounded
                                        : Icons.wb_sunny_rounded,
                                    color: Colors.white,
                                    size: 48,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Agora',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _MetricaCard(
                                icone: Icons.water_drop_rounded,
                                titulo: 'Umidade',
                                valor: '${atual.umidade.toStringAsFixed(0)}%',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _MetricaCard(
                                icone: Icons.air_rounded,
                                titulo: 'Vento',
                                valor: '${atual.vento.toStringAsFixed(1)} km/h',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _MetricaCard(
                                icone: Icons.umbrella_rounded,
                                titulo: 'Chuva',
                                valor: '${atual.chuva.toStringAsFixed(1)} mm',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _MetricaCard(
                                icone: Icons.opacity_rounded,
                                titulo: 'Precipitação',
                                valor: '${atual.precipitacao.toStringAsFixed(1)} mm',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Próximos dias',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F2A3D),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...clima.dias.map((dia) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8F4FC),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    _iconeDia(dia),
                                    color: scheme.primary,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _formatarData(dia.data),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                          color: Color(0xFF0F2A3D),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${dia.probabilidadeChuva.toStringAsFixed(0)}% · ${dia.precipitacao.toStringAsFixed(1)} mm',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF5B7386),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${dia.tempMin.toStringAsFixed(0)}° / ${dia.tempMax.toStringAsFixed(0)}°',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                    color: Color(0xFF0F2A3D),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricaCard extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String valor;

  const _MetricaCard({
    required this.icone,
    required this.titulo,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 20, color: const Color(0xFF1A7FBF)),
          const SizedBox(height: 10),
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF5B7386),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            valor,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F2A3D),
            ),
          ),
        ],
      ),
    );
  }
}
