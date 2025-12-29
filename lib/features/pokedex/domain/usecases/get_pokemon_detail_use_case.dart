import '../entities/pokemon_detail_entity.dart';
import '../repositories/pokedex_repository.dart';

class GetPokemonDetailUseCase {
  final PokedexRepository _repository;

  const GetPokemonDetailUseCase(this._repository);

  Future<PokemonDetailEntity> call(int id) {
    return _repository.getPokemonDetail(id);
  }
}

