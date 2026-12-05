import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stuwrite_user/features/checkout/controllers/checkout_controller.dart';
import 'package:stuwrite_user/theme/controllers/theme_controller.dart';
import 'package:stuwrite_user/utill/custom_themes.dart';
import 'package:stuwrite_user/utill/dimensions.dart';

/// One of the separate online options: UPI, Credit Card or Debit Card.
/// They all go through the same gateway (Razorpay), [option] tells the server which
/// instrument to show in the payment popup.
class PaymentOptionTileWidget extends StatelessWidget {
  final int gatewayIndex;
  final String gatewayName;
  final String option; // 'upi' | 'credit_card' | 'debit_card'
  final String title;
  final String subtitle;
  const PaymentOptionTileWidget({super.key, required this.gatewayIndex, required this.gatewayName,
    required this.option, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Consumer<CheckoutController>(builder: (context, order, _) {
      final bool selected = order.paymentMethodIndex == gatewayIndex && order.selectedPaymentOption == option;
      return InkWell(
        onTap: () => order.setDigitalPaymentMethodName(gatewayIndex, gatewayName, option: option),
        child: Row(children: [
          SizedBox(width: 72, child: Align(alignment: Alignment.centerLeft,
              child: option == 'upi' ? const _UpiBadges() : Icon(Icons.credit_card, size: 26, color: Theme.of(context).primaryColor))),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: textRegular.copyWith(fontSize: Dimensions.fontSizeLarge, color: Theme.of(context).textTheme.bodyLarge?.color)),
            Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: textRegular.copyWith(fontSize: Dimensions.fontSizeExtraSmall, color: Theme.of(context).hintColor)),
          ])),
          Theme(
            data: Theme.of(context).copyWith(
              unselectedWidgetColor: Provider.of<ThemeController>(context, listen: false).darkTheme
                  ? Theme.of(context).hintColor.withValues(alpha: .5) : Theme.of(context).primaryColor.withValues(alpha: .25)),
            child: Checkbox(
              visualDensity: VisualDensity.compact,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.paddingSizeExtraLarge)),
              value: selected,
              activeColor: Colors.green,
              checkColor: Theme.of(context).cardColor,
              onChanged: (_) => order.setDigitalPaymentMethodName(gatewayIndex, gatewayName, option: option),
            ),
          ),
        ]),
      );
    });
  }
}

/// Simple icon badges for Google Pay, PhonePe and Paytm (to be replaced by the official logos later).
class _UpiBadges extends StatelessWidget {
  const _UpiBadges();

  @override
  Widget build(BuildContext context) {
    Widget badge(String text, Color bg, Color fg, {Border? border}) => Container(
      margin: const EdgeInsets.only(right: 2),
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(4), border: border),
      child: Text(text, style: TextStyle(fontSize: 7, fontWeight: FontWeight.w800, color: fg, height: 1)),
    );
    return Row(mainAxisSize: MainAxisSize.min, children: [
      badge('GPay', Colors.white, const Color(0xFF4285F4), border: Border.all(color: Colors.grey.shade400, width: .5)),
      badge('Pe', const Color(0xFF5F259F), Colors.white),
      badge('Paytm', const Color(0xFF00BAF2), Colors.white),
    ]);
  }
}
