import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/pokemon_stat_entity.dart';
import '../cubit/pokemon_detail_cubit.dart';
import '../cubit/pokemon_detail_state.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/pokemon_stat_bar.dart';
import '../widgets/pokemon_type_chip.dart';

class PokemonDetailPage extends StatefulWidget {
  final int pokemonId;

  const PokemonDetailPage({
    super.key,
    required this.pokemonId,
  });

  @override
  State<PokemonDetailPage> createState() => _PokemonDetailPageState();
}

class _PokemonDetailPageState extends State<PokemonDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<PokemonDetailCubit>().loadPokemonDetail(widget.pokemonId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Pokémon #${widget.pokemonId.toString().padLeft(3, '0')}'),
      ),
      body: BlocBuilder<PokemonDetailCubit, PokemonDetailState>(
        builder: (context, state) {
          return switch (state) {
            PokemonDetailInitial() ||
            PokemonDetailLoading() =>
              const LoadingView(message: 'Loading details...'),
            PokemonDetailLoaded(pokemon: final pokemon) =>
              _PokemonDetailContent(
                pokemonId: widget.pokemonId,
                name: pokemon.name,
                imageUrl: pokemon.imageUrl,
                types: pokemon.types,
                stats: pokemon.stats,
              ),
            PokemonDetailError(message: final message) => ErrorView(
                message: message,
                onRetry: () => context
                    .read<PokemonDetailCubit>()
                    .loadPokemonDetail(widget.pokemonId),
              ),
          };
        },
      ),
    );
  }
}

class _PokemonDetailContent extends StatelessWidget {
  final int pokemonId;
  final String name;
  final String imageUrl;
  final List<String> types;
  final List<PokemonStatEntity> stats;

  const _PokemonDetailContent({
    required this.pokemonId,
    required this.name,
    required this.imageUrl,
    required this.types,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 600;

        if (isWide) {
          return _buildWideLayout(context, theme, colorScheme);
        }
        return _buildNarrowLayout(context, theme, colorScheme);
      },
    );
  }

  Widget _buildNarrowLayout(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildImageSection(colorScheme),
          const SizedBox(height: 24),
          _buildInfoSection(theme, colorScheme),
        ],
      ),
    );
  }

  Widget _buildWideLayout(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: _buildImageSection(colorScheme),
              ),
              const SizedBox(width: 32),
              Expanded(
                flex: 3,
                child: _buildInfoSection(theme, colorScheme),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageSection(ColorScheme colorScheme) {
    return Card(
      elevation: 4,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colorScheme.surfaceContainerHighest,
              colorScheme.surface,
            ],
          ),
        ),
        child: AspectRatio(
          aspectRatio: 1,
          child: Hero(
            tag: 'pokemon-$pokemonId',
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.contain,
              placeholder: (context, url) => const Center(
                child: CircularProgressIndicator(),
              ),
              errorWidget: (context, url, error) => Icon(
                Icons.catching_pokemon,
                size: 100,
                color: colorScheme.outline,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoSection(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '#${pokemonId.toString().padLeft(3, '0')}',
          style: theme.textTheme.titleMedium?.copyWith(
            color: colorScheme.outline,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _capitalize(name),
          style: theme.textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: types.map((type) => PokemonTypeChip(type: type)).toList(),
        ),
        const SizedBox(height: 32),
        Text(
          'Base Stats',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ...stats.map((stat) => PokemonStatBar(stat: stat)),
      ],
    );
  }

  String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}
