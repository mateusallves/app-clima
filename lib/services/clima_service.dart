import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/clima.dart';

Future<Clima> buscarClima(double latitude, double longitude) async {
  final url = Uri.parse(
    'https://api.open-meteo.com/v1/forecast'
    '?latitude=$latitude'
    '&longitude=$longitude'
    '&current=temperature_2m,relative_humidity_2m,precipitation,rain,wind_speed_10m'
    '&hourly=temperature_2m,precipitation_probability,precipitation,rain'
    '&daily=temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max'
    '&timezone=America/Sao_Paulo',
  );

  final response = await http.get(url).timeout(const Duration(seconds: 10));

  if (response.statusCode != 200) {
    throw Exception('Erro ${response.statusCode} ao buscar o clima');
  }

  final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  return Clima.fromJson(data);
}
