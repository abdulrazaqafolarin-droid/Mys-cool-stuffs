import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_config.dart';
import '../../design/app_theme.dart';
import '../../widgets/app_card.dart';

class _Course {
  const _Course(this.name, this.faculty, this.requirements);

  final String name;
  final String faculty;
  final String requirements;
}

const _courses = <_Course>[
  _Course('Medicine and Surgery', 'Health Sciences',
      '5 O-level credits including Biology, Chemistry, Physics, English and Maths; JAMB 280+.'),
  _Course('Law', 'Law',
      '5 O-level credits including English and Literature; JAMB 250+.'),
  _Course('Computer Science', 'Science',
      '5 O-level credits including Maths, English, Physics and Chemistry; JAMB 220+.'),
  _Course('Mechanical Engineering', 'Engineering',
      '5 O-level credits including Maths, Physics, Chemistry and English; JAMB 220+.'),
  _Course('Accounting', 'Management Sciences',
      '5 O-level credits including Maths, English and Economics; JAMB 200+.'),
  _Course('Mass Communication', 'Social Sciences',
      '5 O-level credits including English and Literature; JAMB 210+.'),
  _Course('Nursing Science', 'Health Sciences',
      '5 O-level credits including Biology, Chemistry, Physics and English; JAMB 240+.'),
  _Course('Architecture', 'Environmental Sciences',
      '5 O-level credits including Maths, Physics, Chemistry and English; JAMB 210+.'),
];

class BrochureScreen extends StatefulWidget {
  const BrochureScreen({super.key});

  @override
  State<BrochureScreen> createState() => _BrochureScreenState();
}

class _BrochureScreenState extends State<BrochureScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = _courses
        .where(
          (course) =>
              _query.isEmpty ||
              course.name.toLowerCase().contains(_query.toLowerCase()) ||
              course.faculty.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Brochure')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          TextField(
            onChanged: (value) => setState(() => _query = value.trim()),
            decoration: const InputDecoration(
              hintText: 'Search course or faculty',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          ...items.map(
            (course) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(course.name, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(course.faculty, style: theme.textTheme.labelSmall),
                    const SizedBox(height: 8),
                    Text(
                      course.requirements,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: Center(child: Text('No course matches your search.')),
            ),
          Text(
            'Demo brochure. Replace with the licensed institution data or the '
            'recovered brochure endpoint.',
            style: theme.textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  Future<void> _open(BuildContext context, Uri uri) async {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the link.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contact / support')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MySchool support',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Use the original channels for account, payment and exam '
                  'issues.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _ContactTile(
            icon: Icons.language,
            title: 'Website',
            subtitle: AppConfig.baseUrl,
            onTap: () => _open(context, Uri.parse(AppConfig.baseUrl)),
          ),
          const SizedBox(height: 10),
          _ContactTile(
            icon: Icons.email_outlined,
            title: 'Email',
            subtitle: 'support@myschool.ng',
            onTap: () => _open(
              context,
              Uri.parse('mailto:support@myschool.ng'),
            ),
          ),
          const SizedBox(height: 10),
          _ContactTile(
            icon: Icons.phone_outlined,
            title: 'Phone',
            subtitle: 'Use the number published on the website',
            onTap: () => _open(context, Uri.parse('tel:+2348000000000')),
          ),
          const SizedBox(height: 10),
          _ContactTile(
            icon: Icons.chat_bubble_outline,
            title: 'Community chat',
            subtitle: 'Open the Social tab for demo conversations',
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.labelLarge),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  static const _services = [
    ('JAMB UTME', 'Registration, syllabus, past questions and mock exams.'),
    ('Direct Entry', 'Guidance for ND, HND and A-level candidates.'),
    ('WAEC / NECO', 'Syllabus, practice questions and result guidance.'),
    ('Post-UTME', 'Screening updates, requirements and preparation.'),
    ('Scholarships', 'Current scholarship notices and application tips.'),
    ('Project materials', 'Guides and document downloads.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Services')),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        itemCount: _services.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final service = _services[index];
          return AppCard(
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.checklist_rtl,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.$1,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        service.$2,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
