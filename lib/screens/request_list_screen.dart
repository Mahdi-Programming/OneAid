import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../widgets/cards.dart';
import '../widgets/common_widgets.dart';

class RequestListScreen extends StatelessWidget {
  const RequestListScreen({super.key});

  Widget _list(bool mine) {
    final items = AppData.instance.requests.where((r) => r.mine == mine).toList();
    if (items.isEmpty) {
      return const EmptyState('No requests yet.');
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (_, i) => RequestCard(items[i]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Requests'),
          bottom: const TabBar(
            tabs: [Tab(text: 'My requests'), Tab(text: 'Open requests')],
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
