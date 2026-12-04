import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../design/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/skeleton.dart';
import 'legacy8_core.dart';

class BrochureCategory {
  const BrochureCategory({
    required this.id,
    required this.name,
    this.slug,
  });

  final String id;
  final String name;
  final String? slug;

  factory BrochureCategory.fromJson(Map<String, dynamic> json) {
    String pick(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value != null && value.toString().isNotEmpty) {
          return value.toString();
        }
      }
      return '';
    }

    return BrochureCategory(
      id: pick(['id', 'category_id']).toString(),
      name: pick(['name', 'title', 'category']),
      slug: pick(['slug', 'category_slug']),
    );
  }
}

class BrochureInstitution {
  const BrochureInstitution({
    required this.id,
    required this.name,
    this.slug,
    this.category,
    this.description,
  });

  final String id;
  final String name;
  final String? slug;
  final String? category;
  final String? description;

  factory BrochureInstitution.fromJson(Map<String, dynamic> json) {
    String pick(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value != null && value.toString().isNotEmpty) {
          return value.toString();
        }
      }
      return '';
    }

    return BrochureInstitution(
      id: pick(['id', 'institution_id']).toString(),
      name: pick(['name', 'title', 'institution']),
      slug: pick(['slug', 'institution_slug']),
      category: pick(['category', 'category_name']),
      description: pick(['description', 'about', 'summary']),
    );
  }
}

class BrochureCourse {
  const BrochureCourse({
    required this.id,
    required this.name,
    this.slug,
    this.requirements,
  });

  final String id;
  final String name;
  final String? slug;
  final String? requirements;

  factory BrochureCourse.fromJson(Map<String, dynamic> json) {
    String pick(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value != null && value.toString().isNotEmpty) {
          return value.toString();
        }
      }
      return '';
    }

    return BrochureCourse(
      id: pick(['id', 'course_id']).toString(),
      name: pick(['name', 'title', 'course']),
      slug: pick(['slug', 'course_slug']),
      requirements: pick(['requirements', 'entry_requirements', 'about']),
    );
  }
}

/// Repository for the recovered `/api/classroom/brochure` endpoint.
class BrochureRepository {
  BrochureRepository({required this.api, this.demoMode = false});

  final ApiClient api;
  final bool demoMode;

  Future<List<BrochureInstitution>> institutions() async {
    if (demoMode) return _demoInstitutions();
    final data = await api.getList(
      Legacy8Endpoints.brochure,
      legacyQuery(limit: 100, source: 'mobile'),
    );
    return data
        .whereType<Map>()
        .map((row) =>
            BrochureInstitution.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  Future<List<BrochureCategory>> categories(
    List<BrochureInstitution> items,
  ) async {
    final names = <String>{};
    final categories = <BrochureCategory>[];
    for (final item in items) {
      final name = item.category;
      if (name == null || name.isEmpty || !names.add(name)) continue;
      categories.add(BrochureCategory(id: name, name: name, slug: name));
    }
    return categories;
  }

  static List<BrochureInstitution> _demoInstitutions() {
    return const [
      BrochureInstitution(
        id: '1',
        name: 'University of Ibadan',
        category: 'University',
        description: 'First-generation university in Oyo State.',
      ),
      BrochureInstitution(
        id: '2',
        name: 'Obafemi Awolowo University',
        category: 'University',
        description: 'Research university in Ile-Ife.',
      ),
      BrochureInstitution(
        id: '3',
        name: 'Yaba College of Technology',
        category: 'Polytechnic',
        description: 'Technology-focused institution in Lagos.',
      ),
    ];
  }
}

/// JAMB brochure screen (`/study/jamb-brochure`).
class BrochureScreen extends StatefulWidget {
  const BrochureScreen({super.key, required this.repository});

  final BrochureRepository repository;

  @override
  State<BrochureScreen> createState() => _BrochureScreenState();
}

class _BrochureScreenState extends State<BrochureScreen> {
  List<BrochureInstitution>? _items;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await widget.repository.institutions();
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
      appBar: AppBar(title: const Text('JAMB Brochure')),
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
                              icon: Icons.school_outlined,
                              title: 'No institutions yet',
                              message: 'Brochure entries will appear here.',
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
                                    item.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall,
                                  ),
                                  if (item.category?.isNotEmpty ?? false)
                                    Text(
                                      item.category!,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall,
                                    ),
                                  const SizedBox(height: 8),
                                  Text(
                                    item.description ?? '',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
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

class BrochureModule {
  BrochureModule._();

  static const String route = Legacy8Routes.jambBrochure;

  static Widget screen({required ApiClient api, bool demoMode = false}) {
    return BrochureScreen(
      repository: BrochureRepository(api: api, demoMode: demoMode),
    );
  }
}
