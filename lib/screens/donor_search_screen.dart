import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../widgets/cards.dart';
import '../widgets/common_widgets.dart';

class DonorSearchScreen extends StatefulWidget {
  const DonorSearchScreen({super.key});
  @override
  State<DonorSearchScreen> createState() => _DonorSearchScreenState();
}

class _DonorSearchScreenState extends State<DonorSearchScreen> {
  String? _group;
  bool _onlyAvailable = false;
  bool _argsRead = false;

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    AppData.instance.addListener(_refresh);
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = AppData.instance.donors.where((d) {
      final groupOk = _group == null || d.bloodGroup == _group;
      final availOk = !_onlyAvailable || d.available;
      return groupOk && availOk;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Find donors')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BloodGroupSelector(
                  selected: _group,
                  allowAll: true,
                  onChanged: (g) => setState(() => _group = g),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show available donors only'),
                  value: _onlyAvailable,
                  onChanged: (v) => setState(() => _onlyAvailable = v),
                ),
              ],
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? const EmptyState(
                    'No donors match these filters. Try another blood group.')
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: results.length,
                    itemBuilder: (_, i) => DonorCard(results[i]),
                  ),
          ),
        ],
      ),
    );
  }
}
