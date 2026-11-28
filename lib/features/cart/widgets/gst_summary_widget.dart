import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stuwrite_user/features/cart/controllers/cart_controller.dart';
import 'package:stuwrite_user/features/cart/domain/models/gst_summary_model.dart';
import 'package:stuwrite_user/helper/price_converter.dart';
import 'package:stuwrite_user/localization/language_constrants.dart';
import 'package:stuwrite_user/utill/custom_themes.dart';
import 'package:stuwrite_user/utill/dimensions.dart';

/// GST that is already contained in the (inclusive) prices of the checked cart items.
///
/// * [compact] (cart): one line, "GST included: ₹x".
/// * detailed (checkout): taxable value + CGST/SGST or IGST for the chosen delivery address.
///
/// Nothing is added to the payable amount; this is information only. Renders nothing when GST is not active
/// or the cart carries no GST.
class GstSummaryWidget extends StatefulWidget {
  final int? addressId;
  final String? couponCode;
  final bool compact;

  /// Change this value to force a refresh (e.g. the cart total after a quantity change).
  final String refreshToken;

  const GstSummaryWidget({super.key, this.addressId, this.couponCode, this.compact = false, this.refreshToken = ''});

  @override
  State<GstSummaryWidget> createState() => _GstSummaryWidgetState();
}

class _GstSummaryWidgetState extends State<GstSummaryWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void didUpdateWidget(covariant GstSummaryWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.addressId != widget.addressId || oldWidget.couponCode != widget.couponCode || oldWidget.refreshToken != widget.refreshToken) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
  }

  void _load() {
    if (!mounted) return;
    Provider.of<CartController>(context, listen: false).getGstSummary(couponCode: widget.couponCode, addressId: widget.addressId);
  }

  Widget _row(BuildContext context, String title, double amount, {bool bold = false}) {
    final style = (bold ? titilliumSemiBold : titilliumRegular).copyWith(
      fontSize: Dimensions.fontSizeSmall,
      color: bold ? Theme.of(context).textTheme.bodyLarge?.color : Theme.of(context).hintColor,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(title, style: style),
        Text(PriceConverter.convertPrice(context, amount), style: style),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CartController>(builder: (context, cart, _) {
      final GstSummaryModel? gst = cart.gstSummary;
      if (gst == null || !gst.gstActive || gst.totalGst <= 0) {
        return const SizedBox.shrink();
      }

      if (widget.compact) {
        return Padding(
          padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeExtraSmall),
          child: _row(context, getTranslated('gst_included', context) ?? 'GST included', gst.totalGst),
        );
      }

      return Padding(
        padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            '${getTranslated('gst_details', context) ?? 'GST details'} (${getTranslated('inclusive_of_all_taxes', context) ?? 'Inclusive of all taxes'})',
            style: titilliumSemiBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyLarge?.color),
          ),
          const SizedBox(height: 2),
          _row(context, getTranslated('taxable_value', context) ?? 'Taxable value', gst.taxableValue),
          if (gst.addressKnown && gst.isInterState)
            _row(context, getTranslated('igst', context) ?? 'IGST', gst.igst)
          else ...[
            _row(context, getTranslated('cgst', context) ?? 'CGST', gst.cgst),
            _row(context, getTranslated('sgst', context) ?? 'SGST', gst.sgst),
          ],
          _row(context, getTranslated('total_gst', context) ?? 'Total GST', gst.totalGst, bold: true),
          if (gst.placeOfSupply != null && gst.placeOfSupply!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text('${getTranslated('place_of_supply', context) ?? 'Place of supply'}: ${gst.placeOfSupply}',
                  style: titilliumRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor)),
            ),
          if (!gst.addressKnown)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(getTranslated('gst_split_after_address', context) ?? 'CGST/SGST or IGST is confirmed for your delivery address.',
                  style: titilliumRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor)),
            ),
        ]),
      );
    });
  }
}
