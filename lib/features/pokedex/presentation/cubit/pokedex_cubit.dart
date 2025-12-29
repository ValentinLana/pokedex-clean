import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/pokemon_entity.dart';
import '../../domain/usecases/get_pokemon_page_use_case.dart';
import 'pokedex_state.dart';

class PokedexCubit extends Cubit<PokedexState> {
  final GetPokemonPageUseCase _getPokemonPageUseCase;

  static const int _pageSize = 20;

  PokedexCubit({
    required GetPokemonPageUseCase getPokemonPageUseCase,
  })  : _getPokemonPageUseCase = getPokemonPageUseCase,
        super(const PokedexInitial());

  int _currentPage = 0;
  final List<PokemonEntity> _allPokemon = [];

  Future<void> loadInitialPage() async {
    _currentPage = 0;
    _allPokemon.clear();

    emit(const PokedexLoading(isFirstLoad: true));

    await _fetchPage();
  }

  Future<void> loadNextPage() async {
    final currentState = state;

    // Prevent loading if already loading or reached end
    if (currentState is PokedexLoading) return;
    if (currentState is PokedexLoaded && currentState.hasReachedEnd) return;

    emit(PokedexLoading(
      currentPokemon: _allPokemon,
      isFirstLoad: false,
    ));

    _currentPage++;
    await _fetchPage();
  }

  Future<void> _fetchPage() async {
    try {
      final offset = _currentPage * _pageSize;
      final newPokemon = await _getPokemonPageUseCase(offset, _pageSize);

      _allPokemon.addAll(newPokemon);

      final hasReachedEnd = newPokemon.length < _pageSize;

      emit(PokedexLoaded(
        pokemon: List.unmodifiable(_allPokemon),
        hasReachedEnd: hasReachedEnd,
        currentPage: _currentPage,
      ));
    } catch (e) {
      emit(PokedexError(
        message: e.toString(),
        currentPokemon: List.unmodifiable(_allPokemon),
      ));
    }
  }

  Future<void> refresh() async {
    await loadInitialPage();
  }
}

