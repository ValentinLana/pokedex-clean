import 'package:equatable/equatable.dart';

import '../../domain/entities/pokemon_entity.dart';

sealed class PokedexState extends Equatable {
  const PokedexState();

  @override
  List<Object?> get props => [];
}

final class PokedexInitial extends PokedexState {
  const PokedexInitial();
}

final class PokedexLoading extends PokedexState {
  final List<PokemonEntity> currentPokemon;
  final bool isFirstLoad;

  const PokedexLoading({
    this.currentPokemon = const [],
    this.isFirstLoad = true,
  });

  @override
  List<Object?> get props => [currentPokemon, isFirstLoad];
}

final class PokedexLoaded extends PokedexState {
  final List<PokemonEntity> pokemon;
  final bool hasReachedEnd;
  final int currentPage;

  const PokedexLoaded({
    required this.pokemon,
    required this.hasReachedEnd,
    required this.currentPage,
  });

  @override
  List<Object?> get props => [pokemon, hasReachedEnd, currentPage];
}

final class PokedexError extends PokedexState {
  final String message;
  final List<PokemonEntity> currentPokemon;

  const PokedexError({
    required this.message,
    this.currentPokemon = const [],
  });

  @override
  List<Object?> get props => [message, currentPokemon];
}

