import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/app.dart';
import 'features/pokedex/data/datasources/local/pokedex_local_data_source.dart';
import 'features/pokedex/data/datasources/remote/pokedex_remote_data_source.dart';
import 'features/pokedex/data/repositories/pokedex_repository_impl.dart';
import 'features/pokedex/domain/usecases/get_pokemon_detail_use_case.dart';
import 'features/pokedex/domain/usecases/get_pokemon_page_use_case.dart';
import 'features/pokedex/presentation/cubit/pokedex_cubit.dart';
import 'features/pokedex/presentation/cubit/pokemon_detail_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Create dependencies
  final dio = Dio();
  final localDataSource = await PokedexLocalDataSourceImpl.create();
  final remoteDataSource = PokedexRemoteDataSourceImpl(dio);

  final repository = PokedexRepositoryImpl(
    remoteDataSource: remoteDataSource,
    localDataSource: localDataSource,
  );

  final getPokemonPageUseCase = GetPokemonPageUseCase(repository);
  final getPokemonDetailUseCase = GetPokemonDetailUseCase(repository);

  // Create Cubits
  final pokedexCubit = PokedexCubit(
    getPokemonPageUseCase: getPokemonPageUseCase,
  );

  runApp(
    App(
      pokedexCubit: pokedexCubit,
      pokemonDetailCubitFactory: () => PokemonDetailCubit(
        getPokemonDetailUseCase: getPokemonDetailUseCase,
      ),
    ),
  );
}
