import 'package:flutter/material.dart';

import '../models/cidade.dart';
import '../services/geocoding_service.dart';
import 'previsao_screen.dart';

class BuscaCidadeScreen extends StatefulWidget {
  const BuscaCidadeScreen({super.key});

  @override
  State<BuscaCidadeScreen> createState() => _BuscaCidadeScreenState();
}

class _BuscaCidadeScreenState extends State<BuscaCidadeScreen> {
  final _controller = TextEditingController();
  Future<List<Cidade>>? _futureCidades;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _buscar() {
    final nome = _controller.text.trim();
    if (nome.isEmpty) {
      return;
    }
    setState(() {
      _futureCidades = buscarCidades(nome);
    });
  }

  void _abrirPrevisao(Cidade cidade) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PrevisaoScreen(cidade: cidade),
      ),
    );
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
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: scheme.primary.withValues(alpha: 0.12),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.wb_sunny_rounded,
                        color: scheme.primary,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Previsão do Tempo',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F2A3D),
                              height: 1.1,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Busque uma cidade para ver o clima',
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF5B7386),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        decoration: const InputDecoration(
                          hintText: 'Ex: São Sebastião do Paraíso',
                          prefixIcon: Icon(Icons.search_rounded),
                        ),
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _buscar(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: _buscar,
                      child: const Text('Buscar'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Expanded(child: _buildResultado(scheme)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultado(ColorScheme scheme) {
    if (_futureCidades == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.travel_explore_rounded,
              size: 72,
              color: scheme.primary.withValues(alpha: 0.35),
            ),
            const SizedBox(height: 16),
            const Text(
              'Digite o nome de uma cidade\ne toque em Buscar',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF5B7386),
                height: 1.4,
              ),
            ),
          ],
        ),
      );
    }

    return FutureBuilder<List<Cidade>>(
      future: _futureCidades,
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
                    onPressed: _buscar,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Tentar novamente'),
                  ),
                ],
              ),
            ),
          );
        }

        final cidades = snapshot.data ?? [];
        if (cidades.isEmpty) {
          return const Center(
            child: Text(
              'Nenhuma cidade encontrada.',
              style: TextStyle(color: Color(0xFF5B7386), fontSize: 16),
            ),
          );
        }

        return ListView.separated(
          itemCount: cidades.length,
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final cidade = cidades[index];
            return Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => _abrirPrevisao(cidade),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F4FC),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.location_on_rounded,
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cidade.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F2A3D),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              [
                                if (cidade.admin1 != null && cidade.admin1!.isNotEmpty)
                                  cidade.admin1!,
                                if (cidade.country.isNotEmpty) cidade.country,
                              ].join(' · '),
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF5B7386),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: scheme.primary.withValues(alpha: 0.7),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
