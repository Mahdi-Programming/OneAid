import 'package:flutter/material.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../data/app_data.dart';
import '../l10n/strings.dart';
import '../widgets/cards.dart';
import '../widgets/empty_state.dart';
import '../widgets/motion.dart';
import '../widgets/nav_utils.dart';

class RequestListScreen extends StatefulWidget {
  const RequestListScreen({super.key});
  @override
  State<RequestListScreen> createState() => _RequestListScreenState();
}

class _RequestListScreenState extends State<RequestListScreen> {
  static const _statuses = ['All', 'Pending', 'Accepted', 'Fulfilled', 'Rejected'];
  String _status = 'All';

  Widget _chips() => SizedBox(
        height: 44,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            for (final s in _statuses)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(s == 'All'
                      ? context.tr('chip_all')
                      : context.tr('st_${s.toLowerCase()}')),
                  selected: _status == s,
                  onSelected: (_) => setState(() => _status = s),
                ),
              ),
          ],
        ),
      );

  Widget _list(bool mine) {
    final items = AppData.instance.requests
        .where((r) => r.mine == mine)
        .where((r) => _status == 'All' || r.status == _status)
        .toList();
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(children: [
          const SizedBox(height: 8),
          _chips(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                  context
                      .tr('n_requests')
                      .replaceAll('{n}', '${items.length}'),
                  style: const TextStyle(color: AppColors.muted)),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? FriendlyEmpty(
                    icon: Icons.list_alt,
                    title: context.tr('empty_req_t'),
                    text: context
                        .tr(mine ? 'empty_req_d' : 'empty_open_d'),
                    actionLabel: mine ? context.tr('create_req') : null,
                    onAction: mine
                        ? () => Navigator.pushNamed(
                            context, Routes.createRequest)
                        : null,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: items.length,
                    itemBuilder: (_, i) => StaggerIn(
                        index: i > 5 ? 5 : i, child: RequestCard(items[i])),
                  ),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: !isHomeTab(context),
          title: Text(context.tr('nav_requests')),
          bottom: TabBar(
            labelColor: AppColors.primary,
            indicatorColor: AppColors.primary,
            tabs: [
              Tab(text: context.tr('tab_mine')),
              Tab(text: context.tr('open_req')),
            ],
          ),
        ),
        body: ListenableBuilder(
          listenable: AppData.instance,
          builder: (context, _) =>
              TabBarView(children: [_list(true), _list(false)]),
        ),
      ),
    );
  }
}
