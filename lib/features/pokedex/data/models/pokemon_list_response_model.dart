import '../../../../core/utils/pokemon_sprite_url_builder.dart';

class PokemonListResponseModel {
  final int count;
  final List<PokemonListItemModel> results;

  const PokemonListResponseModel({
    required this.count,
    required this.results,
  });

  factory PokemonListResponseModel.fromJson(Map<String, Object?> json) {
    final results = json['results'] as List<Object?>;
    return PokemonListResponseModel(
      count: json['count'] as int,
      results: results
          .map((item) =>
              PokemonListItemModel.fromJson(item as Map<String, Object?>))
          .toList(),
    );
  }
}

class PokemonListItemModel {
  final String name;
  final String url;

  const PokemonListItemModel({
    required this.name,
    required this.url,
  });

  factory PokemonListItemModel.fromJson(Map<String, Object?> json) {
    return PokemonListItemModel(
      name: json['name'] as String,
      url: json['url'] as String,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'name': name,
      'url': url,
    };
  }

  int get id {
    final uri = Uri.parse(url);
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    return int.parse(segments.last);
  }

  String get imageUrl => buildPokemonSpriteUrl(id);
}

