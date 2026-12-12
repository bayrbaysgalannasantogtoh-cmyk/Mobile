import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'state.dart';
import 'theme.dart';

enum AppIcon { home, card, tool, bell, user, chevron, building, megaphone, vote, chart, plus, clock, check, arrow, close }

const Map<AppIcon, String> _paths = {
  AppIcon.home: '<path d="m3 11 9-8 9 8"/><path d="M5 10v10h14V10M9 20v-6h6v6"/>',
  AppIcon.card: '<rect x="3" y="5" width="18" height="14" rx="2"/><path d="M3 10h18M7 15h4"/>',
  AppIcon.tool: '<path d="M14.7 6.3a4 4 0 0 0-5-5L12 4 9 7 6.3 4.7a4 4 0 0 0 5 5L4 17l3 3 7.7-7.7a4 4 0 0 0 5-5L17 10l-3-3Z"/>',
  AppIcon.bell: '<path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9M10 21h4"/>',
  AppIcon.user: '<circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/>',
  AppIcon.chevron: '<path d="m9 18 6-6-6-6"/>',
  AppIcon.building: '<rect x="4" y="3" width="16" height="18" rx="1"/><path d="M8 7h2m4 0h2M8 11h2m4 0h2M8 15h2m4 0h2M10 21v-3h4v3"/>',
  AppIcon.megaphone: '<path d="m3 11 15-6v14L3 13v-2Z"/><path d="m7 14 1 6h4l-1-5"/>',
  AppIcon.vote: '<path d="m7 9 3 3 7-7"/><rect x="3" y="3" width="18" height="18" rx="2"/><path d="M3 15h18"/>',
  AppIcon.chart: '<path d="M4 20V10m6 10V4m6 16v-7m5 7H2"/>',
  AppIcon.plus: '<path d="M12 5v14M5 12h14"/>',
  AppIcon.clock: '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>',
  AppIcon.check: '<path d="m5 12 4 4L19 6"/>',
  AppIcon.arrow: '<path d="M19 12H5m6-6-6 6 6 6"/>',
  AppIcon.close: '<path d="m6 6 12 12M18 6 6 18"/>',
};

/// React-ийн <Icon/> -той ижил SVG дүрс (stroke 1.8, round).
class Ico extends StatelessWidget {
  const Ico(this.name, {super.key, this.size = 22, this.color = AppColors.ink});
  final AppIcon name;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" '
        'stroke="#000000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">'
        '${_paths[name]}</svg>';
    return SvgPicture.string(
      svg,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}

/// Дарагдах боломжтой энгийн wrapper.
class Tap extends StatelessWidget {
  const Tap({super.key, required this.onTap, required this.child});
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: child);
}

class AppHeader extends StatelessWidget {
  const AppHeader({super.key, this.title, this.back = false, this.onBack, this.onBell});
  final VoidCallback? onBell;
  final String? title;
  final bool back;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 82,
      padding: const EdgeInsets.fromLTRB(20, 19, 20, 13),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          if (back)
            Tap(
              onTap: onBack,
              child: Container(
                width: 39,
                height: 39,
                decoration: BoxDecoration(color: const Color(0xFFF2F6F5), borderRadius: BorderRadius.circular(12)),
                child: const Center(child: Ico(AppIcon.arrow)),
              ),
            )
          else
            Container(
              width: 39,
              height: 39,
              decoration: BoxDecoration(
                color: AppColors.teal,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [BoxShadow(color: Color.fromRGBO(10, 117, 108, .20), blurRadius: 12, offset: Offset(0, 5))],
              ),
              child: const Center(child: Ico(AppIcon.building, size: 20, color: Colors.white)),
            ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('СӨХ МЕНЕЖЕР', style: ts(9, weight: FontWeight.w800, color: AppColors.teal, ls: .16)),
                const SizedBox(height: 3),
                Text(title ?? 'Нарны хороолол', style: ts(14, weight: FontWeight.w700)),
              ],
            ),
          ),
          if (!back)
            Tap(onTap: onBell, child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 39,
                  height: 39,
                  decoration: BoxDecoration(color: const Color(0xFFF2F6F5), borderRadius: BorderRadius.circular(12)),
                  child: const Center(child: Ico(AppIcon.bell, size: 21)),
                ),
                if (!app.noticesRead) Positioned(
                  top: -3,
                  right: -3,
                  child: Container(
                    width: 17,
                    height: 17,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.coral,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Text('2', style: ts(9, weight: FontWeight.w800, color: Colors.white, height: 1)),
                  ),
                ),
              ],
            )),
        ],
      ),
    );
  }
}

class NavItem {
  const NavItem(this.id, this.label, this.icon);
  final String id;
  final String label;
  final AppIcon icon;
}

const navItems = [
  NavItem('home', 'Нүүр', AppIcon.home),
  NavItem('payments', 'Төлбөр', AppIcon.card),
  NavItem('requests', 'Хүсэлт', AppIcon.tool),
  NavItem('notices', 'Мэдээ', AppIcon.bell),
  NavItem('profile', 'Профайл', AppIcon.user),
];

class BottomNav extends StatelessWidget {
  const BottomNav({super.key, required this.active, required this.onSelect});
  final String active;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.of(context).padding.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(8, 9, 8, math.max(10, inset)),
      decoration: const BoxDecoration(
        color: Color.fromRGBO(255, 255, 255, .96),
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SizedBox(
        height: 59,
        child: Row(
          children: [
            for (final item in navItems)
              Expanded(
                child: Tap(
                  onTap: () => onSelect(item.id),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Ico(item.icon, color: active == item.id ? AppColors.teal : const Color(0xFF91A09F)),
                            const SizedBox(height: 4),
                            Text(
                              item.label,
                              style: ts(8, weight: FontWeight.w700, color: active == item.id ? AppColors.teal : const Color(0xFF91A09F)),
                            ),
                          ],
                        ),
                      ),
                      if (active == item.id)
                        Positioned(
                          top: -9,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              width: 30,
                              height: 3,
                              decoration: const BoxDecoration(
                                color: AppColors.teal,
                                borderRadius: BorderRadius.vertical(bottom: Radius.circular(5)),
                              ),
                            ),
                          ),
                        ),
                      if (item.id == 'notices' && !app.noticesRead)
                        Positioned(
                          top: 2,
                          right: 23,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: AppColors.coral,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Гарчиг + баруун талд жижиг линк товч.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: ts(15, weight: FontWeight.w800)),
        if (action != null)
          Tap(onTap: onAction, child: Text(action!, style: ts(10, weight: FontWeight.w700, color: AppColors.teal))),
      ],
    );
  }
}

class PageIntro extends StatelessWidget {
  const PageIntro(this.title, this.subtitle, {super.key});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: ts(23, weight: FontWeight.w800, ls: -.03, height: 1.2)),
          const SizedBox(height: 5),
          Text(subtitle, style: ts(13, color: AppColors.muted)),
        ],
      ),
    );
  }
}

/// Тасархай (dashed) хүрээ - upload хайрцагт.
class DashedRRectPainter extends CustomPainter {
  DashedRRectPainter({required this.color, required this.radius});
  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    for (final PathMetric m in path.computeMetrics()) {
      double d = 0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, math.min(d + 4, m.length)), paint);
        d += 7;
      }
    }
  }

  @override
  bool shouldRepaint(covariant DashedRRectPainter old) => old.color != color || old.radius != radius;
}

/// Өргөн дэлгэцэд 2 багана, утсанд 1 багана.
class Grid2 extends StatelessWidget {
  const Grid2(this.children, {super.key});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final width = c.maxWidth >= 640 ? (c.maxWidth - 12) / 2 : c.maxWidth;
        return Wrap(spacing: 12, runSpacing: 12, children: [for (final x in children) SizedBox(width: width, child: x)]);
      });
}
