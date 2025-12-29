/// Builds a direct URL to a Pokémon's official artwork sprite.
///
/// This utility constructs the sprite URL using the Pokémon's ID, pointing
/// directly to the PokéAPI GitHub sprites repository.
///
/// ## Why use this instead of fetching from the API?
///
/// The PokéAPI list endpoint (`/pokemon`) returns only the Pokémon name and
/// a URL to its detail endpoint. To get the sprite URL via API, you would need
/// to make an additional request to `/pokemon/{id}` for **each** Pokémon in
/// the list.
///
/// For a list of 20 Pokémon, that's **20 extra API calls** just to get images.
///
/// Since PokéAPI stores all sprites in a public GitHub repository with a
/// predictable URL pattern, we can construct the URL directly from the ID,
/// eliminating unnecessary network requests and significantly improving
/// performance.
///
/// ## URL Pattern
/// ```
/// https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/{id}.png
/// ```
///
/// ## Example
/// ```dart
/// final url = buildPokemonSpriteUrl(25); // Pikachu
/// // Returns: https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/25.png
/// ```
String buildPokemonSpriteUrl(int id) {
  return 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png';
}

