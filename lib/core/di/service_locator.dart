import 'package:dio/dio.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../features/pokedex/data/datasources/local/pokedex_local_data_source.dart';
import '../../features/pokedex/data/datasources/remote/pokedex_remote_data_source.dart';
import '../../features/pokedex/data/repositories/pokedex_repository_impl.dart';
import '../../features/pokedex/domain/repositories/pokedex_repository.dart';
import '../../features/pokedex/domain/usecases/get_pokemon_detail_use_case.dart';
import '../../features/pokedex/domain/usecases/get_pokemon_page_use_case.dart';
import '../../features/pokedex/presentation/cubit/pokedex_cubit.dart';
import '../../features/pokedex/presentation/cubit/pokemon_detail_cubit.dart';

/// Simple service locator for dependency injection.
/// Web compatible, no platform-specific code.
class ServiceLocator {
  ServiceLocator._();

  static final ServiceLocator _instance = ServiceLocator._();
  static ServiceLocator get instance => _instance;

  // Core
  late final Dio _dio;

  // Data Sources
  late final PokedexRemoteDataSource _pokedexRemoteDataSource;
  late final PokedexLocalDataSource _pokedexLocalDataSource;

  // Repositories
  late final PokedexRepository _pokedexRepository;

  // Use Cases
  late final GetPokemonPageUseCase _getPokemonPageUseCase;
  late final GetPokemonDetailUseCase _getPokemonDetailUseCase;

  bool _initialized = false;

  /// Initialize all dependencies. Must be called once before using.
  Future<void> init() async {
    if (_initialized) return;

    // Initialize Hive for Flutter (Web compatible)
    await Hive.initFlutter();

    // Core
    _dio = Dio();

    // Data Sources
    _pokedexRemoteDataSource = PokedexRemoteDataSourceImpl(_dio);
    _pokedexLocalDataSource = await PokedexLocalDataSourceImpl.create();

    // Repositories
    _pokedexRepository = PokedexRepositoryImpl(
      remoteDataSource: _pokedexRemoteDataSource,
      localDataSource: _pokedexLocalDataSource,
    );

    // Use Cases
    _getPokemonPageUseCase = GetPokemonPageUseCase(_pokedexRepository);
    _getPokemonDetailUseCase = GetPokemonDetailUseCase(_pokedexRepository);

    _initialized = true;
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Factories: Create new instances (for Cubits that should be disposed)
  // ─────────────────────────────────────────────────────────────────────────────

  PokedexCubit createPokedexCubit() {
    return PokedexCubit(getPokemonPageUseCase: _getPokemonPageUseCase);
  }

  PokemonDetailCubit createPokemonDetailCubit() {
    return PokemonDetailCubit(getPokemonDetailUseCase: _getPokemonDetailUseCase);
  }
}

