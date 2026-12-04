import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../design/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/skeleton.dart';
import 'legacy8_core.dart';

class StoreItem {
  const StoreItem({
    required this.id,
    required this.title,
    this.price = 0,
    this.category,
    this.description,
    this.image,
  });

  final String id;
  final String title;
  final int price;
  final String? category;
  final String? description;
  final String? image;

  factory StoreItem.fromJson(Map<String, dynamic> json) {
    String pick(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value != null && value.toString().isNotEmpty) {
          return value.toString();
        }
      }
      return '';
    }

    return StoreItem(
      id: pick(['id', 'item_id', 'product_id']).toString(),
      title: pick(['title', 'name', 'item_name']),
      price: int.tryParse(pick(['price', 'amount', 'cost'])) ?? 0,
      category: pick(['category', 'category_name']),
      description: pick(['description', 'about', 'summary']),
      image: pick(['image', 'thumbnail', 'cover']),
    );
  }
}

class CartItem {
  const CartItem({required this.item, this.quantity = 1});

  final StoreItem item;
  final int quantity;

  int get total => item.price * quantity;

  CartItem copyWith({int? quantity}) =>
      CartItem(item: item, quantity: quantity ?? this.quantity);
}

/// Repository for `/api/shop/store-data` and `/api/shop/checkout`.
class StoreRepository {
  StoreRepository({required this.api, this.demoMode = false});

  final ApiClient api;
  final bool demoMode;

  Future<List<StoreItem>> items({String? category}) async {
    if (demoMode) return _demoItems();
    final data = await api.getList(
      Legacy8Endpoints.shopStoreData,
      legacyQuery(limit: 50, source: 'mobile'),
    );
    return data
        .whereType<Map>()
        .map((row) => StoreItem.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  Future<List<StoreItem>> materials() async {
    if (demoMode) return _demoItems().where((item) => item.category == 'Materials').toList();
    final data = await api.getList(
      Legacy8Endpoints.materials,
      legacyQuery(limit: 50, source: 'mobile'),
    );
    return data
        .whereType<Map>()
        .map((row) => StoreItem.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  Future<Map<String, dynamic>> checkout(List<CartItem> items) async {
    if (demoMode) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      final total = items.fold<int>(0, (sum, item) => sum + item.total);
      return {'status': '1', 'order_id': 'demo-${DateTime.now().millisecondsSinceEpoch}', 'total': total};
    }
    return api.getObject(
      Legacy8Endpoints.shopCheckout,
      legacyQuery(source: 'mobile'),
    );
  }

  static List<StoreItem> _demoItems() {
    return const [
      StoreItem(
        id: '1',
        title: 'CBT access - 1 month',
        price: 2500,
        category: 'CBT Access',
        description: 'Unlimited practice for 30 days.',
      ),
      StoreItem(
        id: '2',
        title: 'Past questions bundle',
        price: 3500,
        category: 'Past Questions',
        description: 'JAMB, WAEC and NECO bundle.',
      ),
      StoreItem(
        id: '3',
        title: 'Physics video lessons',
        price: 2000,
        category: 'Materials',
        description: 'Downloadable lessons.',
      ),
    ];
  }
}

/// MySchool store screen (`/store`).
class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key, required this.repository});

  final StoreRepository repository;

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  List<StoreItem>? _items;
  String? _error;
  final List<CartItem> _cart = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await widget.repository.items();
      if (!mounted) return;
      setState(() {
        _items = items;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _items = const [];
        _error = error.toString();
      });
    }
  }

  void _addToCart(StoreItem item) {
    setState(() {
      final existing = _cart.indexWhere((entry) => entry.item.id == item.id);
      if (existing >= 0) {
        _cart[existing] = _cart[existing].copyWith(
          quantity: _cart[existing].quantity + 1,
        );
      } else {
        _cart.add(CartItem(item: item));
      }
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${item.title} added to cart')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Scaffold(
      appBar: AppBar(
        title: const Text('MySchool Store'),
        actions: [
          IconButton(
            icon: Badge(
              label: Text('${_cart.length}'),
              isLabelVisible: _cart.isNotEmpty,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => StoreCartScreen(
                    repository: widget.repository,
                    cart: List<CartItem>.from(_cart),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: items == null && _error == null
          ? const FeedSkeleton()
          : _error != null && (items == null || items.isEmpty)
              ? ErrorState(message: _error!, onRetry: _load)
              : RefreshIndicator(
                  onRefresh: _load,
                  color: AppColors.primary,
                  child: items == null || items.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: const [
                            SizedBox(height: 48),
                            EmptyState(
                              icon: Icons.storefront_outlined,
                              title: 'No items yet',
                              message: 'Store items will appear here.',
                            ),
                          ],
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(16),
                          itemCount: items.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'NGN ${item.price}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                  if (item.description?.isNotEmpty ?? false)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        item.description!,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ),
                                  const SizedBox(height: 12),
                                  FilledButton(
                                    onPressed: () => _addToCart(item),
                                    child: const Text('Add to cart'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
    );
  }
}

/// Cart screen (`/store/cart`).
class StoreCartScreen extends StatefulWidget {
  const StoreCartScreen({
    super.key,
    required this.repository,
    required this.cart,
  });

  final StoreRepository repository;
  final List<CartItem> cart;

  @override
  State<StoreCartScreen> createState() => _StoreCartScreenState();
}

class _StoreCartScreenState extends State<StoreCartScreen> {
  late final List<CartItem> _items = List<CartItem>.from(widget.cart);
  bool _busy = false;

  int get _total => _items.fold(0, (sum, item) => sum + item.total);

  Future<void> _checkout() async {
    if (_items.isEmpty) return;
    setState(() => _busy = true);
    try {
      final result = await widget.repository.checkout(_items);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order created: ${result['order_id'] ?? ''}')),
      );
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: _items.isEmpty
          ? const EmptyState(
              icon: Icons.shopping_cart_outlined,
              title: 'Cart is empty',
              message: 'Add items from the store.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final entry = _items[index];
                return AppCard(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(entry.item.title),
                    subtitle: Text('Quantity: ${entry.quantity}'),
                    trailing: Text('NGN ${entry.total}'),
                  ),
                );
              },
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _busy ? null : _checkout,
            child: Text(_busy ? 'Processing...' : 'Checkout - NGN $_total'),
          ),
        ),
      ),
    );
  }
}

class StoreModule {
  StoreModule._();

  static const String route = Legacy8Routes.store;

  static Widget screen({required ApiClient api, bool demoMode = false}) {
    return StoreScreen(
      repository: StoreRepository(api: api, demoMode: demoMode),
    );
  }
}
