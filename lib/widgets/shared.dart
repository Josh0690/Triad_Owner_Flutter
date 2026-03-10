import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  const AppCard({super.key, required this.child, this.padding, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().colors;
    Widget w = Container(
      padding: padding ?? const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: c.line),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: child,
    );
    if (onTap != null) {
      w = GestureDetector(onTap: onTap, child: w);
    }
    return w;
  }
}

class KpiCard extends StatelessWidget {
  final String emoji;
  final String value;
  final String label;
  final String? sub;
  final Color bgColor;
  const KpiCard({super.key, required this.emoji, required this.value, required this.label, this.sub, required this.bgColor});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().colors;
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(9)),
          child: Center(child: Text(emoji, style: const TextStyle(fontSize: 16))),
        ),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: dmSans(size: 18, weight: FontWeight.w800, color: c.text)),
          Text(label, style: dmSans(size: 10, weight: FontWeight.w600, color: c.muted)),
          if (sub != null) Text(sub!, style: dmSans(size: 10, color: c.muted)),
        ])),
      ]),
    );
  }
}

class PanelHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const PanelHeader({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      child: Row(children: [
        Expanded(child: Text(title, style: dmSans(size: 14, weight: FontWeight.w800, color: c.text))),
        if (trailing != null) trailing!,
      ]),
    );
  }
}

class StatusBadge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  const StatusBadge({super.key, required this.label, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(label, style: dmSans(size: 11, weight: FontWeight.w700, color: fg)),
    );
  }
}

class AppDivider extends StatelessWidget {
  const AppDivider({super.key});
  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().colors;
    return Divider(height: 1, thickness: 1, color: c.line);
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().colors;
    return Text(text, style: dmSans(size: 11, weight: FontWeight.w800, color: c.muted).copyWith(letterSpacing: 0.8));
  }
}

class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final TextInputType? keyboardType;
  final bool obscureText;
  const AppTextField({super.key, required this.controller, required this.label, this.hint, this.keyboardType, this.obscureText = false});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().colors;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: dmSans(size: 12, weight: FontWeight.w700, color: c.text2)),
      const SizedBox(height: 5),
      TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        style: dmSans(size: 14, color: c.text),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: dmSans(size: 14, color: c.muted),
          filled: true,
          fillColor: c.bg,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: c.line)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: c.line)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: c.primary, width: 1.5)),
        ),
      ),
    ]);
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool small;
  const PrimaryButton({super.key, required this.label, required this.onTap, this.small = false});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: small ? 14 : 18, vertical: small ? 8 : 12),
        decoration: BoxDecoration(
          color: c.primary,
          borderRadius: BorderRadius.circular(9),
          boxShadow: [BoxShadow(color: c.primary.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: Text(label, style: dmSans(size: small ? 13 : 14, weight: FontWeight.w700, color: Colors.white)),
      ),
    );
  }
}

class OutlineButton2 extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color? color;
  const OutlineButton2({super.key, required this.label, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AppState>().colors;
    final fg = color ?? c.text2;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: c.line),
          color: c.card,
        ),
        child: Text(label, style: dmSans(size: 13, weight: FontWeight.w700, color: fg)),
      ),
    );
  }
}
