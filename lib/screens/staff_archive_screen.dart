import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';

class StaffArchiveScreen extends StatefulWidget {
  const StaffArchiveScreen({super.key});
  @override
  State<StaffArchiveScreen> createState() => _StaffArchiveScreenState();
}

class _StaffArchiveScreenState extends State<StaffArchiveScreen> {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;
    final archived = state.archivedStaff;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      child: Column(children: [
        AppCard(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Icon(Icons.archive_outlined, color: c.muted, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Archived staff are permanently deleted after 30 days.',
                style: dmSans(color: c.muted, size: 13),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        if (archived.isEmpty)
          AppCard(
              child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                      child: Text('The staff archive is empty.',
                          style: dmSans(color: c.muted)))))
        else
          ...archived.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _ArchivedStaffCard(
                  staff: s,
                  onRestore: () => context.read<AppState>().restoreStaff(s.id),
                  onDelete: () => _confirmDelete(s),
                ),
              )),
      ]),
    );
  }

  void _confirmDelete(StaffMember s) {
    final c = context.read<AppState>().colors;
    showDialog(
        context: context,
        builder: (_) => AlertDialog(
              backgroundColor: c.card,
              title: Text('Delete Permanently',
                  style:
                      dmSans(size: 16, weight: FontWeight.w800, color: c.text)),
              content: Text(
                  'Permanently delete "${s.fullName}"? This action cannot be undone.',
                  style: dmSans(color: c.text2)),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Cancel', style: dmSans(color: c.muted))),
                TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      context.read<AppState>().permanentlyDeleteStaff(s.id);
                    },
                    child: Text('Delete',
                        style:
                            dmSans(color: c.red, weight: FontWeight.w700))),
              ],
            ));
  }
}

class _ArchivedStaffCard extends StatelessWidget {
  final StaffMember staff;
  final VoidCallback onRestore;
  final VoidCallback onDelete;
  const _ArchivedStaffCard(
      {required this.staff, required this.onRestore, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().colors;
    final daysLeft = staff.archivedAt != null
        ? 30 - DateTime.now().difference(staff.archivedAt!).inDays
        : 30;

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                  color: c.muted.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(11)),
              child: Center(
                  child: Text(staff.initials,
                      style: dmSans(
                          size: 15,
                          weight: FontWeight.w800,
                          color: c.text2))),
            ),
            const SizedBox(width: 10),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(staff.fullName,
                      style: dmSans(
                          size: 14, weight: FontWeight.w700, color: c.muted)),
                  Text(staff.email,
                      style: dmSans(size: 11, color: c.muted)),
                ])),
          ]),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.timer_outlined, color: c.muted, size: 14),
              const SizedBox(width: 4),
              Text('$daysLeft days left', style: dmSans(size: 11, color: c.muted)),
              const Spacer(),
              GestureDetector(
                onTap: onRestore,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: c.bg,
                    border: Border.all(color: c.line),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text('↩️ Restore', style: dmSans(size: 11, weight: FontWeight.w700, color: c.primary)),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: onDelete,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: c.bg,
                    border: Border.all(color: c.line),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text('🗑️ Delete', style: dmSans(size: 11, weight: FontWeight.w700, color: c.red)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}