class Cidade {
  final int id;
  final String name;
  final double latitude;
  final double longitude;
  final String country;
  final String? admin1;

  const Cidade({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.country,
    this.admin1,
  });

  factory Cidade.fromJson(Map<String, dynamic> json) {
    return Cidade(
      id: json['id'] as int,
      name: json['name'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      country: json['country'] as String? ?? '',
      admin1: json['admin1'] as String?,
    );
  }

  String get descricao {
    final partes = <String>[name];
    if (admin1 != null && admin1!.isNotEmpty) {
      partes.add(admin1!);
    }
    if (country.isNotEmpty) {
      partes.add(country);
    }
    return partes.join(', ');
  }
}
