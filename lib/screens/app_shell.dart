import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';
import 'dashboard_screen.dart';
import 'orders_screen.dart';
import 'stock_screen.dart';
import 'menu_screen.dart';
import 'staff_screen.dart';
import 'more_screen.dart';
import 'audit_log_screen.dart';
import 'menu_archive_screen.dart';
import 'staff_archive_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _showNotifs = false;

  static const _tabs = [
    DashboardScreen(),
    OrdersScreen(),
    StockScreen(),
    MenuScreen(),
    StaffScreen(),
    MoreScreen(),
    AuditLogScreen(),
    MenuArchiveScreen(),
    StaffArchiveScreen(),
  ];

  static const _titles = [
    'Dashboard', 'Orders', 'Stock Manager',
    'Menu & Pricing', 'Staff Accounts', 'Settings',
    'Audit Log',
    'Menu Archive',
    'Staff Archive',
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final tab = state.currentTab;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: state.colors.bg,
      drawer: _SideDrawer(
        currentTab: tab,
        onTabSelected: (i) {
          state.setTab(i);
          Navigator.pop(context);
        },
      ),
      body: Stack(children: [
        Column(children: [
          _TopBar(
            title: _titles[tab],
            onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
            onNotifTap: () => setState(() {
              _showNotifs = !_showNotifs;
              if (_showNotifs) state.markAllNotifsRead();
            }),
          ),
          Expanded(child: IndexedStack(index: tab, children: _tabs)),
        ]),
        if (_showNotifs)
          Positioned(
            top: MediaQuery.of(context).padding.top + 44,
            right: 0,
            child: _NotifDropdown(
              onClose: () => setState(() => _showNotifs = false)),
          ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SIDE DRAWER
// ─────────────────────────────────────────────────────────────────────────────

class _SideDrawer extends StatelessWidget {
  final int currentTab;
  final void Function(int) onTabSelected;
  const _SideDrawer({required this.currentTab, required this.onTabSelected});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;
    final hasStockAlert = state.lowStockProducts.isNotEmpty;

    return Drawer(
      width: 272,
      backgroundColor: c.card,
      child: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // ── Brand ──────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Triad Coffee\nRoaster',
                  style: playfair(size: 21, color: c.primary, weight: FontWeight.w900)),
              const SizedBox(height: 3),
              Text('MANAGER PORTAL',
                  style: dmSans(size: 10, weight: FontWeight.w700,
                      color: c.muted).copyWith(letterSpacing: 0.12)),
            ]),
          ),

          // ── Owner badge ─────────────────────────────────────────
          Container(
            margin: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: c.primaryLight,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: c.primaryMed),
            ),
            child: Row(children: [
              Container(
                width: 34, height: 34,
                decoration: BoxDecoration(color: c.primary,
                    borderRadius: BorderRadius.circular(8)),
                child: const Center(child: Text('🧑‍💼',
                    style: TextStyle(fontSize: 16))),
              ),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(state.ownerName,
                    style: dmSans(size: 14, weight: FontWeight.w700, color: c.text)),
                Text('👑 Owner',
                    style: dmSans(size: 12, weight: FontWeight.w600, color: c.primary)),
              ])),
              Text('✎', style: TextStyle(fontSize: 12, color: c.muted)),
            ]),
          ),

          // ── Nav items ───────────────────────────────────────────
          Expanded(child: ListView(padding: EdgeInsets.zero, children: [
            _DrawerLabel('Overview', c),
            _DrawerItem(icon: '📊', label: 'Dashboard', active: currentTab == 0,
                onTap: () => onTabSelected(0), c: c),
            _DrawerItem(icon: '🧾', label: 'Orders', active: currentTab == 1,
                onTap: () => onTabSelected(1), c: c),
            _DrawerItem(icon: '📦', label: 'Stock Manager', active: currentTab == 2,
                onTap: () => onTabSelected(2), c: c, badge: hasStockAlert),

            _DrawerDivider(c),
            _DrawerLabel('More', c),
            _DrawerItem(icon: '👥', label: 'Staff Accounts', active: currentTab == 4,
                onTap: () => onTabSelected(4), c: c),
            _DrawerItem(icon: '🍵', label: 'Menu & Pricing', active: currentTab == 3,
                onTap: () => onTabSelected(3), c: c),
            _DrawerItem(icon: '📋', label: 'Audit Log', active: currentTab == 6,
                onTap: () => onTabSelected(6), c: c),

            _DrawerDivider(c),
            _DrawerLabel('Archive', c),
            _DrawerItem(icon: '📦', label: 'Menu Archive', active: currentTab == 7,
                onTap: () => onTabSelected(7), c: c),
            _DrawerItem(icon: '👤', label: 'Staff Archive', active: currentTab == 8,
                onTap: () => onTabSelected(8), c: c),

            _DrawerDivider(c),
            _DrawerItem(icon: '⚙️', label: 'Settings', active: currentTab == 5,
                onTap: () => onTabSelected(5), c: c),
          ])),

        ]),
      ),
    );
  }
}

class _DrawerLabel extends StatelessWidget {
  final String label;
  final AppColors c;
  const _DrawerLabel(this.label, this.c);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
    child: Text(label.toUpperCase(), textAlign: TextAlign.left,
        style: dmSans(size: 10, weight: FontWeight.w800,
            color: c.muted).copyWith(letterSpacing: 0.1)),
  );
}

class _DrawerDivider extends StatelessWidget {
  final AppColors c;
  const _DrawerDivider(this.c);
  @override
  Widget build(BuildContext context) => Container(
    height: 1, color: c.line,
    margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
  );
}

class _DrawerItem extends StatelessWidget {
  final String icon, label;
  final bool active, badge;
  final VoidCallback onTap;
  final AppColors c;
  const _DrawerItem({
    required this.icon, required this.label, required this.active,
    required this.onTap, required this.c, this.badge = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        margin: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: active ? c.primaryLight : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(children: [
          Stack(children: [
            Text(icon, style: const TextStyle(fontSize: 16, height: 1.2)),
            if (badge) Positioned(top: 0, right: 0,
              child: Container(width: 7, height: 7,
                  decoration: BoxDecoration(color: c.red, shape: BoxShape.circle,
                      border: Border.all(color: c.card, width: 1)))),
          ]),
          const SizedBox(width: 10),
          Text(label, style: dmSans(
            size: 14,
            weight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? c.primary : c.text2,
          )),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TOP BAR
// ─────────────────────────────────────────────────────────────────────────────

class _TopBar extends StatefulWidget {
  final String title;
  final VoidCallback onMenuTap;
  final VoidCallback onNotifTap;
  const _TopBar({required this.title, required this.onMenuTap, required this.onNotifTap});
  @override
  State<_TopBar> createState() => _TopBarState();
}

class _TopBarState extends State<_TopBar> {

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;
    final unread = state.unreadNotifCount;

    return SafeArea(
      bottom: false,
      child: Container(
        height: 56,
        color: c.card,
        child: Stack(alignment: Alignment.center, children: [
          Positioned(bottom: 0, left: 0, right: 0,
              child: Container(height: 1, color: c.line)),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(children: [
              // ── Hamburger ──
              GestureDetector(
                onTap: widget.onMenuTap,
                child: Container(
                  width: 38, height: 38,
                  decoration: BoxDecoration(
                    color: c.bg, borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: c.line),
                  ),
                  child: Center(child: Icon(Icons.menu, size: 20, color: c.text)),
                ),
              ),
              const SizedBox(width: 12),

              // ── Title ──
              Expanded(
                child: Text(widget.title,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: dmSans(size: 16, weight: FontWeight.w800, color: c.text)),
              ),
              const SizedBox(width: 12),

              // ── Right actions ──
              Row(mainAxisSize: MainAxisSize.min, children: [
                // Bell
                GestureDetector(
                  onTap: widget.onNotifTap,
                  child: Stack(children: [
                    Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(color: c.bg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: c.line)),
                      child: const Center(child: Text('🔔',
                          style: TextStyle(fontSize: 16))),
                    ),
                    if (unread > 0)
                      Positioned(top: 0, right: 0,
                        child: Container(
                          width: 16, height: 16,
                          decoration: BoxDecoration(color: c.red,
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(color: c.card, width: 1.5)),
                          child: Center(child: Text('$unread',
                              style: dmSans(size: 8, weight: FontWeight.w800,
                                  color: Colors.white))),
                        )),
                  ]),
                ),
                const SizedBox(width: 6),
                // Theme
                GestureDetector(
                  onTap: () => _showThemePicker(context),
                  child: Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(color: c.bg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: c.line)),
                    child: const Center(child: Text('🎨',
                        style: TextStyle(fontSize: 16))),
                  ),
                ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }

  void _showThemePicker(BuildContext context) {
    final state = context.read<AppState>();
    showModalBottomSheet(
      context: context,
      backgroundColor: state.colors.card,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => ChangeNotifierProvider.value(
          value: state, child: _ThemePicker()),
    );
  }
}


// ─────────────────────────────────────────────────────────────────────────────
// NOTIFICATION DROPDOWN
// ─────────────────────────────────────────────────────────────────────────────

class _NotifDropdown extends StatelessWidget {
  final VoidCallback onClose;
  const _NotifDropdown({required this.onClose});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;

    final items = [
      ...state.lowStockProducts.map((p) => (
        product: p,
        icon: p.stockStatus == 'critical' ? '🔴' : '🟡',
        msg: '${p.name} — ${p.stockStatus == 'critical' ? 'critically low' : 'running low'} (${p.qty} ${p.unit})',
        time: 'Now', isStock: true,
      )),
      ...state.notifications.map((n) => (
        product: null,
        icon: n.icon, msg: n.message, time: n.time, isStock: false
      ))
    ];

    return Material(
      color: Colors.transparent,
      child: Container(
        width: 295,
        constraints: const BoxConstraints(maxHeight: 360),
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          color: c.card, borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.line),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12),
              blurRadius: 20, offset: const Offset(0, 6))],
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Notifications', style: playfair(size: 15, color: c.text)),
              GestureDetector(onTap: onClose,
                  child: Icon(Icons.close, size: 16, color: c.muted)),
            ]),
          ),
          Container(height: 1, color: c.line),
          if (items.isEmpty)
            Padding(padding: const EdgeInsets.all(20),
                child: Center(child: Text('All caught up! ✅',
                    style: dmSans(color: c.muted))))
          else
            Flexible(child: ListView.separated(
              shrinkWrap: true,
              itemCount: items.length,
              separatorBuilder: (_, __) => Container(height: 1, color: c.line),
              itemBuilder: (ctx, i) {
                final n = items[i];
                return GestureDetector(
                  onTap: n.isStock ? () { onClose(); state.setTab(2); } : null,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                    color: n.isStock
                        ? c.primaryLight.withOpacity(0.5) : Colors.transparent,
                    child: Row(children: [
                      Text(n.icon, style: const TextStyle(fontSize: 14)),
                      const SizedBox(width: 8),
                      Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(n.msg, style: dmSans(size: 13,
                            weight: FontWeight.w600, color: c.text)),
                        Text(n.time, style: dmSans(size: 11, color: c.muted)),
                      ])),
                    ]),
                  ),
                );
              },
            )),
          Container(height: 1, color: c.line),
          GestureDetector(
            onTap: onClose,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(color: c.primaryLight,
                  borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(12))),
              child: Center(child: Text('View All Notifications →',
                  style: dmSans(size: 13, weight: FontWeight.w700,
                      color: c.primary))),
            ),
          ),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// THEME PICKER
// ─────────────────────────────────────────────────────────────────────────────

class _ThemePicker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.colors;
    final themes = [
      (AppThemeMode.light,    '☀️', 'Light'),
      (AppThemeMode.dark,     '🌙', 'Dark'),
      (AppThemeMode.espresso, '☕', 'Espresso'),
      (AppThemeMode.sage,     '🌿', 'Sage'),
      (AppThemeMode.blush,    '🌸', 'Blush'),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 36, height: 4,
            decoration: BoxDecoration(color: c.line,
                borderRadius: BorderRadius.circular(99))),
        const SizedBox(height: 12),
        Text('Appearance',
            style: playfair(size: 20, weight: FontWeight.w900, color: c.text)),
        const SizedBox(height: 16),
        Row(children: themes.map((t) {
          final sel = state.themeMode == t.$1;
          return Expanded(child: GestureDetector(
            onTap: () { state.setTheme(t.$1); Navigator.pop(context); },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: sel ? c.primaryLight : c.bg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: sel ? c.primary : c.line,
                    width: sel ? 2 : 1.5),
              ),
              child: Column(children: [
                Text(t.$2, style: const TextStyle(fontSize: 20)),
                const SizedBox(height: 4),
                Text(t.$3, style: dmSans(size: 10,
                    weight: sel ? FontWeight.w700 : FontWeight.w500,
                    color: sel ? c.primary : c.text2)),
              ]),
            ),
          ));
        }).toList()),
      ]),
    );
  }
}
