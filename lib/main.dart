import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/di/injection.dart';
import 'features/pokedex/presentation/cubit/pokedex_cubit.dart';
import 'features/pokedex/presentation/cubit/pokemon_detail_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Setup dependency injection
  await setupDependencies();

  runApp(
    App(
      pokedexCubit: getIt<PokedexCubit>(),
      pokemonDetailCubitFactory: () => getIt<PokemonDetailCubit>(),
    ),
  );
}
