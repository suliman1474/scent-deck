class DeckItemModel {
  const DeckItemModel({
    required this.id,
    required this.fragranceId,
    this.customName,
    this.customBrand,
    this.customConcentration,
    this.customAccentHex,
    this.customScentFamily,
    this.customOccasions = const [],
    this.customIdealTempMinC,
    this.customIdealTempMaxC,
    this.customTopNotes = const [],
    this.customMiddleNotes = const [],
    this.customBaseNotes = const [],
    this.isWishlist = false,
    this.isDecant = false,
    this.wearCount = 0,
    this.complimentCount = 0,
    this.personalNote = '',
    required this.addedAt,
  });

  final String id;
  final String fragranceId;
  final String? customName;
  final String? customBrand;
  final String? customConcentration;
  final String? customAccentHex;
  final String? customScentFamily;
  final List<String> customOccasions;
  final int? customIdealTempMinC;
  final int? customIdealTempMaxC;
  final List<String> customTopNotes;
  final List<String> customMiddleNotes;
  final List<String> customBaseNotes;
  final bool isWishlist;
  final bool isDecant;
  final int wearCount;
  final int complimentCount;
  final String personalNote;
  final DateTime addedAt;

  bool get isCustom => fragranceId == 'custom';

  DeckItemModel copyWith({
    String? customName,
    String? customBrand,
    String? customConcentration,
    String? customAccentHex,
    String? customScentFamily,
    List<String>? customOccasions,
    int? customIdealTempMinC,
    int? customIdealTempMaxC,
    List<String>? customTopNotes,
    List<String>? customMiddleNotes,
    List<String>? customBaseNotes,
    bool? isWishlist,
    bool? isDecant,
    int? wearCount,
    int? complimentCount,
    String? personalNote,
  }) {
    return DeckItemModel(
      id: id,
      fragranceId: fragranceId,
      customName: customName ?? this.customName,
      customBrand: customBrand ?? this.customBrand,
      customConcentration: customConcentration ?? this.customConcentration,
      customAccentHex: customAccentHex ?? this.customAccentHex,
      customScentFamily: customScentFamily ?? this.customScentFamily,
      customOccasions: customOccasions ?? this.customOccasions,
      customIdealTempMinC: customIdealTempMinC ?? this.customIdealTempMinC,
      customIdealTempMaxC: customIdealTempMaxC ?? this.customIdealTempMaxC,
      customTopNotes: customTopNotes ?? this.customTopNotes,
      customMiddleNotes: customMiddleNotes ?? this.customMiddleNotes,
      customBaseNotes: customBaseNotes ?? this.customBaseNotes,
      isWishlist: isWishlist ?? this.isWishlist,
      isDecant: isDecant ?? this.isDecant,
      wearCount: wearCount ?? this.wearCount,
      complimentCount: complimentCount ?? this.complimentCount,
      personalNote: personalNote ?? this.personalNote,
      addedAt: addedAt,
    );
  }

  factory DeckItemModel.fromJson(Map<String, dynamic> json) {
    List<String> list(dynamic value) =>
        (value as List<dynamic>? ?? const []).map((e) => e.toString()).toList();

    return DeckItemModel(
      id: json['id'] as String,
      fragranceId: json['fragranceId'] as String,
      customName: json['customName'] as String?,
      customBrand: json['customBrand'] as String?,
      customConcentration: json['customConcentration'] as String?,
      customAccentHex: json['customAccentHex'] as String?,
      customScentFamily: json['customScentFamily'] as String?,
      customOccasions: list(json['customOccasions']),
      customIdealTempMinC: (json['customIdealTempMinC'] as num?)?.toInt(),
      customIdealTempMaxC: (json['customIdealTempMaxC'] as num?)?.toInt(),
      customTopNotes: list(json['customTopNotes']),
      customMiddleNotes: list(json['customMiddleNotes']),
      customBaseNotes: list(json['customBaseNotes']),
      isWishlist: json['isWishlist'] as bool? ?? false,
      isDecant: json['isDecant'] as bool? ?? false,
      wearCount: (json['wearCount'] as num?)?.toInt() ?? 0,
      complimentCount: (json['complimentCount'] as num?)?.toInt() ?? 0,
      personalNote: json['personalNote'] as String? ?? '',
      addedAt: DateTime.tryParse(json['addedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fragranceId': fragranceId,
        'customName': customName,
        'customBrand': customBrand,
        'customConcentration': customConcentration,
        'customAccentHex': customAccentHex,
        'customScentFamily': customScentFamily,
        'customOccasions': customOccasions,
        'customIdealTempMinC': customIdealTempMinC,
        'customIdealTempMaxC': customIdealTempMaxC,
        'customTopNotes': customTopNotes,
        'customMiddleNotes': customMiddleNotes,
        'customBaseNotes': customBaseNotes,
        'isWishlist': isWishlist,
        'isDecant': isDecant,
        'wearCount': wearCount,
        'complimentCount': complimentCount,
        'personalNote': personalNote,
        'addedAt': addedAt.toIso8601String(),
      };
}
