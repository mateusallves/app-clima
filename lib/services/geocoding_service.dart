import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/cidade.dart';

Future<List<Cidade>> buscarCidades(String nome) async {
  final url = Uri.parse(
    'https://geocoding-api.open-meteo.com/v1/search'
    '?name=${Uri.encodeComponent(nome)}'
    '&count=10&language=pt&format=json',
  );

  final response = await http.get(url).timeout(const Duration(seconds: 10));

  if (response.statusCode != 200) {
    throw Exception('Erro ${response.statusCode} ao buscar cidades');
  }

  final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  final results = data['results'] as List<dynamic>?;

  if (results == null) {
    return [];
  }

  return results
      .map((item) => Cidade.fromJson(item as Map<String, dynamic>))
      .toList();
}
