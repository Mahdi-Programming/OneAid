import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../widgets/common_widgets.dart';

class DonorProfileScreen extends StatefulWidget {
  const DonorProfileScreen({super.key});
  @override
  State<DonorProfileScreen> createState() => _DonorProfileScreenState();
}

class _DonorProfileScreenState extends State<DonorProfileScreen> {
  String? _group;
  DateTime? _lastDonation;
  bool _available = true;
  final _phone = TextEditingController();

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _lastDonation ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked != null) setState(() => _lastDonation = picked);
  }

  void _save() {
    final phoneError = validatePhone(_phone.text);
    if (phoneError != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(phoneError)));
      return;
    }
    if (_group == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Select your blood group first')));
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Donor profile saved')));
  }

  @override
  Widget build(BuildContext context) {
    final d = _lastDonation;
    return Scaffold(
      appBar: AppBar(title: const Text('Donor profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: const [
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.primary,
                child: Icon(Icons.person, color: Colors.white, size: 32),
              ),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Athar Mahdi',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700)),
                    Text('athar@example.com',
                        style: TextStyle(color: AppColors.muted)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          AppTextField(
              label: 'Phone number (required)',
              icon: Icons.phone_outlined,
              controller: _phone,
              keyboardType: TextInputType.phone),
          const SectionTitle('Blood group'),
          BloodGroupSelector(
              selected: _group, onChanged: (g) => setState(() => _group = g)),
          const SectionTitle('Last donation date'),
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_today),
            label: Text(d == null
                ? 'Choose a date'
                : '${d.day}/${d.month}/${d.year}'),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Available to donate'),
            subtitle: const Text('Seekers can see you in donor search'),
            value: _available,
            onChanged: (v) => setState(() => _available = v),
          ),
          const SizedBox(height: 16),
          AppButton(label: 'Save profile', onPressed: _save),
        ],
      ),
    );
  }
}
