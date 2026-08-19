import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/products_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/search_bar.dart' as custom;

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(productsProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsState = ref.watch(productsProvider);
    final user = ref.watch(authProvider).user;

    return Scaffold(
      appBar: AppBar(
        title: Text('Bonjour ${user?.firstName ?? ''}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Déconnexion',
            onPressed: () {
              ref.read(authProvider.notifier).logout();
              context.go('/login');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const custom.SearchBar(),
          Expanded(
            child: _buildContent(productsState),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(ProductsState state) {
    switch (state.status) {
      case ProductsStatus.initial:
      case ProductsStatus.loading:
        return const Center(child: CircularProgressIndicator());

      case ProductsStatus.error:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
              const SizedBox(height: 16),
              Text(state.errorMessage ?? 'Erreur'),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: () => ref.read(productsProvider.notifier).refresh(),
                child: const Text('Réessayer'),
              ),
            ],
          ),
        );

      case ProductsStatus.loaded:
        final searchQuery = ref.watch(searchQueryProvider);
        final products = searchQuery.isEmpty
            ? state.products
            : ref.watch(searchResultsProvider).valueOrNull ?? [];

        if (products.isEmpty) {
          return const Center(child: Text('Aucun produit trouvé.'));
        }

        return RefreshIndicator(
          onRefresh: () => ref.read(productsProvider.notifier).refresh(),
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(8),
            itemCount: products.length + (state.hasMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == products.length) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final product = products[index];
              return ProductCard(
                product: product,
                onTap: () => context.push('/products/${product.id}'),
              );
            },
          ),
        );
    }
  }
}
