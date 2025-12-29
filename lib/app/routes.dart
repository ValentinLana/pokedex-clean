abstract class AppRoutes {
  static const String pokedex = '/';
  static const String pokemonDetail = '/pokemon';

  static String pokemonDetailPath(int id) => '$pokemonDetail/$id';
}

