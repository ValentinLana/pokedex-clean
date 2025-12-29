import 'package:equatable/equatable.dart';

import 'pokemon_stat_entity.dart';

class PokemonDetailEntity extends Equatable {
  final int id;
  final String name;
  final String imageUrl;
  final List<String> types;
  final List<PokemonStatEntity> stats;

  const PokemonDetailEntity({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.types,
    required this.stats,
  });

  @override
  List<Object?> get props => [id, name, imageUrl, types, stats];
}

