/// The look of the keyboard. Colors are 0xAARRGGBB integers, sizes are
/// logical pixels, and the native keyboards read the same JSON.
class KeyboardTheme {
  const KeyboardTheme({
    required this.id,
    required this.nameEn,
    required this.nameKo,
    required this.background,
    required this.key,
    required this.specialKey,
    required this.accent,
    required this.text,
    required this.accentText,
    this.shadowColor = 0x40000000,
    this.shape = KeyShape.rounded,
    this.radius = 6,
    this.gap = 5,
    this.shadow = 1,
    this.heightScale = 1,
    this.fontScale = 1,
    this.keyOpacity = 1,
    this.photo,
  });

  final String id;
  final String nameEn;
  final String nameKo;
  final int background;
  final int key;
  final int specialKey;
  final int accent;
  final int text;
  final int accentText;
  final int shadowColor;
  final KeyShape shape;
  final double radius;
  final double gap;
  final double shadow;
  final double heightScale;
  final double fontScale;
  final double keyOpacity;

  /// File name of the background photo in the shared folder.
  final String? photo;

  static const minHeightScale = 0.8, maxHeightScale = 1.3;
  static const minFontScale = 0.8, maxFontScale = 1.4;
  static const maxRadius = 20.0, maxGap = 10.0, maxShadow = 4.0;
  static const minKeyOpacity = 0.2;

  KeyboardTheme copyWith({
    String? id,
    String? nameEn,
    String? nameKo,
    int? background,
    int? key,
    int? specialKey,
    int? accent,
    int? text,
    int? accentText,
    KeyShape? shape,
    double? radius,
    double? gap,
    double? shadow,
    double? heightScale,
    double? fontScale,
    double? keyOpacity,
    String? photo,
    bool removePhoto = false,
  }) =>
      KeyboardTheme(
        id: id ?? this.id,
        nameEn: nameEn ?? this.nameEn,
        nameKo: nameKo ?? this.nameKo,
        background: background ?? this.background,
        key: key ?? this.key,
        specialKey: specialKey ?? this.specialKey,
        accent: accent ?? this.accent,
        text: text ?? this.text,
        accentText: accentText ?? this.accentText,
        shadowColor: shadowColor,
        shape: shape ?? this.shape,
        radius: radius ?? this.radius,
        gap: gap ?? this.gap,
        shadow: shadow ?? this.shadow,
        heightScale: heightScale ?? this.heightScale,
        fontScale: fontScale ?? this.fontScale,
        keyOpacity: keyOpacity ?? this.keyOpacity,
        photo: removePhoto ? null : photo ?? this.photo,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'nameEn': nameEn,
        'nameKo': nameKo,
        'background': background,
        'key': key,
        'specialKey': specialKey,
        'accent': accent,
        'text': text,
        'accentText': accentText,
        'shadowColor': shadowColor,
        'shape': shape.name,
        'radius': radius,
        'gap': gap,
        'shadow': shadow,
        'heightScale': heightScale,
        'fontScale': fontScale,
        'keyOpacity': keyOpacity,
        'photo': photo,
      };

  /// Throws [FormatException] when the id or a color is missing; sizes out of
  /// range are brought back into range.
  factory KeyboardTheme.fromJson(Object? json) {
    if (json is! Map) throw const FormatException('theme');
    int color(String name) {
      final value = json[name];
      if (value is! int) throw FormatException('theme $name');
      return value;
    }

    double size(String name, double fallback, double min, double max) {
      final value = json[name];
      return value is num ? value.toDouble().clamp(min, max) : fallback;
    }

    final id = json['id'];
    if (id is! String) throw const FormatException('theme id');
    final photo = json['photo'];
    final nameEn = json['nameEn'];
    final nameKo = json['nameKo'];
    final shadowColor = json['shadowColor'];
    return KeyboardTheme(
      id: id,
      nameEn: nameEn is String ? nameEn : id,
      nameKo: nameKo is String ? nameKo : id,
      background: color('background'),
      key: color('key'),
      specialKey: color('specialKey'),
      accent: color('accent'),
      text: color('text'),
      accentText: color('accentText'),
      shadowColor: shadowColor is int ? shadowColor : 0x40000000,
      shape: KeyShape.values.asNameMap()[json['shape']] ?? KeyShape.rounded,
      radius: size('radius', 6, 0, maxRadius),
      gap: size('gap', 5, 0, maxGap),
      shadow: size('shadow', 1, 0, maxShadow),
      heightScale: size('heightScale', 1, minHeightScale, maxHeightScale),
      fontScale: size('fontScale', 1, minFontScale, maxFontScale),
      keyOpacity: size('keyOpacity', 1, minKeyOpacity, 1),
      photo: photo is String && !photo.contains('/') ? photo : null,
    );
  }
}

enum KeyShape { rounded, square, pill, borderless }
