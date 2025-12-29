import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/pokedex_cubit.dart';
import '../cubit/pokedex_state.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/pokedex_grid.dart';

class PokedexPage extends StatefulWidget {
  const PokedexPage({super.key});

  @override
  State<PokedexPage> createState() => _PokedexPageState();
}

class _PokedexPageState extends State<PokedexPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<PokedexCubit>().loadInitialPage();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    final threshold = maxScroll * 0.9;

    if (currentScroll < threshold) return;

    final state = context.read<PokedexCubit>().state;

    if (state is PokedexLoaded && !state.hasReachedEnd) {
      context.read<PokedexCubit>().loadNextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokédex'),
        centerTitle: true,
      ),
      body: BlocBuilder<PokedexCubit, PokedexState>(
        builder: (context, state) {
          if (state is PokedexInitial ||
              (state is PokedexLoading && state.isFirstLoad)) {
            return const LoadingView(message: 'Loading Pokémon...');
          }

          final pokemon = switch (state) {
            PokedexLoading(currentPokemon: final p) => p,
            PokedexLoaded(pokemon: final p) => p,
            PokedexError(currentPokemon: final p) => p,
            _ => <dynamic>[],
          };

          if (pokemon.isEmpty && state is! PokedexLoading) {
            if (state is PokedexError) {
              return ErrorView(
                message: state.message,
                onRetry: () => context.read<PokedexCubit>().refresh(),
              );
            }
            return EmptyView(
              message: 'No Pokémon found',
              onRefresh: () => context.read<PokedexCubit>().refresh(),
            );
          }

          final isLoadingMore = state is PokedexLoading && !state.isFirstLoad;
          final hasReachedEnd = state is PokedexLoaded && state.hasReachedEnd ||
              state is PokedexError;

          return RefreshIndicator(
            onRefresh: () => context.read<PokedexCubit>().refresh(),
            child: PokedexGrid(
              pokemon: pokemon.cast(),
              isLoadingMore: isLoadingMore,
              hasReachedEnd: hasReachedEnd,
              scrollController: _scrollController,
            ),
          );
        },
      ),
    );
  }
}
