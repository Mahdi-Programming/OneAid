import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../l10n/strings.dart';
import '../state/app_settings.dart';
import '../state/profile_state.dart';
import '../widgets/common_widgets.dart';
import '../widgets/language_toggle.dart';
import '../widgets/nav_utils.dart';
import '../state/auth_state.dart';
import '../state/session.dart';

const _divisions = [
  'Dhaka', 'Chattogram', 'Rajshahi', 'Khulna',
  'Barishal', 'Sylhet', 'Rangpur', 'Mymensingh',
];

class DonorProfileScreen extends StatefulWidget {
  const DonorProfileScreen({super.key});
  @override
  State<DonorProfileScreen> createState() => _DonorProfileScreenState();
}

class _DonorProfileScreenState extends State<DonorProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _picker = ImagePicker();
  late final TextEditingController _name, _phone, _email, _area, _weight;
  late final TextEditingController _eName, _ePhone;
  String _group = '', _gender = '', _division = '';
  DateTime? _dob;
  bool _available = true, _hide = false, _phoneAfter = true;

  @override
  void initState() {
    super.initState();
    final p = context.read<ProfileState>();
    _name = TextEditingController(text: p.name);
    _phone = TextEditingController(text: p.phone);
    _email = TextEditingController(text: p.email);
    _area = TextEditingController(text: p.area);
    _weight =
        TextEditingController(text: p.weight == null ? '' : '${p.weight}');
    _eName = TextEditingController(text: p.emergencyName);
    _ePhone = TextEditingController(text: p.emergencyPhone);
    _group = p.bloodGroup;
    _gender = p.gender;
    _division = p.division;
    _dob = p.dob;
    _available = p.available;
    _hide = p.hideFromSearch;
    _phoneAfter = p.phoneAfterAccept;
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _area, _weight, _eName, _ePhone]) {
      c.dispose();
    }
    super.dispose();
  }

  void _toast(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  String _fmt(DateTime? d, String empty) =>
      d == null ? empty : '${d.day}/${d.month}/${d.year}';

  Future<void> _pickPhoto(ImageSource src) async {
    final profile = context.read<ProfileState>();
    final err = context.trr('photo_err');
    try {
      final x = await _picker.pickImage(
          source: src, maxWidth: 512, maxHeight: 512, imageQuality: 75);
      if (x == null) return;
      final bytes = await x.readAsBytes();
      await profile.update((p) => p.photoB64 = base64Encode(bytes));
    } catch (_) {
      if (mounted) _toast(err);
    }
  }

  void _photoSheet(bool hasPhoto) => showModalBottomSheet(
        context: context,
        showDragHandle: true,
        builder: (c) => SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(c.tr('photo_gallery')),
              onTap: () {
                Navigator.pop(c);
                _pickPhoto(ImageSource.gallery);
              },
            ),
            if (!kIsWeb)
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: Text(c.tr('photo_camera')),
                onTap: () {
                  Navigator.pop(c);
                  _pickPhoto(ImageSource.camera);
                },
              ),
            if (hasPhoto)
              ListTile(
                leading: const Icon(Icons.delete_outline,
                    color: AppColors.primary),
                title: Text(c.tr('photo_remove')),
                onTap: () {
                  Navigator.pop(c);
                  context.read<ProfileState>().update((p) => p.photoB64 = null);
                },
              ),
          ]),
        ),
      );

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 25),
      firstDate: DateTime(now.year - 70),
      lastDate: DateTime(now.year - 18, now.month, now.day),
    );
    if (d != null) setState(() => _dob = d);
  }

  Future<void> _pickLast() async {
    final s = context.read<AppSettings>();
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: s.lastDonation ?? now,
      firstDate: DateTime(now.year - 3),
      lastDate: now,
    );
    if (d != null) await s.setLastDonation(d);
  }

  void _save() {
    if (_group.isEmpty) {
      _toast(context.trr('v_mygroup'));
      return;
    }
    if (!_form.currentState!.validate()) return;
    context.read<ProfileState>().update((p) {
      p.name = _name.text.trim();
      p.phone = _phone.text.trim();
      p.email = _email.text.trim();
      p.area = _area.text.trim();
      p.weight = double.tryParse(_weight.text.trim());
      p.emergencyName = _eName.text.trim();
      p.emergencyPhone = _ePhone.text.trim();
      p.bloodGroup = _group;
      p.gender = _gender;
      p.division = _division;
      p.dob = _dob;
      p.available = _available;
      p.hideFromSearch = _hide;
      p.phoneAfterAccept = _phoneAfter;
    });
    _toast(context.trr('saved'));
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(c.tr('delete_acc')),
        content: Text(c.tr('delete_q')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(c.tr('cancel'))),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(c.tr('delete'))),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final profile = context.read<ProfileState>();
    final settings = context.read<AppSettings>();
    final auth = context.read<AuthState>();
    await profile.clear();
    await settings.resetUserData();
    await auth.deleteCurrent();
    profile.unload();
    settings.unloadUser();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, Routes.landing, (_) => false);
  }

  String? _phoneCheck(String? v) =>
      validatePhone(v) == null ? null : context.trr('v_phone');

  Widget _card(String title, List<Widget> children) => Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Text(title,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w800)),
          ),
          ...children,
        ]),
      );

  Widget _dateField(String label, IconData icon, String value, VoidCallback onTap) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: InputDecorator(
            decoration:
                InputDecoration(labelText: label, prefixIcon: Icon(icon)),
            child: Text(value),
          ),
        ),
      );

  Widget _verifyRow(String label) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(children: [
          Expanded(
              child: Text(label,
                  style: const TextStyle(fontWeight: FontWeight.w600))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
                color: AppColors.warning.withAlpha(28),
                borderRadius: BorderRadius.circular(20)),
            child: Text(context.tr('ver_no'),
                style: const TextStyle(
                    color: AppColors.warning,
                    fontSize: 12,
                    fontWeight: FontWeight.w700)),
          ),
          TextButton(
              onPressed: () => _toast(context.trr('ver_soon')),
              child: Text(context.tr('ver_btn'))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileState>();
    final last = context.watch<AppSettings>().lastDonation;
    final photo = profile.photo;
    final initials = profile.name.trim().isEmpty
        ? null
        : profile.name
            .trim()
            .split(RegExp(r'\s+'))
            .take(2)
            .map((w) => w[0].toUpperCase())
            .join();

    return Scaffold(
      appBar: AppBar(
          automaticallyImplyLeading: !isHomeTab(context),
          title: Text(context.tr('nav_profile'))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(children: [
                    GestureDetector(
                      onTap: () => _photoSheet(photo != null),
                      child: Stack(children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: AppColors.tint,
                          backgroundImage:
                              photo == null ? null : MemoryImage(photo),
                          child: photo != null
                              ? null
                              : initials == null
                                  ? const Icon(Icons.person,
                                      size: 48, color: AppColors.primary)
                                  : Text(initials,
                                      style: const TextStyle(
                                          fontSize: 32,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.primary)),
                        ),
                        const Positioned(
                          right: 0,
                          bottom: 0,
                          child: CircleAvatar(
                            radius: 16,
                            backgroundColor: AppColors.primary,
                            child: Icon(Icons.photo_camera,
                                size: 16, color: Colors.white),
                          ),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 14),
                    Text(profile.name.isEmpty ? context.tr('nav_profile') : profile.name,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    TweenAnimationBuilder<double>(
                      key: ValueKey(profile.percent),
                      tween: Tween(begin: 0, end: profile.percent / 100),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.easeOut,
                      builder: (_, v, __) => LinearProgressIndicator(
                        value: v,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(8),
                        backgroundColor: AppColors.border,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                        context
                            .tr('pct_done')
                            .replaceAll('{n}', '${profile.percent}'),
                        style: const TextStyle(color: AppColors.muted)),
                  ]),
                ),
                _card(context.tr('sec_personal'), [
                  AppTextField(
                    label: context.tr('full_name'),
                    icon: Icons.person_outline,
                    controller: _name,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? context.trr('v_required')
                        : null,
                  ),
                  AppTextField(
                    label: context.tr('phone'),
                    icon: Icons.phone_outlined,
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    validator: _phoneCheck,
                  ),
                  AppTextField(
                    label: context.tr('email_opt'),
                    icon: Icons.email_outlined,
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  _dateField(context.tr('dob'), Icons.cake_outlined,
                      _fmt(_dob, context.tr('dob_pick')), _pickDob),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Text(context.tr('age_note'),
                        style: const TextStyle(
                            color: AppColors.muted, fontSize: 12)),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: DropdownButtonFormField<String>(
                      value: _gender.isEmpty ? null : _gender,
                      decoration: InputDecoration(
                          labelText: context.tr('gender'),
                          prefixIcon: const Icon(Icons.wc_outlined)),
                      items: [
                        for (final g in ['male', 'female', 'other', 'na'])
                          DropdownMenuItem(
                              value: g, child: Text(context.tr('g_$g')))
                      ],
                      onChanged: (v) => setState(() => _gender = v ?? ''),
                    ),
                  ),
                  AppTextField(
                    label: context.tr('weight'),
                    icon: Icons.monitor_weight_outlined,
                    controller: _weight,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final t = (v ?? '').trim();
                      if (t.isEmpty) return null;
                      final w = double.tryParse(t);
                      return (w == null || w < 30 || w > 250)
                          ? context.trr('v_weight')
                          : null;
                    },
                  ),
                ]),
                _card(context.tr('sec_donation'), [
                  BloodGroupSelector(
                      selected: _group.isEmpty ? null : _group,
                      onChanged: (g) => setState(() => _group = g ?? '')),
                  const SizedBox(height: 16),
                  _dateField(context.tr('last_don'), Icons.water_drop_outlined,
                      _fmt(last, context.tr('dob_pick')), _pickLast),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.tr('avail_sw')),
                    value: _available,
                    onChanged: (v) => setState(() => _available = v),
                  ),
                ]),
                _card(context.tr('sec_loc'), [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: DropdownButtonFormField<String>(
                      value: _division.isEmpty ? null : _division,
                      decoration: InputDecoration(
                          labelText: context.tr('division'),
                          prefixIcon: const Icon(Icons.map_outlined)),
                      items: [
                        for (final d in _divisions)
                          DropdownMenuItem(
                              value: d,
                              child: Text(context.tr('div_${d.toLowerCase()}')))
                      ],
                      onChanged: (v) => setState(() => _division = v ?? ''),
                    ),
                  ),
                  AppTextField(
                    label: context.tr('area'),
                    icon: Icons.place_outlined,
                    controller: _area,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? context.trr('v_required')
                        : null,
                  ),
                ]),
                _card(context.tr('sec_emerg'), [
                  AppTextField(
                    label: context.tr('emerg_name'),
                    icon: Icons.contact_emergency_outlined,
                    controller: _eName,
                  ),
                  AppTextField(
                    label: context.tr('emerg_phone'),
                    icon: Icons.phone_outlined,
                    controller: _ePhone,
                    keyboardType: TextInputType.phone,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? null
                        : _phoneCheck(v),
                  ),
                ]),
                _card(context.tr('sec_privacy'), [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.tr('hide_me')),
                    subtitle: Text(context.tr('hide_me_d')),
                    value: _hide,
                    onChanged: (v) => setState(() => _hide = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.tr('phone_after')),
                    subtitle: Text(context.tr('phone_after_d')),
                    value: _phoneAfter,
                    onChanged: (v) => setState(() => _phoneAfter = v),
                  ),
                ]),
                _card(context.tr('ver_t'), [
                  Text(context.tr('ver_d'),
                      style: const TextStyle(
                          color: AppColors.muted, height: 1.4)),
                  const SizedBox(height: 10),
                  _verifyRow(context.tr('ver_phone')),
                  _verifyRow(context.tr('ver_email')),
                ]),
                AppButton(label: context.tr('save_profile'), onPressed: _save),
                const SizedBox(height: 16),
                _card(context.tr('settings_t'), [
                  Row(children: [
                    Expanded(
                        child: Text(context.tr('language'),
                            style: const TextStyle(
                                fontWeight: FontWeight.w600))),
                    const LanguageToggle(),
                  ]),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () {
                      endSession(context);
                      Navigator.pushNamedAndRemoveUntil(
                          context, Routes.landing, (_) => false);
                    },
                    icon: const Icon(Icons.logout, size: 18),
                    label: Text(context.tr('logout')),
                  ),
                  TextButton.icon(
                    onPressed: _delete,
                    style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: Text(context.tr('delete_acc')),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
