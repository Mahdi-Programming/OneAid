import 'package:flutter/material.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../data/app_data.dart';
import 'package:provider/provider.dart';
import '../l10n/strings.dart';
import '../state/profile_state.dart';
import '../state/session.dart';
import '../widgets/cards.dart';
import '../widgets/common_widgets.dart';
import '../widgets/eligibility_card.dart';
import '../widgets/language_toggle.dart';
import '../widgets/motion.dart';
import 'donor_profile_screen.dart';
import 'donor_search_screen.dart';
import 'request_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      _DashboardTab(onProfile: () => setState(() => _index = 3)),
      const DonorSearchScreen(),
      const RequestListScreen(),
      const DonorProfileScreen(),
    ];
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _index = 0);
      },
      child: Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home, color: AppColors.primary),
              label: context.tr('nav_home')),
          NavigationDestination(
              icon: const Icon(Icons.search),
              label: context.tr('nav_donors')),
          NavigationDestination(
              icon: const Icon(Icons.list_alt),
              label: context.tr('nav_requests')),
          NavigationDestination(
              icon: const Icon(Icons.person_outline),
              label: context.tr('nav_profile')),
        ],
      ),
    ));
  }
}

class _DashboardTab extends StatelessWidget {
  final VoidCallback onProfile;
  const _DashboardTab({required this.onProfile});

  String _greeting(BuildContext c) {
    final n = c.watch<ProfileState>().name.trim();
    if (n.isEmpty) return c.tr('welcome_back');
    return c.tr('hello_n').replaceAll('{n}', n.split(' ').first);
  }

  Widget _title(String text, {VoidCallback? onMore, String? more}) => Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 10),
        child: Row(children: [
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w800)),
          ),
          if (onMore != null)
            TextButton(onPressed: onMore, child: Text(more ?? '')),
        ]),
      );

  Widget _groupTile(BuildContext c, String g) => InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () =>
            Navigator.pushNamed(c, Routes.donorSearch, arguments: g),
        child: Container(
          width: 68,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
              color: AppColors.tint, borderRadius: BorderRadius.circular(14)),
          child: Text(g,
              style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                  fontSize: 16)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppData.instance,
      builder: (context, _) {
        final open =
            AppData.instance.requests.where((r) => !r.mine).take(3).toList();
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  children: [
                    Row(children: [
                      _Avatar(onTap: onProfile),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_greeting(context),
                                style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800)),
                            Text(context.tr('save_life'),
                                style:
                                    const TextStyle(color: AppColors.muted)),
                          ],
                        ),
                      ),
                      const LanguageToggle(),
                    ]),
                    const SizedBox(height: 18),
                    StaggerIn(
                      index: 0,
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                            gradient: appGradient,
                            borderRadius: BorderRadius.circular(20)),
                        child: Row(children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(context.tr('emerg_t'),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800)),
                                const SizedBox(height: 4),
                                Text(context.tr('emerg_d'),
                                    style: const TextStyle(
                                        color: Colors.white70)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          FilledButton(
                            style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.primary),
                            onPressed: () => Navigator.pushNamed(
                                context, Routes.createRequest),
                            child: Text(context.tr('f2_t')),
                          ),
                        ]),
                      ),
                    ),
                    _title(context.tr('quick_t')),
                    StaggerIn(
                      index: 1,
                      child: Wrap(spacing: 10, runSpacing: 10, children: [
                        for (final g in bloodGroups) _groupTile(context, g)
                      ]),
                    ),
                    const SizedBox(height: 22),
                    const StaggerIn(index: 2, child: EligibilityCard()),
                    const SizedBox(height: 14),
                    StaggerIn(
                      index: 3,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: onProfile,
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(children: [
                            const CircleAvatar(
                              backgroundColor: AppColors.tint,
                              child: Icon(Icons.person_add_alt_1,
                                  color: AppColors.primary),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(context.tr('pcard_t'),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 2),
                                  Text(context.tr('pcard_d'),
                                      style: const TextStyle(
                                          color: AppColors.muted,
                                          fontSize: 13)),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right,
                                color: AppColors.muted),
                          ]),
                        ),
                      ),
                    ),
                    _title(context.tr('open_req'),
                        more: context.tr('see_all'),
                        onMore: () =>
                            Navigator.pushNamed(context, Routes.requests)),
                    for (var i = 0; i < open.length; i++)
                      StaggerIn(index: i + 3, child: RequestCard(open[i])),
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton.icon(
                        onPressed: () {
                          endSession(context);
                          Navigator.pushNamedAndRemoveUntil(
                              context, Routes.landing, (_) => false);
                        },
                        icon: const Icon(Icons.logout, size: 18),
                        label: Text(context.tr('logout')),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Avatar extends StatelessWidget {
  final VoidCallback onTap;
  const _Avatar({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProfileState>();
    final photo = p.photo;
    final name = p.name.trim();
    final initials = name.isEmpty
        ? null
        : name
            .split(RegExp(r'\s+'))
            .take(2)
            .map((w) => w[0].toUpperCase())
            .join();
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: CircleAvatar(
        radius: 24,
        backgroundColor: AppColors.tint,
        backgroundImage: photo == null ? null : MemoryImage(photo),
        child: photo != null
            ? null
            : initials == null
                ? const Icon(Icons.person, color: AppColors.primary)
                : Text(initials,
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800)),
      ),
    );
  }
}
