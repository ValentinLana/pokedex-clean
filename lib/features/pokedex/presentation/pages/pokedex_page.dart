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
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isNearBottom) {
      context.read<PokedexCubit>().loadNextPage();
    }
  }

  bool get _isNearBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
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
          return switch (state) {
            PokedexInitial() => const LoadingView(
                message: 'Initializing...',
              ),
            PokedexLoading(isFirstLoad: true) => const LoadingView(
                message: 'Loading Pokémon...',
              ),
            PokedexLoading(currentPokemon: final pokemon) => PokedexGrid(
                pokemon: pokemon,
                isLoadingMore: true,
                hasReachedEnd: false,
                scrollController: _scrollController,
              ),
            PokedexLoaded(pokemon: []) => EmptyView(
                message: 'No Pokémon found',
                onRefresh: () => context.read<PokedexCubit>().refresh(),
              ),
            PokedexLoaded(
              pokemon: final pokemon,
              hasReachedEnd: final hasReachedEnd,
            ) =>
              RefreshIndicator(
                onRefresh: () => context.read<PokedexCubit>().refresh(),
                child: PokedexGrid(
                  pokemon: pokemon,
                  isLoadingMore: false,
                  hasReachedEnd: hasReachedEnd,
                  scrollController: _scrollController,
                ),
              ),
            PokedexError(message: final message, currentPokemon: []) =>
              ErrorView(
                message: message,
                onRetry: () => context.read<PokedexCubit>().refresh(),
              ),
            PokedexError(currentPokemon: final pokemon) => PokedexGrid(
                pokemon: pokemon,
                isLoadingMore: false,
                hasReachedEnd: true,
                scrollController: _scrollController,
              ),
          };
        },
      ),
    );
  }
}

