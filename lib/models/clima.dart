class ClimaAtual {
  final double temperatura;
  final double umidade;
  final double precipitacao;
  final double chuva;
  final double vento;

  const ClimaAtual({
    required this.temperatura,
    required this.umidade,
    required this.precipitacao,
    required this.chuva,
    required this.vento,
  });

  factory ClimaAtual.fromJson(Map<String, dynamic> json) {
    return ClimaAtual(
      temperatura: (json['temperature_2m'] as num).toDouble(),
      umidade: (json['relative_humidity_2m'] as num).toDouble(),
      precipitacao: (json['precipitation'] as num).toDouble(),
      chuva: (json['rain'] as num).toDouble(),
      vento: (json['wind_speed_10m'] as num).toDouble(),
    );
  }
}

class ClimaDia {
  final String data;
  final double tempMax;
  final double tempMin;
  final double precipitacao;
  final double probabilidadeChuva;

  const ClimaDia({
    required this.data,
    required this.tempMax,
    required this.tempMin,
    required this.precipitacao,
    required this.probabilidadeChuva,
  });
}

class Clima {
  final ClimaAtual atual;
  final List<ClimaDia> dias;

  const Clima({
    required this.atual,
    required this.dias,
  });

  factory Clima.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;

    final times = (daily['time'] as List<dynamic>).cast<String>();
    final maxList = daily['temperature_2m_max'] as List<dynamic>;
    final minList = daily['temperature_2m_min'] as List<dynamic>;
    final precipList = daily['precipitation_sum'] as List<dynamic>;
    final probList = daily['precipitation_probability_max'] as List<dynamic>;

    final dias = <ClimaDia>[];
    for (var i = 0; i < times.length; i++) {
      dias.add(
        ClimaDia(
          data: times[i],
          tempMax: (maxList[i] as num).toDouble(),
          tempMin: (minList[i] as num).toDouble(),
          precipitacao: (precipList[i] as num).toDouble(),
          probabilidadeChuva: (probList[i] as num).toDouble(),
        ),
      );
    }

    return Clima(
      atual: ClimaAtual.fromJson(current),
      dias: dias,
    );
  }
}
