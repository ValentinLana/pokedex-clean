import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../features/pokedex/data/datasources/local/pokedex_local_data_source.dart';
import '../../features/pokedex/data/datasources/remote/pokedex_remote_data_source.dart';
import '../../features/pokedex/data/repositories/pokedex_repository_impl.dart';
import '../../features/pokedex/domain/repositories/pokedex_repository.dart';
import '../../features/pokedex/domain/usecases/get_pokemon_detail_use_case.dart';
import '../../features/pokedex/domain/usecases/get_pokemon_page_use_case.dart';
import '../../features/pokedex/presentation/cubit/pokedex_cubit.dart';
import '../../features/pokedex/presentation/cubit/pokemon_detail_cubit.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  // Initialize Hive
  await Hive.initFlutter();

  // ─────────────────────────────────────────────────────────────────────────────
  // Core
  // ─────────────────────────────────────────────────────────────────────────────

  getIt.registerLazySingleton<Dio>(() => Dio());

  // ─────────────────────────────────────────────────────────────────────────────
  // Data Sources
  // ─────────────────────────────────────────────────────────────────────────────

  getIt.registerLazySingleton<PokedexRemoteDataSource>(
    () => PokedexRemoteDataSourceImpl(getIt<Dio>()),
  );

  getIt.registerSingletonAsync<PokedexLocalDataSource>(
    () => PokedexLocalDataSourceImpl.create(),
  );

  // Wait for async registration to complete
  await getIt.allReady();

  // ─────────────────────────────────────────────────────────────────────────────
  // Repositories
  // ─────────────────────────────────────────────────────────────────────────────

  getIt.registerLazySingleton<PokedexRepository>(
    () => PokedexRepositoryImpl(
      remoteDataSource: getIt<PokedexRemoteDataSource>(),
      localDataSource: getIt<PokedexLocalDataSource>(),
    ),
  );

  // ─────────────────────────────────────────────────────────────────────────────
  // Use Cases
  // ─────────────────────────────────────────────────────────────────────────────

  getIt.registerLazySingleton<GetPokemonPageUseCase>(
    () => GetPokemonPageUseCase(getIt<PokedexRepository>()),
  );

  getIt.registerLazySingleton<GetPokemonDetailUseCase>(
    () => GetPokemonDetailUseCase(getIt<PokedexRepository>()),
  );

  // ─────────────────────────────────────────────────────────────────────────────
  // Cubits (Factories - new instance each time)
  // ─────────────────────────────────────────────────────────────────────────────

  getIt.registerFactory<PokedexCubit>(
    () => PokedexCubit(getPokemonPageUseCase: getIt<GetPokemonPageUseCase>()),
  );

  getIt.registerFactory<PokemonDetailCubit>(
    () => PokemonDetailCubit(
      getPokemonDetailUseCase: getIt<GetPokemonDetailUseCase>(),
    ),
  );
}

