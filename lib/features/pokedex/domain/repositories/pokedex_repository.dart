import '../entities/pokemon_detail_entity.dart';
import '../entities/pokemon_entity.dart';

abstract class PokedexRepository {
  Future<List<PokemonEntity>> getPokemonPage(int offset, int limit);
  Future<PokemonDetailEntity> getPokemonDetail(int id);
}

