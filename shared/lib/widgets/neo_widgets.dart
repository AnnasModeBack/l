import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Hard-shadow neo card
class NeoCard extends StatelessWidget {
  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final VoidCallback? onTap;

  const NeoCard({
    super.key,
    required this.child,
    this.color = AppTheme.white,
    this.padding = const EdgeInsets.all(14),
    this.margin,
    this.radius = 12,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      margin: margin,
      padding: padding,
      decoration: AppTheme.neoCard(color: color, radius: radius),
      child: child,
    );
    if (onTap == null) return box;
    return GestureDetector(onTap: onTap, child: box);
  }
}

/// Colored square icon badge (tools list)
class NeoIconBadge extends StatelessWidget {
  final IconData icon;
  final Color bg;
  final double size;
  final Color iconColor;

  const NeoIconBadge({
    super.key,
    required this.icon,
    required this.bg,
    this.size = 44,
    this.iconColor = AppTheme.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.black, width: 2),
      ),
      child: Icon(icon, color: iconColor, size: size * 0.48),
    );
  }
}

/// Solid yellow top header strip
class NeoYellowHeader extends StatelessWidget {
  final Widget child;
  final double height;
  final EdgeInsetsGeometry padding;

  const NeoYellowHeader({
    super.key,
    required this.child,
    this.height = 0,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 14),
  });

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      color: AppTheme.yellow,
      padding: EdgeInsets.only(top: top) + (padding as EdgeInsets),
      child: child,
    );
  }
}

/// Bottom nav matching screenshots
class NeoBottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  final List<NeoNavItem> items;

  const NeoBottomNav({
    super.key,
    required this.index,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: AppTheme.neoCard(radius: 14, ox: 3, oy: 3),
        child: Row(
          children: List.generate(items.length, (i) {
            final it = items[i];
            final sel = i == index;
            return Expanded(
              child: GestureDetector(
                onTap: () => onTap(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  decoration: BoxDecoration(
                    color: sel ? AppTheme.pink : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: sel
                        ? Border.all(color: AppTheme.black, width: 2)
                        : null,
                    boxShadow: sel
                        ? const [
                            BoxShadow(
                              color: AppTheme.black,
                              offset: Offset(2, 2),
                              blurRadius: 0,
                            )
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(it.icon,
                          size: 18,
                          color: sel ? AppTheme.white : AppTheme.black),
                      if (sel && it.label != null) ...[
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            it.label!,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class NeoNavItem {
  final IconData icon;
  final String? label;
  const NeoNavItem(this.icon, [this.label]);
}

/// Tools list row like screenshot 1
class NeoToolTile extends StatelessWidget {
  final IconData icon;
  final Color badgeColor;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const NeoToolTile({
    super.key,
    required this.icon,
    required this.badgeColor,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: AppTheme.neoCard(radius: 12, ox: 4, oy: 4),
        child: Row(
          children: [
            NeoIconBadge(icon: icon, bg: badgeColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                          color: AppTheme.textDark)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textMuted.withOpacity(0.85),
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppTheme.black,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.keyboard_arrow_down_rounded,
                  color: AppTheme.white, size: 22),
            ),
          ],
        ),
      ),
    );
  }
}
