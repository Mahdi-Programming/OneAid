import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../data/app_data.dart';
import '../l10n/strings.dart';
import '../models/models.dart';
import '../widgets/common_widgets.dart';

class BloodRequestScreen extends StatefulWidget {
  const BloodRequestScreen({super.key});
  @override
  State<BloodRequestScreen> createState() => _BloodRequestScreenState();
}

class _BloodRequestScreenState extends State<BloodRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _patient = TextEditingController();
  final _hospital = TextEditingController();
  final _location = TextEditingController();
  String? _group;
  int _units = 1;
  String _urgency = 'Normal';

  @override
  void dispose() {
    _patient.dispose();
    _hospital.dispose();
    _location.dispose();
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? context.trr('v_required') : null;

  void _submit() {
    if (_group == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.trr('v_group'))));
      return;
    }
    if (_formKey.currentState!.validate()) {
      AppData.instance.addRequest(BloodRequest(
          _patient.text.trim(),
          _group!,
          _hospital.text.trim(),
          _location.text.trim(),
          _urgency,
          _units,
          'Pending',
          mine: true));
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.trr('req_sent'))));
      Navigator.pop(context);
    }
  }

  Widget _step(int n, String title) => Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 14),
        child: Row(children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: AppColors.primary,
            child: Text('$n',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 10),
          Text(title,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('f2_t'))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _step(1, context.tr('sec_patient')),
                  AppTextField(
                    label: context.tr('patient_name'),
                    icon: Icons.person_outline,
                    controller: _patient,
                    validator: _required,
                  ),
                  const SizedBox(height: 8),
                  _step(2, context.tr('sec_blood')),
                  BloodGroupSelector(
                      selected: _group,
                      onChanged: (g) => setState(() => _group = g)),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    value: _units,
                    decoration: InputDecoration(
                        labelText: context.tr('units'),
                        prefixIcon: const Icon(Icons.water_drop_outlined)),
                    items: [
                      for (var i = 1; i <= 6; i++)
                        DropdownMenuItem(value: i, child: Text('$i'))
                    ],
                    onChanged: (v) => setState(() => _units = v ?? 1),
                  ),
                  const SizedBox(height: 16),
                  Text(context.tr('urgency'),
                      style: const TextStyle(
                          color: AppColors.muted,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                          value: 'Normal', label: Text(context.tr('normal'))),
                      ButtonSegment(
                          value: 'Urgent', label: Text(context.tr('urgent'))),
                    ],
                    selected: {_urgency},
                    onSelectionChanged: (s) =>
                        setState(() => _urgency = s.first),
                  ),
                  const SizedBox(height: 24),
                  _step(3, context.tr('sec_hospital')),
                  AppTextField(
                    label: context.tr('hospital_name'),
                    icon: Icons.local_hospital_outlined,
                    controller: _hospital,
                    validator: _required,
                  ),
                  AppTextField(
                    label: context.tr('location'),
                    icon: Icons.place_outlined,
                    controller: _location,
                    validator: _required,
                  ),
                  const SizedBox(height: 8),
                  AppButton(
                      label: context.tr('submit_req'), onPressed: _submit),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
