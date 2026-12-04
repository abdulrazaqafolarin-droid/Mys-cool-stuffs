import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../core/app_config.dart';
import '../../design/app_theme.dart';
import '../../screens/notifications_screen.dart';
import '../auth/auth_models.dart';
import '../faq/faq_screen.dart';
import '../info/info_screens.dart';
import '../media/documents_screen.dart';
import '../payments/payment_screen.dart';
import '../social/leaderboard_screen.dart';
import '../study/calculator_screen.dart';
import '../study/study_screen.dart';
import '../study/syllabus_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _activating = false;

  Future<void> _activate() async {
    final user = widget.controller.user;
    if (user == null) return;
    final code = TextEditingController();
    String? error;

    final result = await showDialog<AppUser>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Activate account'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Enter the code from your order. Demo code: 123456',
              ),
              const SizedBox(height: 12),
              TextField(
                controller: code,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Activation code',
                  border: OutlineInputBorder(),
                ),
              ),
              if (error != null) ...[
                const SizedBox(height: 8),
                Text(
                  error!,
                  style: const TextStyle(color: AppColors.error),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                try {
                  final updated = await widget.controller.auth.activate(
                    user,
                    code.text,
                  );
                  if (context.mounted) Navigator.pop(context, updated);
                } catch (e) {
                  setDialogState(() => error = e.toString());
                }
              },
              child: const Text('Activate'),
            ),
          ],
        ),
      ),
    );
    code.dispose();
    if (result == null) return;
    setState(() => _activating = true);
    await widget.controller.updateUser(result);
    if (mounted) setState(() => _activating = false);
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'Your saved session will be removed from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed == true) await widget.controller.signOut();
  }

  void _soon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature is built in the next pass.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final user = controller.user;
    final theme = Theme.of(context);
    final isDark = controller.themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => NotificationsScreen(
                  center: controller.notifications,
                ),
              ),
            ),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      user?.initials ?? '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'Student',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '@${user?.username ?? ''}',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 6),
                        _StatusChip(activated: user?.activated ?? false),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => EditProfileScreen(
                          controller: widget.controller,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: 'Edit profile',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          _SectionLabel('Account'),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.verified_user_outlined),
                  title: const Text('Activation'),
                  subtitle: Text(
                    (user?.activated ?? false)
                        ? 'Your account is activated'
                        : 'Activate with your order code',
                  ),
                  trailing: _activating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          (user?.activated ?? false) ? 'Active' : 'Activate'),
                  onTap: (user?.activated ?? false) || _activating
                      ? null
                      : _activate,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: const Text('Notifications'),
                  subtitle: const Text('News, results and reminders'),
                  trailing: Switch(
                    value: controller.notificationsEnabled,
                    onChanged: controller.setNotificationsEnabled,
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Dark mode'),
                  subtitle: const Text('Use the dark colour scheme'),
                  value: isDark,
                  onChanged: (value) => controller.setThemeMode(
                    value ? ThemeMode.dark : ThemeMode.light,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _SectionLabel('Learning'),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.school_outlined),
                  title: const Text('Study past questions'),
                  subtitle: const Text(
                      'Subject-by-subject practice with explanations'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => StudyScreen(
                        repository: widget.controller.exams,
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.list_alt_outlined),
                  title: const Text('Syllabus'),
                  subtitle: const Text('JAMB and WAEC topic outlines'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const SyllabusScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.calculate_outlined),
                  title: const Text('Calculator'),
                  subtitle: const Text('Basic expression calculator'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CalculatorScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.help_outline),
                  title: const Text('FAQ / Q&A'),
                  subtitle: const Text('Account, exams and payment answers'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const FaqScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.insights_outlined),
                  title: const Text('My results'),
                  subtitle:
                      const Text('Performance history and score breakdown'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _soon('Result history'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.emoji_events_outlined),
                  title: const Text('Leaderboard'),
                  subtitle: const Text('Daily, weekly and challenge rankings'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const LeaderboardScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.folder_open_outlined),
                  title: const Text('Documents'),
                  subtitle: const Text('PDF and DOC downloads'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const DocumentsScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.payments_outlined),
                  title: const Text('Payments'),
                  subtitle: const Text(
                      'Activation, Google Pay, Flutterwave, Paystack'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PaymentScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _SectionLabel('School information'),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.menu_book_outlined),
                  title: const Text('Brochure'),
                  subtitle: const Text('Courses and entry requirements'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const BrochureScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.support_agent),
                  title: const Text('Contact / support'),
                  subtitle: const Text('Website, email and phone'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ContactScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.miscellaneous_services_outlined),
                  title: const Text('Services'),
                  subtitle: const Text('JAMB, WAEC, NECO, Post-UTME and more'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ServicesScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _SectionLabel('About'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('App mode'),
                  subtitle: Text(
                    AppConfig.demoMode
                        ? 'Demo data - no backend required'
                        : 'Live API - ${AppConfig.baseUrl}',
                  ),
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.description_outlined),
                  title: Text('Version'),
                  subtitle: Text('1.0.0 - reusable reconstruction'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout, color: AppColors.error),
            label: const Text(
              'Sign out',
              style: TextStyle(color: AppColors.error),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Independent interoperability research. Not affiliated with MySchool.',
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.activated});

  final bool activated;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: activated ? AppColors.mint : AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Text(
        activated ? 'Activated' : 'Not activated',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: activated ? AppColors.success : AppColors.primaryDeep,
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              letterSpacing: 0.8,
              color: AppColors.inkFaint,
            ),
      ),
    );
  }
}
