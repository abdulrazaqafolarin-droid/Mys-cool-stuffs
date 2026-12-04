import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../design/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/skeleton.dart';
import 'legacy8_core.dart';

class MarketplaceAd {
  const MarketplaceAd({
    required this.id,
    required this.title,
    this.price = 0,
    this.slug,
    this.description,
    this.seller,
    this.inStock = true,
  });

  final String id;
  final String title;
  final int price;
  final String? slug;
  final String? description;
  final String? seller;
  final bool inStock;

  factory MarketplaceAd.fromJson(Map<String, dynamic> json) {
    String pick(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value != null && value.toString().isNotEmpty) {
          return value.toString();
        }
      }
      return '';
    }

    final stock = pick(['in_stock', 'stock', 'availability']).toLowerCase();
    return MarketplaceAd(
      id: pick(['id', 'ad_id']).toString(),
      title: pick(['title', 'name', 'ad_title']),
      price: int.tryParse(pick(['price', 'amount'])) ?? 0,
      slug: pick(['slug', 'ad_slug']),
      description: pick(['description', 'about', 'summary']),
      seller: pick(['seller', 'seller_name', 'owner']),
      inStock: stock.isEmpty ? true : !stock.contains('out'),
    );
  }
}

/// Repository for `/api/marketplace` and member ads endpoints.
class MarketplaceRepository {
  MarketplaceRepository({required this.api, this.demoMode = false});

  final ApiClient api;
  final bool demoMode;

  Future<List<MarketplaceAd>> ads({String? slug}) async {
    if (demoMode) return _demoAds();
    final data = await api.getList(
      slug == null
          ? Legacy8Endpoints.marketplace
          : '${Legacy8Endpoints.marketplace}/$slug',
      legacyQuery(limit: 50, source: 'mobile'),
    );
    return data
        .whereType<Map>()
        .map((row) => MarketplaceAd.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  Future<List<MarketplaceAd>> memberAds() async {
    if (demoMode) return _demoAds();
    final data = await api.getList(
      Legacy8Endpoints.memberMarketplace,
      legacyQuery(limit: 50, source: 'mobile'),
    );
    return data
        .whereType<Map>()
        .map((row) => MarketplaceAd.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  Future<Map<String, dynamic>> createAd(Map<String, dynamic> payload) async {
    if (demoMode) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return {'status': '1', 'id': 'demo-${DateTime.now().millisecondsSinceEpoch}'};
    }
    return api.getObject(
      Legacy8Endpoints.memberMarketplaceCreate,
      legacyQuery(source: 'mobile'),
    );
  }

  static List<MarketplaceAd> _demoAds() {
    return const [
      MarketplaceAd(
        id: '1',
        title: 'Used Physics textbook',
        price: 3000,
        seller: 'Grace Mbah',
        description: 'Good condition, JAMB edition.',
      ),
      MarketplaceAd(
        id: '2',
        title: 'Scientific calculator',
        price: 4500,
        seller: 'Tunde Akere',
        description: 'Approved for JAMB and WAEC.',
      ),
      MarketplaceAd(
        id: '3',
        title: 'Past question pack (PDF)',
        price: 1500,
        seller: 'Ada Obi',
        description: '2020-2024 bundle.',
      ),
    ];
  }
}

/// Marketplace screen (`/marketplace`).
class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key, required this.repository});

  final MarketplaceRepository repository;

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  List<MarketplaceAd>? _items;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await widget.repository.ads();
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

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Scaffold(
      appBar: AppBar(title: const Text('Marketplace')),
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
                              icon: Icons.store_mall_directory_outlined,
                              title: 'No ads yet',
                              message: 'Listings will appear here.',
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
                            final ad = items[index];
                            return AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          ad.title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall,
                                        ),
                                      ),
                                      Text(
                                        'NGN ${ad.price}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                    ],
                                  ),
                                  if (ad.seller?.isNotEmpty ?? false)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(
                                        ad.seller!,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall,
                                      ),
                                    ),
                                  if (ad.description?.isNotEmpty ?? false)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        ad.description!,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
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

class MarketplaceModule {
  MarketplaceModule._();

  static const String route = Legacy8Routes.marketplace;

  static Widget screen({required ApiClient api, bool demoMode = false}) {
    return MarketplaceScreen(
      repository: MarketplaceRepository(api: api, demoMode: demoMode),
    );
  }
}
