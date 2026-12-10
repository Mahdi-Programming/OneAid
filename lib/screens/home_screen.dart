import 'package:flutter/material.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../data/app_data.dart';
import '../l10n/strings.dart';
import '../widgets/cards.dart';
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
      const _DashboardTab(),
      const DonorSearchScreen(),
      const RequestListScreen(),
      const DonorProfileScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: AppColors.primary),
              label: context.tr('nav_home')),
          NavigationDestination(icon: Icon(Icons.search), label: context.tr('nav_donors')),
          NavigationDestination(
              icon: Icon(Icons.list_alt), label: context.tr('nav_requests')),
          NavigationDestination(
              icon: Icon(Icons.person_outline), label: context.tr('nav_profile')),
        ],
      ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  const _DashboardTab();

  Widget _action(
          BuildContext c, IconData icon, String label, String route) =>
      Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.pushNamed(c, route),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(children: [
              CircleAvatar(
                  backgroundColor: AppColors.tint,
                  child: Icon(icon, color: AppColors.primary)),
              const SizedBox(height: 8),
              Text(label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600)),
            ]),
          ),
        ),
      );

  Widget _sectionRow(BuildContext c, String title, String route) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Row(children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const Spacer(),
          TextButton(
              onPressed: () => Navigator.pushNamed(c, route),
              child: const Text('See all')),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppData.instance,
      builder: (context, _) {
        final data = AppData.instance;
        final open = data.requests.where((r) => !r.mine).take(3).toList();
        final donors = data.donors.where((d) => d.available).take(3).toList();
        return Scaffold(
          body: ListView(
            padding: EdgeInsets.zero,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 56, 8, 8),
                child: Row(children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Welcome back',
                            style: TextStyle(
                                color: AppColors.ink,
                                fontSize: 26,
                                fontWeight: FontWeight.w800)),
                        SizedBox(height: 4),
                        Text('Save a life today.',
                            style: TextStyle(color: AppColors.muted)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout, color: AppColors.ink),
                    tooltip: 'Log out',
                    onPressed: () => Navigator.pushNamedAndRemoveUntil(
                        context, Routes.landing, (_) => false),
                  ),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: appGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Need blood urgently?',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800)),
                          SizedBox(height: 4),
                          Text('Post a request in under a minute.',
                              style: TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                      ),
                      onPressed: () =>
                          Navigator.pushNamed(context, Routes.createRequest),
                      child: const Text('Request'),
                    ),
                  ]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      _action(context, Icons.search, 'Find donors',
                          Routes.donorSearch),
                      const SizedBox(width: 10),
                      _action(context, Icons.list_alt, 'My requests',
                          Routes.requests),
                      const SizedBox(width: 10),
                      _action(context, Icons.volunteer_activism,
                          'Donor profile', Routes.donorProfile),
                    ]),
                    _sectionRow(context, 'Open requests', Routes.requests),
                    for (final r in open) RequestCard(r),
                    _sectionRow(
                        context, 'Donors available now', Routes.donorSearch),
                    for (final d in donors) DonorCard(d),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
