import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/pokemon_detail_entity.dart';
import '../../domain/entities/pokemon_entity.dart';
import '../../domain/entities/pokemon_stat_entity.dart';
import '../../domain/repositories/pokedex_repository.dart';
import '../datasources/local/pokedex_local_data_source.dart';
import '../datasources/remote/pokedex_remote_data_source.dart';
import '../models/pokemon_detail_model.dart';
import '../models/pokemon_list_response_model.dart';

class PokedexRepositoryImpl implements PokedexRepository {
  final PokedexRemoteDataSource _remoteDataSource;
  final PokedexLocalDataSource _localDataSource;

  const PokedexRepositoryImpl({
    required PokedexRemoteDataSource remoteDataSource,
    required PokedexLocalDataSource localDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource;

  @override
  Future<List<PokemonEntity>> getPokemonPage(int offset, int limit) async {
    try {
      // Network-first: try remote
      final response = await _remoteDataSource.getPokemonPage(offset, limit);

      // Cache the results
      final jsonList = response.results.map((item) => item.toJson()).toList();
      await _localDataSource.savePokemonPage(offset, limit, jsonList);

      // Map to entities
      return response.results.map(_mapListItemToEntity).toList();
    } on ServerException {
      return _getPokemonPageFromCache(offset, limit);
    } on NetworkException {
      return _getPokemonPageFromCache(offset, limit);
    }
  }

  Future<List<PokemonEntity>> _getPokemonPageFromCache(
    int offset,
    int limit,
  ) async {
    final cached = _localDataSource.getPokemonPage(offset, limit);

    if (cached == null) {
      throw const CacheException(
        message: 'No cached data available. Please check your internet connection.',
      );
    }

    return cached
        .map((json) => PokemonListItemModel.fromJson(json))
        .map(_mapListItemToEntity)
        .toList();
  }

  @override
  Future<PokemonDetailEntity> getPokemonDetail(int id) async {
    try {
      // Network-first: try remote
      final detail = await _remoteDataSource.getPokemonDetail(id);

      // Cache the result
      await _localDataSource.savePokemonDetail(id, detail.toJson());

      // Map to entity
      return _mapDetailToEntity(detail);
    } on ServerException {
      return _getPokemonDetailFromCache(id);
    } on NetworkException {
      return _getPokemonDetailFromCache(id);
    }
  }

  Future<PokemonDetailEntity> _getPokemonDetailFromCache(int id) async {
    final cached = _localDataSource.getPokemonDetail(id);

    if (cached == null) {
      throw CacheException(
        message: 'Pokemon #$id not found in cache. Please check your internet connection.',
      );
    }

    final detail = PokemonDetailModel.fromCache(cached);
    return _mapDetailToEntity(detail);
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Mappers: DTO → Entity
  // ─────────────────────────────────────────────────────────────────────────────

  PokemonEntity _mapListItemToEntity(PokemonListItemModel model) {
    return PokemonEntity(
      id: model.id,
      name: model.name,
      imageUrl: model.imageUrl,
    );
  }

  PokemonDetailEntity _mapDetailToEntity(PokemonDetailModel model) {
    return PokemonDetailEntity(
      id: model.id,
      name: model.name,
      imageUrl: model.imageUrl,
      types: model.types,
      stats: model.stats.map(_mapStatToEntity).toList(),
    );
  }

  PokemonStatEntity _mapStatToEntity(PokemonStatModel model) {
    return PokemonStatEntity(
      name: model.name,
      baseStat: model.baseStat,
    );
  }
}

