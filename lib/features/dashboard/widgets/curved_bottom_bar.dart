import 'dart:math' as Math;
import 'package:flutter/material.dart';
import 'package:stuwrite_user/features/dashboard/models/navigation_model.dart';
import 'package:stuwrite_user/localization/language_constrants.dart';
import 'package:stuwrite_user/utill/custom_themes.dart';

/// "Modern curved" bottom navigation: a rounded white bar with a cradle in the middle that holds a raised,
/// round navy button. The tabs (and what they open) are whatever [screens] contains; the middle one is the
/// raised button. Only the look is handled here.
class CurvedBottomBar extends StatelessWidget {
  final List<NavigationModel> screens;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  static const double barHeight = 62;
  static const double bubbleSize = 56;
  static const double bubbleLift = 26;   // how far the bubble rises above the bar
  static const double cradleGap = 10;    // clear space between the bubble and the curve of the bar
  static const double sideMargin = 12;
  static const double bottomMargin = 8;
  static const Color accent = Color(0xFFF2B33D);
  static const Color activeBlue = Color(0xFF1A3A8F);

  const CurvedBottomBar({super.key, required this.screens, required this.selectedIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final int center = screens.length ~/ 2;
    final Color navy = Theme.of(context).primaryColor;
    final Color barColor = Theme.of(context).cardColor;

    return SafeArea(
      top: false,
      child: SizedBox(
        height: barHeight + bubbleLift + bottomMargin,
        child: Stack(alignment: Alignment.bottomCenter, children: [

          Positioned(
            left: sideMargin, right: sideMargin, bottom: bottomMargin, height: barHeight,
            child: CustomPaint(
              painter: _CurvedBarPainter(color: barColor, shadowColor: navy.withValues(alpha: .22),
                bubbleRadius: bubbleSize / 2, bubbleCenterY: -bubbleLift + bubbleSize / 2, gap: cradleGap),
              child: Row(children: [
                for(int i = 0; i < screens.length; i++) ...[
                  i == center
                    ? const SizedBox(width: bubbleSize + 44)
                    : Expanded(child: _TabItem(
                        model: screens[i], selected: i == selectedIndex, color: navy, onTap: () => onTap(i))),
                ],
              ]),
            ),
          ),

          // raised round button (the middle tab)
          Positioned(
            bottom: bottomMargin + barHeight - bubbleSize + bubbleLift,
            child: GestureDetector(
              onTap: () => onTap(center),
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: bubbleSize, height: bubbleSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: [Color.lerp(navy, Colors.white, .12)!, navy]),
                  border: selectedIndex == center ? Border.all(color: accent, width: 3) : null,
                  boxShadow: [BoxShadow(color: navy.withValues(alpha: .35), blurRadius: 14, offset: const Offset(0, 6))],
                ),
                child: Icon(screens[center].iconData ?? Icons.grid_view_rounded, color: Colors.white, size: 28),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  final NavigationModel model;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  const _TabItem({required this.model, required this.selected, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // reference 3: active item (icon, label, underline) in deep blue-navy, inactive in a muted navy-grey
    // In dark mode the deep navy would vanish on the dark bar, so use the (lighter) theme colour / white instead.
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color activeColor = isDark ? color : CurvedBottomBar.activeBlue;
    // Unselected tabs: solid dark navy (light mode) so they stay clearly visible; selected = blue, bold, underlined.
    final Color tone = selected ? activeColor : (isDark ? Colors.white70 : color);
    return InkWell(
      onTap: onTap,
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(model.iconData ?? Icons.circle, color: tone, size: 26),
        const SizedBox(height: 3),
        FittedBox(fit: BoxFit.scaleDown, child: Text(getTranslated(model.name, context) ?? model.name, maxLines: 1,
          style: (selected ? textBold : textMedium).copyWith(color: tone, fontSize: 12))),
        const SizedBox(height: 3),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 3, width: selected ? 38 : 0,
          decoration: BoxDecoration(color: activeColor, borderRadius: BorderRadius.circular(3)),
        ),
      ]),
    );
  }
}

class _CurvedBarPainter extends CustomPainter {
  final Color color;
  final Color shadowColor;
  final double bubbleRadius;   // radius of the raised button
  final double bubbleCenterY;  // its centre, measured from the top edge of the bar
  final double gap;            // clear space kept between the button and the curve
  const _CurvedBarPainter({required this.color, required this.shadowColor,
    required this.bubbleRadius, required this.bubbleCenterY, required this.gap});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width, h = size.height, cx = size.width / 2;
    const double r = 26.0;

    // The cradle is a circle concentric with the button, [gap] larger, so the button never touches the bar.
    final double cr = bubbleRadius + gap;
    final double dx = cr * 0.9;                                   // where the arc starts / ends horizontally
    final double dy = bubbleCenterY + (cr * cr - dx * dx > 0 ? Math.sqrt(cr * cr - dx * dx) : 0);

    final Path path = Path()
      ..moveTo(r, 0)
      ..lineTo(cx - cr - 26, 0)
      ..cubicTo(cx - cr - 8, 0, cx - dx - 4, dy - 14, cx - dx, dy)
      ..arcToPoint(Offset(cx + dx, dy), radius: Radius.circular(cr), clockwise: false)
      ..cubicTo(cx + dx + 4, dy - 14, cx + cr + 8, 0, cx + cr + 26, 0)
      ..lineTo(w - r, 0)
      ..arcToPoint(Offset(w, r), radius: const Radius.circular(r))
      ..lineTo(w, h - r)
      ..arcToPoint(Offset(w - r, h), radius: const Radius.circular(r))
      ..lineTo(r, h)
      ..arcToPoint(Offset(0, h - r), radius: const Radius.circular(r))
      ..lineTo(0, r)
      ..arcToPoint(Offset(r, 0), radius: const Radius.circular(r))
      ..close();

    canvas.drawShadow(path, shadowColor, 9, false);
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _CurvedBarPainter old) =>
      old.color != color || old.shadowColor != shadowColor || old.bubbleRadius != bubbleRadius ||
      old.bubbleCenterY != bubbleCenterY || old.gap != gap;
}
