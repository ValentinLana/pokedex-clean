import '../entities/pokemon_entity.dart';
import '../repositories/pokedex_repository.dart';

class GetPokemonPageUseCase {
  final PokedexRepository _repository;

  const GetPokemonPageUseCase(this._repository);

  Future<List<PokemonEntity>> call(int offset, int limit) {
    return _repository.getPokemonPage(offset, limit);
  }
}

