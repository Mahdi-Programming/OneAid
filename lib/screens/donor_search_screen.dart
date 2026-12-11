import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../data/app_data.dart';
import '../l10n/strings.dart';
import '../widgets/cards.dart';
import '../widgets/common_widgets.dart';
import '../widgets/empty_state.dart';
import '../widgets/motion.dart';
import '../widgets/nav_utils.dart';
import '../widgets/skeleton.dart';

class DonorSearchScreen extends StatefulWidget {
  const DonorSearchScreen({super.key});
  @override
  State<DonorSearchScreen> createState() => _DonorSearchScreenState();
}

class _DonorSearchScreenState extends State<DonorSearchScreen> {
  final _search = TextEditingController();
  String? _group;
  bool _onlyAvailable = false;
  bool _argsRead = false;
  // Short placeholder phase. Stage 6 replaces it with real loading.
  bool _loading = true;

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    AppData.instance.addListener(_refresh);
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_argsRead) {
      _argsRead = true;
      final a = ModalRoute.of(context)?.settings.arguments;
      if (a is String) _group = a; // opened from the home quick search
    }
  }

  @override
  void dispose() {
    AppData.instance.removeListener(_refresh);
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
        _search.clear();
        _group = null;
        _onlyAvailable = false;
      });

  @override
  Widget build(BuildContext context) {
    final q = _search.text.trim().toLowerCase();
    final results = AppData.instance.donors.where((d) {
      final groupOk = _group == null || d.bloodGroup == _group;
      final availOk = !_onlyAvailable || d.available;
      final textOk = q.isEmpty ||
          d.name.toLowerCase().contains(q) ||
          d.location.toLowerCase().contains(q);
      return groupOk && availOk && textOk;
    }).toList();

    Widget body;
    if (_loading) {
      body = const SkeletonList();
    } else if (results.isEmpty) {
      body = FriendlyEmpty(
        icon: Icons.search_off,
        title: context.tr('empty_donors_t'),
        text: context.tr('empty_donors_d'),
        actionLabel: context.tr('clear_filters'),
        onAction: _clear,
      );
    } else {
      body = ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: results.length,
        itemBuilder: (_, i) => StaggerIn(
            index: i > 5 ? 5 : i, child: DonorCard(results[i])),
      );
    }

    return Scaffold(
      appBar: AppBar(
          automaticallyImplyLeading: !isHomeTab(context),
          title: Text(context.tr('nav_donors'))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: context.tr('search_ph'),
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: q.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(_search.clear)),
                ),
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(context.tr('avail_only')),
                      selected: _onlyAvailable,
                      onSelected: (v) => setState(() => _onlyAvailable = v),
                    ),
                  ),
                  for (final g in [null, ...bloodGroups])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(g ?? context.tr('chip_all')),
                        selected: _group == g,
                        onSelected: (_) => setState(() => _group = g),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                    context
                        .tr('n_donors')
                        .replaceAll('{n}', '${_loading ? 0 : results.length}'),
                    style: const TextStyle(color: AppColors.muted)),
              ),
            ),
            Expanded(child: body),
          ]),
        ),
      ),
    );
  }
}
