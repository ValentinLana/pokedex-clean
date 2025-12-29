class PokemonDetailModel {
  final int id;
  final String name;
  final String imageUrl;
  final List<String> types;
  final List<PokemonStatModel> stats;

  const PokemonDetailModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.types,
    required this.stats,
  });

  factory PokemonDetailModel.fromJson(Map<String, Object?> json) {
    final typesJson = json['types'] as List<Object?>;
    final statsJson = json['stats'] as List<Object?>;
    final sprites = json['sprites'] as Map<String, Object?>;
    final other = sprites['other'] as Map<String, Object?>;
    final officialArtwork = other['official-artwork'] as Map<String, Object?>;

    return PokemonDetailModel(
      id: json['id'] as int,
      name: json['name'] as String,
      imageUrl: officialArtwork['front_default'] as String? ?? '',
      types: typesJson.map((type) {
        final typeMap = type as Map<String, Object?>;
        final typeInfo = typeMap['type'] as Map<String, Object?>;
        return typeInfo['name'] as String;
      }).toList(),
      stats: statsJson
          .map((stat) => PokemonStatModel.fromJson(stat as Map<String, Object?>))
          .toList(),
    );
  }

  /// Simplified JSON for caching (stores parsed data, not raw API format)
  Map<String, Object?> toJson() {
    return {
      'id': id,
      'name': name,
      'imageUrl': imageUrl,
      'types': types,
      'stats': stats.map((s) => s.toJson()).toList(),
    };
  }

  /// Factory for reading from cache (simplified format)
  factory PokemonDetailModel.fromCache(Map<String, Object?> json) {
    final statsJson = json['stats'] as List<Object?>;
    final typesJson = json['types'] as List<Object?>;

    return PokemonDetailModel(
      id: json['id'] as int,
      name: json['name'] as String,
      imageUrl: json['imageUrl'] as String,
      types: typesJson.cast<String>(),
      stats: statsJson
          .map((s) => PokemonStatModel.fromCache(s as Map<String, Object?>))
          .toList(),
    );
  }
}

class PokemonStatModel {
  final String name;
  final int baseStat;

  const PokemonStatModel({
    required this.name,
    required this.baseStat,
  });

  factory PokemonStatModel.fromJson(Map<String, Object?> json) {
    final statInfo = json['stat'] as Map<String, Object?>;
    return PokemonStatModel(
      name: statInfo['name'] as String,
      baseStat: json['base_stat'] as int,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'name': name,
      'baseStat': baseStat,
    };
  }

  factory PokemonStatModel.fromCache(Map<String, Object?> json) {
    return PokemonStatModel(
      name: json['name'] as String,
      baseStat: json['baseStat'] as int,
    );
  }
}

