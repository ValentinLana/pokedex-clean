import 'package:flutter/material.dart';

import '../../../../app/routes.dart';
import '../../domain/entities/pokemon_entity.dart';
import 'pokemon_card.dart';

class PokedexGrid extends StatelessWidget {
  final List<PokemonEntity> pokemon;
  final bool isLoadingMore;
  final bool hasReachedEnd;
  final ScrollController scrollController;

  const PokedexGrid({
    super.key,
    required this.pokemon,
    required this.isLoadingMore,
    required this.hasReachedEnd,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = _calculateCrossAxisCount(constraints.maxWidth);

        return CustomScrollView(
          key: const PageStorageKey<String>('pokedex_grid'),
          controller: scrollController,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final poke = pokemon[index];
                    return PokemonCard(
                      id: poke.id,
                      name: poke.name,
                      imageUrl: poke.imageUrl,
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRoutes.pokemonDetailPath(poke.id),
                      ),
                    );
                  },
                  childCount: pokemon.length,
                ),
              ),
            ),
            if (isLoadingMore)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
              ),
            if (hasReachedEnd && pokemon.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'You\'ve caught them all!',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  int _calculateCrossAxisCount(double width) {
    if (width < 600) return 2; // Mobile
    if (width < 900) return 4; // Tablet
    if (width < 1200) return 5; // Desktop
    return 6; // Large desktop
  }
}

