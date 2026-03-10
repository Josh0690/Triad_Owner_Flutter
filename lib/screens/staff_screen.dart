import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';

class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key});
  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen> {
  final _search = TextEditingController();
  String _roleFilter = 'all';

  static const _roleColors = {
    'Barista':    Color(0xFF2563EB),
    'Cashier':    Color(0xFF1A9E5C),
    'Manager':    Color(0xFFC8501A),
  };

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;
    final q = _search.text.toLowerCase();

    final filtered = state.activeStaff.where((s) {
      if (q.isNotEmpty && !s.fullName.toLowerCase().contains(q) && !s.email.toLowerCase().contains(q)) return false;
      if (_roleFilter != 'all' && s.role != _roleFilter) return false;
      return true;
    }).toList();

    final active = state.activeStaff.where((s) => s.status == 'active').length;
    final inactive = state.activeStaff.where((s) => s.status == 'inactive').length;
    final roles = state.activeStaff.map((s) => s.role).toSet().length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      child: Column(children: [
        // KPI strip
        GridView.count(
          crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 2.4,
          children: [
            KpiCard(emoji: '👥', value: '${state.activeStaff.length}', label: 'Total Staff', bgColor: c.primaryLight),
            KpiCard(emoji: '✅', value: '$active', label: 'Active', bgColor: c.greenLight),
            KpiCard(emoji: '⏸', value: '$inactive', label: 'Inactive', bgColor: c.amberLight),
            KpiCard(emoji: '🔑', value: '$roles', label: 'Roles', bgColor: c.blueLight),
          ],
        ),
        const SizedBox(height: 12),
        // Search + filters
        AppCard(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(children: [
            Expanded(child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              style: dmSans(size: 13, color: c.text),
              decoration: InputDecoration(
                hintText: 'Search by name…',
                hintStyle: dmSans(size: 13, color: c.muted),
                prefixIcon: Icon(Icons.search, size: 16, color: c.muted),
                filled: true, fillColor: c.bg,
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: c.line)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: c.line)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: c.primary, width: 1.5)),
              ),
            )),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _showAddStaff,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(color: c.primary, borderRadius: BorderRadius.circular(9)),
                child: Text('＋ Add', style: dmSans(size: 13, weight: FontWeight.w700, color: Colors.white)),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 8),
        // Role filter chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            _RoleChip(label: 'All', active: _roleFilter == 'all', onTap: () => setState(() => _roleFilter = 'all')),
            for (final r in ['Barista','Cashier','Manager']) ...[
              const SizedBox(width: 6),
              _RoleChip(label: r, active: _roleFilter == r, onTap: () => setState(() => _roleFilter = r)),
            ],
          ]),
        ),
        const SizedBox(height: 12),
        // Staff cards
        if (filtered.isEmpty)
          AppCard(child: Padding(padding: const EdgeInsets.all(24), child: Center(child: Text('No staff members found.', style: dmSans(color: c.muted)))))
        else
          ...filtered.map((s) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _StaffCard(staff: s,
              roleColor: _roleColors[s.role] ?? c.primary,
              onEdit: () => _showEditStaff(s),
              onToggle: () => state.toggleStaffStatus(s.id),
              onRemove: () => _confirmRemove(s)),
          )),
      ]),
    );
  }

  void _showAddStaff() {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => _StaffModal(staff: null));
  }

  void _showEditStaff(StaffMember s) {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => _StaffModal(staff: s));
  }

  void _confirmRemove(StaffMember s) {
    final c = context.read<AppState>().colors;
    showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: c.card,
      title: Text('Archive Staff', style: dmSans(size: 16, weight: FontWeight.w800, color: c.text)),
      content: Text('Archive "${s.fullName}"? They will be moved to the Staff Archive and permanently deleted after 30 days.', style: dmSans(color: c.text2)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: dmSans(color: c.muted))),
        TextButton(onPressed: () { Navigator.pop(context); context.read<AppState>().archiveStaff(s.id); },
          child: Text('Archive', style: dmSans(color: c.red, weight: FontWeight.w700))),
      ],
    ));
  }
}

class _StaffCard extends StatelessWidget {
  final StaffMember staff;
  final Color roleColor;
  final VoidCallback onEdit;
  final VoidCallback onToggle;
  final VoidCallback onRemove;
  const _StaffCard({required this.staff, required this.roleColor, required this.onEdit, required this.onToggle, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().colors;
    final isActive = staff.status == 'active';

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          // Avatar
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(color: roleColor, borderRadius: BorderRadius.circular(11)),
            child: Center(child: Text(staff.initials, style: dmSans(size: 15, weight: FontWeight.w800, color: Colors.white))),
          ),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(staff.fullName, style: dmSans(size: 14, weight: FontWeight.w700, color: c.text)),
            Text(staff.email, style: dmSans(size: 11, color: c.muted)),
          ])),
          // Status badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isActive ? c.greenLight : c.amberLight,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 6, height: 6, decoration: BoxDecoration(color: isActive ? c.green : c.amber, shape: BoxShape.circle)),
              const SizedBox(width: 4),
              Text(isActive ? 'Active' : 'Inactive', style: dmSans(size: 11, weight: FontWeight.w700, color: isActive ? c.green : c.amber)),
            ]),
          ),
        ]),
        const SizedBox(height: 10),
        Wrap(spacing: 6, runSpacing: 4, children: [
          StatusBadge(label: staff.role, bg: roleColor.withOpacity(0.12), fg: roleColor),
          StatusBadge(label: staff.schedule, bg: c.bg, fg: c.text2),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: GestureDetector(onTap: onEdit,
            child: Container(padding: const EdgeInsets.symmetric(vertical: 7),
              decoration: BoxDecoration(color: c.bg, border: Border.all(color: c.line), borderRadius: BorderRadius.circular(8)),
              child: Center(child: Text('✏️ Edit', style: dmSans(size: 12, weight: FontWeight.w700, color: c.text2)))))),
          const SizedBox(width: 6),
          Expanded(child: GestureDetector(onTap: onToggle,
            child: Container(padding: const EdgeInsets.symmetric(vertical: 7),
              decoration: BoxDecoration(color: isActive ? c.amberLight : c.greenLight, border: Border.all(color: isActive ? c.amber : c.green), borderRadius: BorderRadius.circular(8)),
              child: Center(child: Text(isActive ? 'Deactivate' : 'Activate', style: dmSans(size: 12, weight: FontWeight.w700, color: isActive ? c.amber : c.green)))))),
          const SizedBox(width: 6),
          GestureDetector(onTap: onRemove,
            child: Container(width: 36, padding: const EdgeInsets.symmetric(vertical: 7),
              decoration: BoxDecoration(color: c.redLight, border: Border.all(color: c.red.withOpacity(0.3)), borderRadius: BorderRadius.circular(8)),
              child: Center(child: Icon(Icons.delete_outline, size: 16, color: c.red)))),
        ]),
      ]),
    );
  }
}

class _RoleChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _RoleChip({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? c.primary : c.bg,
          border: Border.all(color: active ? c.primary : c.line),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label, style: dmSans(size: 12, weight: FontWeight.w700, color: active ? Colors.white : c.text2)),
      ),
    );
  }
}

class _StaffModal extends StatefulWidget {
  final StaffMember? staff;
  const _StaffModal({this.staff});
  @override
  State<_StaffModal> createState() => _StaffModalState();
}

class _StaffModalState extends State<_StaffModal> {
  late TextEditingController _first, _last, _email, _phone, _pin;
  String _role = 'Barista';
  String _schedule = 'Mon–Fri · 7AM–3PM';
  String _status = 'active';

  @override
  void initState() {
    super.initState();
    final s = widget.staff;
    _first = TextEditingController(text: s?.first ?? '');
    _last = TextEditingController(text: s?.last ?? '');
    _email = TextEditingController(text: s?.email ?? '');
    _phone = TextEditingController(text: s?.phone ?? '');
    _pin = TextEditingController(text: s?.pin ?? '');
    _role = s?.role ?? 'Barista';
    if (_role == 'Shift Lead') {
      _role = 'Barista';
    }
    _schedule = s?.schedule ?? 'Mon–Fri · 7AM–3PM';
    _status = s?.status ?? 'active';
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;
    final isEdit = widget.staff != null;
    final initials = '${_first.text.isNotEmpty ? _first.text[0] : '?'}${_last.text.isNotEmpty ? _last.text[0] : ''}'.toUpperCase();

    return Container(
      decoration: BoxDecoration(color: c.card, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 24),
      child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: c.line, borderRadius: BorderRadius.circular(2)))),
        const SizedBox(height: 14),
        // Avatar preview
        Center(child: Container(
          width: 56, height: 56,
          decoration: BoxDecoration(color: c.primary, borderRadius: BorderRadius.circular(14)),
          child: Center(child: Text(initials, style: dmSans(size: 20, weight: FontWeight.w800, color: Colors.white))),
        )),
        const SizedBox(height: 4),
        Center(child: Text('Avatar from initials', style: dmSans(size: 11, color: c.muted))),
        const SizedBox(height: 14),
        Text(isEdit ? 'Edit Staff Member' : 'Add Staff Member', style: playfair(size: 18, color: c.text)),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: AppTextField(controller: _first, label: 'First Name', hint: 'e.g. Maria')),
          const SizedBox(width: 10),
          Expanded(child: AppTextField(controller: _last, label: 'Last Name', hint: 'e.g. Santos')),
        ]),
        const SizedBox(height: 10),
        AppTextField(controller: _email, label: 'Email', hint: 'e.g. maria@triadcoffee.com', keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: AppTextField(controller: _phone, label: 'Phone', keyboardType: TextInputType.phone)),
          const SizedBox(width: 10),
          Expanded(child: AppTextField(controller: _pin, label: 'PIN (4 digits)', keyboardType: TextInputType.number, obscureText: true)),
        ]),
        const SizedBox(height: 10),
        _LabeledDropdown(label: 'Role', value: _role, items: const ['Barista','Cashier','Manager'], onChanged: (v) => setState(() => _role = v!)),
        const SizedBox(height: 10),
        _LabeledDropdown(label: 'Schedule', value: _schedule, items: const [
          'Mon–Fri · 7AM–3PM','Mon–Fri · 3PM–11PM','Tue–Sat · 7AM–3PM','Wed–Sun · 7AM–3PM','Weekends Only',
        ], onChanged: (v) => setState(() => _schedule = v!)),
        const SizedBox(height: 10),
        _LabeledDropdown(label: 'Status', value: _status, items: const ['active','inactive'], onChanged: (v) => setState(() => _status = v!)),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: OutlineButton2(label: 'Cancel', onTap: () => Navigator.pop(context))),
          const SizedBox(width: 10),
          Expanded(child: PrimaryButton(label: isEdit ? '✓ Save' : '✓ Add Staff', onTap: _save)),
        ]),
      ])),
    );
  }

  void _save() {
    if (_first.text.trim().isEmpty || _last.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('First and last name required.')));
      return;
    }
    final state = context.read<AppState>();
    final s = StaffMember(
      id: widget.staff?.id ?? state.getNextStaffId(),
      first: _first.text.trim(), last: _last.text.trim(),
      email: _email.text.trim(), phone: _phone.text.trim(),
      role: _role, pin: _pin.text.trim().isEmpty ? '0000' : _pin.text.trim(),
      schedule: _schedule, status: _status,
      joined: widget.staff?.joined ?? DateTime.now().toIso8601String().split('T')[0],
    );
    if (widget.staff != null) { state.updateStaff(s); } else { state.addStaff(s); }
    Navigator.pop(context);
  }
}

class _LabeledDropdown extends StatelessWidget {
  final String label, value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  const _LabeledDropdown({required this.label, required this.value, required this.items, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().colors;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: dmSans(size: 12, weight: FontWeight.w700, color: c.text2)),
      const SizedBox(height: 5),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(color: c.bg, border: Border.all(color: c.line), borderRadius: BorderRadius.circular(9)),
        child: DropdownButtonHideUnderline(child: DropdownButton<String>(
          value: value, isExpanded: true,
          style: dmSans(size: 13, color: c.text),
          dropdownColor: c.card,
          icon: Icon(Icons.expand_more, size: 16, color: c.muted),
          onChanged: onChanged,
          items: items.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
        )),
      ),
    ]);
  }
}
