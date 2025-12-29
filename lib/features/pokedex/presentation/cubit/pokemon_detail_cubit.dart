import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_pokemon_detail_use_case.dart';
import 'pokemon_detail_state.dart';

class PokemonDetailCubit extends Cubit<PokemonDetailState> {
  final GetPokemonDetailUseCase _getPokemonDetailUseCase;

  PokemonDetailCubit({
    required GetPokemonDetailUseCase getPokemonDetailUseCase,
  })  : _getPokemonDetailUseCase = getPokemonDetailUseCase,
        super(const PokemonDetailInitial());

  Future<void> loadPokemonDetail(int id) async {
    emit(const PokemonDetailLoading());

    try {
      final pokemon = await _getPokemonDetailUseCase(id);

      emit(PokemonDetailLoaded(pokemon: pokemon));
    } catch (e) {
      emit(PokemonDetailError(message: e.toString()));
    }
  }
}

