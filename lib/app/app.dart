import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/pokedex/presentation/cubit/pokedex_cubit.dart';
import '../features/pokedex/presentation/cubit/pokemon_detail_cubit.dart';
import '../features/pokedex/presentation/pages/pokedex_page.dart';
import '../features/pokedex/presentation/pages/pokemon_detail_page.dart';
import 'routes.dart';

class App extends StatelessWidget {
  final PokedexCubit pokedexCubit;
  final PokemonDetailCubit Function() pokemonDetailCubitFactory;

  const App({
    super.key,
    required this.pokedexCubit,
    required this.pokemonDetailCubitFactory,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clean Poke',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.pokedex,
      onGenerateRoute: _onGenerateRoute,
    );
  }

  Route<Object?>? _onGenerateRoute(RouteSettings settings) {
    final uri = Uri.parse(settings.name ?? '');

    // Match /pokemon/:id
    if (uri.pathSegments.length == 2 &&
        uri.pathSegments[0] == 'pokemon') {
      final id = int.tryParse(uri.pathSegments[1]);
      if (id != null) {
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => BlocProvider<PokemonDetailCubit>(
            create: (_) => pokemonDetailCubitFactory(),
            child: PokemonDetailPage(pokemonId: id),
          ),
        );
      }
    }

    // Default route: Pokedex
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => BlocProvider<PokedexCubit>.value(
        value: pokedexCubit,
        child: const PokedexPage(),
      ),
    );
  }
}
