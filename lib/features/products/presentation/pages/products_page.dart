import 'package:cifarx_assesment/core/constants/app_colors.dart';
import 'package:cifarx_assesment/features/auth/presentation/pages/login_page.dart';
import 'package:cifarx_assesment/features/products/presentation/bloc/products_bloc.dart';
import 'package:cifarx_assesment/features/products/presentation/bloc/products_event.dart';
import 'package:cifarx_assesment/features/products/presentation/bloc/products_state.dart';
import 'package:cifarx_assesment/features/products/presentation/widgets/error_widget.dart';
import 'package:cifarx_assesment/features/products/presentation/widgets/offline_indicator.dart';
import 'package:cifarx_assesment/features/products/presentation/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<ProductsBloc>().add(const LoadProductsEvent());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<ProductsBloc>().add(const LoadMoreProductsEvent());
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(title: const Text('Products')),
      body: BlocConsumer<ProductsBloc, ProductsState>(
        listener: (context, state) async {
          if (state is ProductsError && state.isUnauthorized) {
            await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const LoginPage(),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is ProductsLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is ProductsError && !state.isUnauthorized) {
            return ErrorDisplayWidget(
              message: state.message,
              onRetry: () {
                context.read<ProductsBloc>().add(const LoadProductsEvent());
              },
            );
          }

          if (state is ProductsEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No products found',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            );
          }

          if (state is ProductsLoaded) {
            return Column(
              children: [
                // Offline indicator
                if (state.isOffline) const OfflineIndicator(),

                // Products list
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      context.read<ProductsBloc>().add(
                        const RefreshProductsEvent(),
                      );
                      await Future.delayed(const Duration(seconds: 1));
                    },
                    child: ListView.builder(
                      controller: _scrollController,
                      itemCount: state.hasReachedMax
                          ? state.products.length
                          : state.products.length + 1,
                      itemBuilder: (context, index) {
                        if (index >= state.products.length) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        return ProductCard(product: state.products[index]);
                      },
                    ),
                  ),
                ),
              ],
            );
          }

          return Container();
        },
      ),
    );
  }
}
