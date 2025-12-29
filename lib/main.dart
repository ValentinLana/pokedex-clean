import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/di/service_locator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize dependencies
  await ServiceLocator.instance.init();

  runApp(
    App(
      pokedexCubit: ServiceLocator.instance.createPokedexCubit(),
      pokemonDetailCubitFactory: ServiceLocator.instance.createPokemonDetailCubit,
    ),
  );
}
