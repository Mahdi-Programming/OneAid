import 'package:flutter/material.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../state/session.dart';
import '../data/app_data.dart';
import '../models/models.dart';
import '../widgets/cards.dart';
import '../widgets/common_widgets.dart';

const _statuses = ['Pending', 'Accepted', 'Fulfilled', 'Rejected'];

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _data = AppData.instance;
  int _tab = 0;
  String _query = '';
  String _statusFilter = 'All';

  void _toast(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<bool> _confirm(String message) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Please confirm'),
        content: Text(message),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    return ok ?? false;
  }

  void _sheet(Widget form) => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => form,
      );

  // ---------- Dashboard ----------
  Widget _stat(String label, int value, IconData icon, Color color) =>
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(children: [
          CircleAvatar(
              backgroundColor: color.withAlpha(30),
              child: Icon(icon, color: color)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$value',
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.w800)),
                Text(label,
                    style: const TextStyle(
                        color: AppColors.muted, fontSize: 12)),
              ],
            ),
          ),
        ]),
      );

  Widget _dashboard() {
    final donors = _data.donors, reqs = _data.requests;
    final urgent = reqs
        .where((r) => r.urgency == 'Urgent' && r.status == 'Pending')
        .toList();
    final counts = {
      for (final g in bloodGroups)
        g: donors.where((d) => d.bloodGroup == g && d.available).length
    };
    final maxCount = counts.values.fold<int>(1, (a, b) => b > a ? b : a);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Admin control centre',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800)),
              SizedBox(height: 6),
              Text('Add, edit or remove donors and blood requests. '
                  'Changes appear across the whole app.',
                  style: TextStyle(color: Colors.white70)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              mainAxisExtent: 84),
          children: [
            _stat('Total donors', donors.length, Icons.groups, AppColors.primary),
            _stat('Available', donors.where((d) => d.available).length,
                Icons.check_circle, AppColors.success),
            _stat('Total requests', reqs.length, Icons.list_alt,
                const Color(0xFF1565C0)),
            _stat('Urgent pending', urgent.length, Icons.warning_amber,
                const Color(0xFFEF6C00)),
          ],
        ),
        const SectionTitle('Available donors by blood group'),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(children: [
            for (final g in bloodGroups)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  SizedBox(
                      width: 38,
                      child: Text(g,
                          style:
                              const TextStyle(fontWeight: FontWeight.w700))),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: counts[g]! / maxCount,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                      color: AppColors.primary,
                      backgroundColor: AppColors.border,
                    ),
                  ),
                  SizedBox(
                      width: 28,
                      child: Text('${counts[g]}',
                          textAlign: TextAlign.end)),
                ]),
              ),
          ]),
        ),
        const SectionTitle('Needs attention'),
        if (urgent.isEmpty)
          const Text('No urgent pending requests.',
              style: TextStyle(color: AppColors.muted)),
        for (final r in urgent) RequestCard(r, adminView: true),
      ],
    );
  }

  // ---------- Donors ----------
  Widget _donorsTab() {
    final q = _query.toLowerCase();
    final list = _data.donors
        .where((d) =>
            d.name.toLowerCase().contains(q) ||
            d.bloodGroup.toLowerCase() == q ||
            d.location.toLowerCase().contains(q))
        .toList();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: const InputDecoration(
              hintText: 'Search by name, group or location',
              prefixIcon: Icon(Icons.search)),
        ),
      ),
      Expanded(
        child: list.isEmpty
            ? const EmptyState('No donors found. Tap Add donor to create one.')
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                children: [
                  for (final d in list)
                    Row(children: [
                      Expanded(child: DonorCard(d, adminView: true)),
                      PopupMenuButton<String>(
                        onSelected: (v) async {
                          if (v == 'edit') {
                            _sheet(_DonorForm(d));
                          } else if (v == 'toggle') {
                            _data.updateDonor(
                                d,
                                Donor(d.name, d.bloodGroup, d.location,
                                    d.lastDonation, !d.available,
                                    phone: d.phone, verified: d.verified));
                          } else if (v == 'verify') {
                            _data.updateDonor(
                                d,
                                Donor(d.name, d.bloodGroup, d.location,
                                    d.lastDonation, d.available,
                                    phone: d.phone, verified: !d.verified));
                          } else if (await _confirm('Delete ${d.name}?')) {
                            _data.removeDonor(d);
                            _toast('Donor deleted');
                          }
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                              value: 'edit', child: Text('Edit')),
                          PopupMenuItem(
                              value: 'verify',
                              child: Text(d.verified
                                  ? 'Remove verified badge'
                                  : 'Mark as verified')),
                          PopupMenuItem(
                              value: 'toggle',
                              child: Text(d.available
                                  ? 'Mark unavailable'
                                  : 'Mark available')),
                          const PopupMenuItem(
                              value: 'delete', child: Text('Delete')),
                        ],
                      ),
                    ]),
                ],
              ),
      ),
    ]);
  }

  // ---------- Requests ----------
  Widget _requestsTab() {
    final list = _data.requests
        .where((r) => _statusFilter == 'All' || r.status == _statusFilter)
        .toList();
    return Column(children: [
      SizedBox(
        height: 48,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            for (final s in ['All', ..._statuses])
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(s),
                  selected: _statusFilter == s,
                  onSelected: (_) => setState(() => _statusFilter = s),
                ),
              ),
          ],
        ),
      ),
      Expanded(
        child: list.isEmpty
            ? const EmptyState('No requests here. Tap Add request to create one.')
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                children: [
                  for (final r in list)
                    Row(children: [
                      Expanded(child: RequestCard(r, adminView: true)),
                      PopupMenuButton<String>(
                        onSelected: (v) async {
                          if (v == 'edit') {
                            _sheet(_RequestForm(r));
                          } else if (v == 'delete') {
                            if (await _confirm(
                                'Delete request for ${r.patient}?')) {
                              _data.removeRequest(r);
                              _toast('Request deleted');
                            }
                          } else {
                            _data.updateRequest(
                                r,
                                BloodRequest(r.patient, r.bloodGroup,
                                    r.hospital, r.location, r.urgency,
                                    r.units, v,
                                    mine: r.mine));
                          }
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                              value: 'edit', child: Text('Edit')),
                          for (final s in _statuses)
                            PopupMenuItem(
                                value: s, child: Text('Mark $s')),
                          const PopupMenuItem(
                              value: 'delete', child: Text('Delete')),
                        ],
                      ),
                    ]),
                ],
              ),
      ),
    ]);
  }

  // ---------- Reports ----------
  void _removeTarget(Report r) {
    if (r.targetType == 'donor') {
      for (final d in _data.donors.where((d) => d.name == r.targetName).toList()) {
        _data.removeDonor(d);
      }
    } else {
      for (final q in _data.requests.where((q) => q.patient == r.targetName).toList()) {
        _data.removeRequest(q);
      }
    }
    _data.resolveReport(r);
    _toast('Listing removed');
  }

  Widget _reportsTab() {
    final list = _data.reports;
    if (list.isEmpty) return const EmptyState('No reports. All clear.');
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        for (final r in list)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(r.targetType == 'donor' ? Icons.person : Icons.bloodtype,
                    color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('${r.targetType}: ${r.targetName}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
                Text(r.resolved ? 'Resolved' : 'Open',
                    style: TextStyle(
                        color: r.resolved ? AppColors.success : AppColors.warning,
                        fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 6),
              Text('Reason: ${r.reason}'),
              Text('${r.at.day}/${r.at.month}/${r.at.year}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 12)),
              if (!r.resolved)
                Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                  TextButton(
                      onPressed: () => _data.resolveReport(r),
                      child: const Text('Dismiss')),
                  TextButton(
                      onPressed: () => _removeTarget(r),
                      child: const Text('Remove listing')),
                ]),
            ]),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _data,
      builder: (context, _) {
        const titles = ['Dashboard', 'Donors', 'Requests', 'Reports'];
        return Scaffold(
          appBar: AppBar(
            title: Text(titles[_tab],
                style: const TextStyle(fontWeight: FontWeight.w800)),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout),
                tooltip: 'Log out',
                onPressed: () {
                  endSession(context);
                  Navigator.pushNamedAndRemoveUntil(
                      context, Routes.landing, (_) => false);
                },
              ),
            ],
          ),
          body: [_dashboard(), _donorsTab(), _requestsTab(), _reportsTab()][_tab],
          floatingActionButton: _tab == 0 || _tab == 3
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => _sheet(
                      _tab == 1 ? const _DonorForm(null) : const _RequestForm(null)),
                  icon: const Icon(Icons.add),
                  label: Text(_tab == 1 ? 'Add donor' : 'Add request'),
                ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: [
              NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
              NavigationDestination(
                  icon: Icon(Icons.groups_outlined), label: 'Donors'),
              NavigationDestination(
                  icon: Icon(Icons.list_alt), label: 'Requests'),
              NavigationDestination(
                  icon: Badge(
                    isLabelVisible:
                        _data.reports.any((r) => !r.resolved),
                    label: Text(
                        '${_data.reports.where((r) => !r.resolved).length}'),
                    child: const Icon(Icons.flag_outlined),
                  ),
                  label: 'Reports'),
            ],
          ),
        );
      },
    );
  }
}

// ---------- Forms ----------
String? _req(String? v) =>
    (v == null || v.trim().isEmpty) ? 'This field is required' : null;

Widget _group(String value, ValueChanged<String> onChanged) =>
    DropdownButtonFormField<String>(
      value: value,
      decoration: const InputDecoration(
          labelText: 'Blood group', prefixIcon: Icon(Icons.bloodtype_outlined)),
      items: [
        for (final g in bloodGroups) DropdownMenuItem(value: g, child: Text(g))
      ],
      onChanged: (v) => onChanged(v!),
    );

class _DonorForm extends StatefulWidget {
  final Donor? donor;
  const _DonorForm(this.donor);
  @override
  State<_DonorForm> createState() => _DonorFormState();
}

class _DonorFormState extends State<_DonorForm> {
  final _key = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.donor?.name);
  late final _loc = TextEditingController(text: widget.donor?.location);
  late final _last = TextEditingController(text: widget.donor?.lastDonation);
  late final _phone = TextEditingController(text: widget.donor?.phone);
  late String _g = widget.donor?.bloodGroup ?? 'O+';
  late bool _avail = widget.donor?.available ?? true;

  void _save() {
    if (!_key.currentState!.validate()) return;
    final n = Donor(_name.text.trim(), _g, _loc.text.trim(),
        _last.text.trim().isEmpty ? 'Never' : _last.text.trim(), _avail,
        phone: _phone.text.trim(),
        verified: widget.donor?.verified ?? false);
    final data = AppData.instance;
    widget.donor == null ? data.addDonor(n) : data.updateDonor(widget.donor!, n);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Form(
          key: _key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.donor == null ? 'Add donor' : 'Edit donor',
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              AppTextField(
                  label: 'Full name',
                  icon: Icons.person_outline,
                  controller: _name,
                  validator: _req),
              AppTextField(
                  label: 'Location',
                  icon: Icons.place_outlined,
                  controller: _loc,
                  validator: _req),
              AppTextField(
                  label: 'Phone number',
                  icon: Icons.phone_outlined,
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  validator: validatePhone),
              AppTextField(
                  label: 'Last donation (e.g. 12 Jun 2026)',
                  icon: Icons.calendar_today,
                  controller: _last),
              _group(_g, (v) => setState(() => _g = v)),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Available to donate'),
                value: _avail,
                onChanged: (v) => setState(() => _avail = v),
              ),
              AppButton(label: 'Save donor', onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}

class _RequestForm extends StatefulWidget {
  final BloodRequest? request;
  const _RequestForm(this.request);
  @override
  State<_RequestForm> createState() => _RequestFormState();
}

class _RequestFormState extends State<_RequestForm> {
  final _key = GlobalKey<FormState>();
  late final _patient = TextEditingController(text: widget.request?.patient);
  late final _hospital = TextEditingController(text: widget.request?.hospital);
  late final _loc = TextEditingController(text: widget.request?.location);
  late String _g = widget.request?.bloodGroup ?? 'O+';
  late String _urgency = widget.request?.urgency ?? 'Normal';
  late String _status = widget.request?.status ?? 'Pending';
  late int _units = widget.request?.units ?? 1;

  void _save() {
    if (!_key.currentState!.validate()) return;
    final n = BloodRequest(_patient.text.trim(), _g, _hospital.text.trim(),
        _loc.text.trim(), _urgency, _units, _status,
        mine: widget.request?.mine ?? false);
    final data = AppData.instance;
    widget.request == null
        ? data.addRequest(n)
        : data.updateRequest(widget.request!, n);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Form(
          key: _key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.request == null ? 'Add request' : 'Edit request',
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              AppTextField(
                  label: 'Patient name',
                  icon: Icons.person_outline,
                  controller: _patient,
                  validator: _req),
              AppTextField(
                  label: 'Hospital',
                  icon: Icons.local_hospital_outlined,
                  controller: _hospital,
                  validator: _req),
              AppTextField(
                  label: 'Location',
                  icon: Icons.place_outlined,
                  controller: _loc,
                  validator: _req),
              _group(_g, (v) => setState(() => _g = v)),
              const SizedBox(height: 14),
              DropdownButtonFormField<int>(
                value: _units,
                decoration: const InputDecoration(
                    labelText: 'Units needed',
                    prefixIcon: Icon(Icons.water_drop_outlined)),
                items: [
                  for (var i = 1; i <= 10; i++)
                    DropdownMenuItem(value: i, child: Text('$i'))
                ],
                onChanged: (v) => setState(() => _units = v!),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _urgency,
                decoration: const InputDecoration(
                    labelText: 'Urgency',
                    prefixIcon: Icon(Icons.priority_high)),
                items: const [
                  DropdownMenuItem(value: 'Normal', child: Text('Normal')),
                  DropdownMenuItem(value: 'Urgent', child: Text('Urgent')),
                ],
                onChanged: (v) => setState(() => _urgency = v!),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(
                    labelText: 'Status', prefixIcon: Icon(Icons.flag_outlined)),
                items: [
                  for (final s in _statuses)
                    DropdownMenuItem(value: s, child: Text(s))
                ],
                onChanged: (v) => setState(() => _status = v!),
              ),
              const SizedBox(height: 16),
              AppButton(label: 'Save request', onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
