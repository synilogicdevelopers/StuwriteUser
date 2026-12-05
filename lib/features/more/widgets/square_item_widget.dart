import 'package:flutter/material.dart';
import 'package:stuwrite_user/features/cart/controllers/cart_controller.dart';
import 'package:stuwrite_user/helper/price_converter.dart';
import 'package:stuwrite_user/theme/controllers/theme_controller.dart';
import 'package:stuwrite_user/utill/custom_themes.dart';
import 'package:stuwrite_user/utill/dimensions.dart';
import 'package:provider/provider.dart';

class SquareButtonWidget extends StatelessWidget {
  final String image;
  final IconData? icon;
  final String? title;
  final Widget? navigateTo;
  final int count;
  final bool hasCount;
  final bool isWallet;
  final double? balance;
  final bool isLoyalty;
  final String? subTitle;
  final Function? onTap;
  final double? boxWidth;
  final double? boxHeight;
  final EdgeInsetsGeometry boxPadding;
  /// Wide layout (reference 3): used for the 2x2 grid shown to logged-in users.
  final bool wide;

  const SquareButtonWidget({super.key, required this.image,
    required this.title, this.navigateTo, required this.count,
    required this.hasCount, this.isWallet = false, this.balance, this.subTitle,
    this.isLoyalty = false, this.onTap,
    this.boxWidth,
    this.boxHeight,
    this.boxPadding = const EdgeInsets.all(8.0),
    this.icon,
    this.wide = false,
  });

  /// Redesign (reference 2): a vertical white card - soft light-blue circle with a solid icon,
  /// label under it, a small round chevron button top-right and a light wave at the bottom.
  /// [isWallet] tiles (Orders, Wallet, Loyalty) show their value as a small pill in the top-left corner.
  @override
  Widget build(BuildContext context) {
    final bool dark = Provider.of<ThemeController>(context).darkTheme;
    final Color fg = dark ? Theme.of(context).colorScheme.secondaryContainer : Theme.of(context).primaryColor;
    final String? pill = isWallet
        ? (isLoyalty ? (balance != null ? balance!.toStringAsFixed(0) : '0') : (balance != null ? PriceConverter.convertPrice(context, balance) : '0'))
        : null;

    if (wide) return _buildWide(context, dark, fg, pill);

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        onTap!();
      },
      child: Padding(
        padding: boxPadding,
        child: Container(
          width: boxWidth ?? 100,
          height: boxHeight ?? 104,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: dark ? Colors.white.withValues(alpha:.06) : Colors.white,
            boxShadow: [BoxShadow(color: Theme.of(context).primaryColor.withValues(alpha:.10), blurRadius: 14, offset: const Offset(0, 5))]),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(children: [
              // light-blue wave along the bottom edge
              Positioned(left: 0, right: 0, bottom: 0, height: 16,
                child: CustomPaint(painter: _WavePainter(color: dark ? Colors.white.withValues(alpha:.06) : const Color(0xFFD9E6FF)))),

              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10, left: 4, right: 4, bottom: 8),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Stack(clipBehavior: Clip.none, children: [
                      Container(width: 46, height: 46,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: dark ? Colors.white.withValues(alpha:.08) : const Color(0xFFEAF1FF)),
                        alignment: Alignment.center,
                        child: SizedBox(width: 26, height: 26, child: icon != null
                            ? Icon(icon, color: fg, size: 26)
                            : Image.asset(image, color: fg))),
                      if(hasCount)
                        Positioned(bottom: -3, right: -5,
                          child: Consumer<CartController>(builder: (context, cart, child) {
                            return CircleAvatar(radius: 9, backgroundColor: const Color(0xFFE53935),
                                child: Text(count.toString(), style: titilliumSemiBold.copyWith(color: Colors.white,
                                    fontSize: Dimensions.fontSizeExtraSmall)));
                          })),
                    ]),
                    const SizedBox(height: 8),
                    FittedBox(fit: BoxFit.scaleDown,
                      child: Text(title ?? '', maxLines: 1, textAlign: TextAlign.center,
                          style: titilliumRegular.copyWith(fontSize: 14, color: dark ? fg : const Color(0xFF1F2A44)))),
                  ]),
                ),
              ),

              // small round chevron button, top-right
              Positioned(top: 7, right: 7,
                child: Container(width: 20, height: 20,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: dark ? Colors.white.withValues(alpha:.12) : Colors.white,
                    boxShadow: [BoxShadow(color: Theme.of(context).primaryColor.withValues(alpha:.18), blurRadius: 4, offset: const Offset(0, 1))]),
                  child: Icon(Icons.chevron_right_rounded, color: fg, size: 16))),

              if(pill != null)
                Positioned(top: 7, left: 7,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(color: Theme.of(context).primaryColor.withValues(alpha: dark ? .30 : .10), borderRadius: BorderRadius.circular(10)),
                    child: Text(pill, style: textMedium.copyWith(color: fg, fontSize: 11)))),
            ]),
          ),
        ),
      ),
    );
  }

  /// Reference 3 layout: wide white card, solid navy icon centred in the upper part, label centred below,
  /// plain navy chevron at the right edge and the light-blue wave along the bottom. The Orders / wallet value
  /// is a small light-blue circular badge at the icon's top-right; the cart count is a red badge on the same corner.
  Widget _buildWide(BuildContext context, bool dark, Color fg, String? pill) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        onTap!();
      },
      child: Padding(
        padding: boxPadding,
        child: Container(
          width: boxWidth ?? double.infinity,
          height: boxHeight ?? 80,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: dark ? Colors.white.withValues(alpha:.06) : Colors.white,
            boxShadow: [BoxShadow(color: Theme.of(context).primaryColor.withValues(alpha:.10), blurRadius: 14, offset: const Offset(0, 5))]),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(children: [
              Positioned(left: 0, right: 0, bottom: 0, height: 20,
                child: CustomPaint(painter: _WavePainter(color: dark ? Colors.white.withValues(alpha:.06) : const Color(0xFFD9E6FF)))),

              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10, left: 8, right: 8, bottom: 8),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Stack(clipBehavior: Clip.none, children: [
                      SizedBox(width: 34, height: 34, child: icon != null
                          ? Icon(icon, color: fg, size: 34)
                          : Image.asset(image, color: fg)),
                      if(pill != null)
                        Positioned(top: -8, right: -24,
                          child: Container(
                            constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: dark ? Colors.white.withValues(alpha:.14) : const Color(0xFFDCE8FF), borderRadius: BorderRadius.circular(10)),
                            child: Text(pill, style: textMedium.copyWith(color: fg, fontSize: 11)))),
                      if(hasCount && count > 0)
                        Positioned(top: -7, right: -14,
                          child: CircleAvatar(radius: 9, backgroundColor: const Color(0xFFE53935),
                              child: Text(count.toString(), style: titilliumSemiBold.copyWith(color: Colors.white,
                                  fontSize: Dimensions.fontSizeExtraSmall)))),
                    ]),
                    const SizedBox(height: 4),
                    FittedBox(fit: BoxFit.scaleDown,
                      child: Text(title ?? '', maxLines: 1, textAlign: TextAlign.center,
                          style: titilliumRegular.copyWith(fontSize: 15, color: dark ? fg : const Color(0xFF14285F)))),
                  ]),
                ),
              ),

              // plain chevron, vertically centred at the right edge
              Positioned(right: 10, top: 0, bottom: 0,
                child: Center(child: Icon(Icons.chevron_right_rounded, color: fg, size: 24))),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Draws the soft wave at the bottom of a quick-access tile.
class _WavePainter extends CustomPainter {
  final Color color;
  const _WavePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = Path()
      ..moveTo(0, size.height * .15)
      ..quadraticBezierTo(size.width * .25, size.height * 1.0, size.width * .5, size.height * .85)
      ..quadraticBezierTo(size.width * .78, size.height * .7, size.width, size.height * .05)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _WavePainter old) => old.color != color;
}
