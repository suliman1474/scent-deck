class FragranceModel {
  const FragranceModel({
    required this.id,
    required this.name,
    required this.brand,
    required this.concentration,
    required this.scentFamily,
    required this.accentHex,
    required this.topNotes,
    required this.middleNotes,
    required this.baseNotes,
    required this.occasions,
    required this.idealTempMinC,
    required this.idealTempMaxC,
    required this.projection,
  });

  final String id;
  final String name;
  final String brand;
  final String concentration;
  final String scentFamily;
  final String accentHex;
  final List<String> topNotes;
  final List<String> middleNotes;
  final List<String> baseNotes;
  final List<String> occasions;
  final int idealTempMinC;
  final int idealTempMaxC;
  final int projection;

  factory FragranceModel.fromJson(Map<String, dynamic> json) {
    List<String> notes(dynamic value) =>
        (value as List<dynamic>? ?? const []).map((e) => e.toString()).toList();

    return FragranceModel(
      id: json['id'] as String,
      name: json['name'] as String,
      brand: json['brand'] as String,
      concentration: json['concentration'] as String? ?? 'EDP',
      scentFamily: json['scentFamily'] as String? ?? 'Woody',
      accentHex: json['accentHex'] as String? ?? '#1B263B',
      topNotes: notes(json['topNotes']),
      middleNotes: notes(json['middleNotes']),
      baseNotes: notes(json['baseNotes']),
      occasions: notes(json['occasions']),
      idealTempMinC: (json['idealTempMinC'] as num?)?.toInt() ?? 8,
      idealTempMaxC: (json['idealTempMaxC'] as num?)?.toInt() ?? 26,
      projection: (json['projection'] as num?)?.toInt() ?? 3,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'brand': brand,
        'concentration': concentration,
        'scentFamily': scentFamily,
        'accentHex': accentHex,
        'topNotes': topNotes,
        'middleNotes': middleNotes,
        'baseNotes': baseNotes,
        'occasions': occasions,
        'idealTempMinC': idealTempMinC,
        'idealTempMaxC': idealTempMaxC,
        'projection': projection,
      };
}
