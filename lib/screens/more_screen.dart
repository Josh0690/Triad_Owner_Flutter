import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      child: Column(children: [
        // Profile card
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(color: c.primaryLight, border: Border.all(color: c.primary.withOpacity(0.3)), borderRadius: BorderRadius.circular(14)),
              child: Center(child: Text('🧑‍💼', style: const TextStyle(fontSize: 26))),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(state.ownerName, style: dmSans(size: 16, weight: FontWeight.w800, color: c.text)),
              Text('👑 Owner', style: dmSans(size: 13, color: c.primary, weight: FontWeight.w600)),
            ])),
            GestureDetector(
              onTap: () => _showEditProfile(context),
              child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(color: c.bg, border: Border.all(color: c.line), borderRadius: BorderRadius.circular(8)),
                child: Text('✎ Edit', style: dmSans(size: 13, weight: FontWeight.w700, color: c.text2))),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        // Appearance
        AppCard(
          padding: const EdgeInsets.all(0),
          child: Column(children: [
            PanelHeader(title: '🎨 Appearance'),
            const AppDivider(),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('THEME', style: dmSans(size: 11, weight: FontWeight.w800, color: c.muted).copyWith(letterSpacing: 0.8)),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 3, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 1.3,
                  children: [
                    _ThemeCard(mode: AppThemeMode.light, label: 'Light', bg: const Color(0xFFF4F2EE), cardBg: Colors.white),
                    _ThemeCard(mode: AppThemeMode.dark, label: 'Dark', bg: const Color(0xFF1A1410), cardBg: const Color(0xFF221E19)),
                    _ThemeCard(mode: AppThemeMode.espresso, label: 'Espresso', bg: const Color(0xFF1C1209), cardBg: const Color(0xFF251A0E)),
                    _ThemeCard(mode: AppThemeMode.sage, label: 'Sage', bg: const Color(0xFFEEF3E8), cardBg: const Color(0xFFF5FAF1)),
                    _ThemeCard(mode: AppThemeMode.blush, label: 'Blush', bg: const Color(0xFFFDF6F0), cardBg: const Color(0xFFFFF9F5)),
                  ],
                ),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        // Quick links
        AppCard(
          padding: const EdgeInsets.all(0),
          child: Column(children: [
            _MenuRow(icon: '📊', label: 'Dashboard', onTap: () => context.read<AppState>().setTab(0)),
            const AppDivider(),
            _MenuRow(icon: '🧾', label: 'Orders', onTap: () => context.read<AppState>().setTab(1)),
            const AppDivider(),
            _MenuRow(icon: '📦', label: 'Stock Manager', onTap: () => context.read<AppState>().setTab(2)),
            const AppDivider(),
            _MenuRow(icon: '🍵', label: 'Menu & Pricing', onTap: () => context.read<AppState>().setTab(3)),
            const AppDivider(),
            _MenuRow(icon: '👥', label: 'Staff Accounts', onTap: () => context.read<AppState>().setTab(4)),
          ]),
        ),
        const SizedBox(height: 12),
        // App info
        AppCard(
          padding: const EdgeInsets.all(14),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('☕', style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text('Triad Coffee Roaster', style: playfair(size: 16, color: c.primary)),
            ]),
            const SizedBox(height: 4),
            Text('Manager Portal · v1.0.0', style: dmSans(size: 12, color: c.muted)),
          ]),
        ),
      ]),
    );
  }

  void _showEditProfile(BuildContext context) {
    final state = context.read<AppState>();
    final ctrl = TextEditingController(text: state.ownerName);
    final c = state.colors;
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(color: c.card, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
        padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: c.line, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 14),
          Text('Edit Profile', style: playfair(size: 18, color: c.text)),
          const SizedBox(height: 14),
          AppTextField(controller: ctrl, label: 'Owner Name', hint: 'Your name'),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: OutlineButton2(label: 'Cancel', onTap: () => Navigator.pop(ctx))),
            const SizedBox(width: 10),
            Expanded(child: PrimaryButton(label: '✓ Save', onTap: () {
              context.read<AppState>().setOwnerName(ctrl.text.trim().isEmpty ? state.ownerName : ctrl.text.trim());
              Navigator.pop(ctx);
            })),
          ]),
        ]),
      ));
  }
}

class _ThemeCard extends StatelessWidget {
  final AppThemeMode mode;
  final String label;
  final Color bg;
  final Color cardBg;
  const _ThemeCard({required this.mode, required this.label, required this.bg, required this.cardBg});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;
    final isActive = state.themeMode == mode;
    return GestureDetector(
      onTap: () => state.setTheme(mode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isActive ? c.primary : c.line, width: isActive ? 2 : 1),
          boxShadow: isActive ? [BoxShadow(color: c.primary.withOpacity(0.25), blurRadius: 6)] : [],
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(width: 10, height: 26, color: bg == const Color(0xFF1A1410) || bg == const Color(0xFF1C1209) ? const Color(0xFF221E19) : Colors.white.withOpacity(0.5)),
            Expanded(child: Container(color: bg)),
          ]),
          Padding(padding: const EdgeInsets.only(top: 4),
            child: Text(label, style: dmSans(size: 10, weight: FontWeight.w700, color: isActive ? c.primary : c.text2))),
          if (isActive) Icon(Icons.check_circle, size: 12, color: c.primary),
        ]),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final String icon, label;
  final VoidCallback onTap;
  const _MenuRow({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().colors;
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: dmSans(size: 14, weight: FontWeight.w600, color: c.text2))),
          Icon(Icons.chevron_right, size: 18, color: c.muted),
        ]),
      ),
    );
  }
}
