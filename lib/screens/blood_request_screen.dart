import 'package:flutter/material.dart';
import '../data/app_data.dart';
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

  String? _required(String? v, String msg) =>
      (v == null || v.trim().isEmpty) ? msg : null;

  void _submit() {
    if (_group == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Select the required blood group')));
      return;
    }
    if (_formKey.currentState!.validate()) {
      AppData.instance.addRequest(BloodRequest(_patient.text.trim(), _group!,
          _hospital.text.trim(), _location.text.trim(), _urgency, _units,
          'Pending',
          mine: true));
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Blood request submitted')));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Request blood')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                label: 'Patient name',
                icon: Icons.person_outline,
                controller: _patient,
                validator: (v) => _required(v, 'Enter the patient name'),
              ),
              const SectionTitle('Required blood group'),
              BloodGroupSelector(
                  selected: _group,
                  onChanged: (g) => setState(() => _group = g)),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: _units,
                decoration: const InputDecoration(
                    labelText: 'Units needed',
                    prefixIcon: Icon(Icons.water_drop_outlined)),
                items: [
                  for (var i = 1; i <= 6; i++)
                    DropdownMenuItem(value: i, child: Text('$i'))
                ],
                onChanged: (v) => setState(() => _units = v ?? 1),
              ),
              const SectionTitle('Urgency'),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'Normal', label: Text('Normal')),
                  ButtonSegment(value: 'Urgent', label: Text('Urgent')),
                ],
                selected: {_urgency},
                onSelectionChanged: (s) =>
                    setState(() => _urgency = s.first),
              ),
              const SizedBox(height: 20),
              AppTextField(
                label: 'Hospital name',
                icon: Icons.local_hospital_outlined,
                controller: _hospital,
                validator: (v) => _required(v, 'Enter the hospital name'),
              ),
              AppTextField(
                label: 'Location',
                icon: Icons.place_outlined,
                controller: _location,
                validator: (v) => _required(v, 'Enter the location'),
              ),
              const SizedBox(height: 8),
              AppButton(label: 'Submit request', onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
