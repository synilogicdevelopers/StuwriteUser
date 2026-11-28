import 'package:flutter/material.dart';
import 'package:stuwrite_user/features/order_details/domain/models/order_details_model.dart';
import 'package:stuwrite_user/helper/price_converter.dart';
import 'package:stuwrite_user/localization/language_constrants.dart';
import 'package:stuwrite_user/utill/custom_themes.dart';
import 'package:stuwrite_user/utill/dimensions.dart';
import 'package:stuwrite_user/utill/indian_states.dart';

/// GST contained in the price of an order (read from the values stored on the order lines when it was placed).
/// Information only: the amount payable already includes it. Hidden for orders without GST data.
class OrderGstBreakdownWidget extends StatelessWidget {
  final List<OrderDetailsModel> details;
  const OrderGstBreakdownWidget({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    final lines = details.where((d) => d.gstRate != null).toList();
    if (lines.isEmpty) return const SizedBox.shrink();

    double taxable = 0, cgst = 0, sgst = 0, igst = 0;
    for (final l in lines) {
      taxable += l.taxableValue ?? 0;
      cgst += l.cgst ?? 0;
      sgst += l.sgst ?? 0;
      igst += l.igst ?? 0;
    }
    final totalGst = cgst + sgst + igst;
    if (totalGst <= 0) return const SizedBox.shrink();

    final inter = lines.first.gstSupplyType == 'inter';
    final place = gstStateNames[lines.first.placeOfSupplyCode];

    Widget row(String title, double amount, {bool bold = false}) {
      final style = (bold ? titilliumSemiBold : titilliumRegular).copyWith(
        fontSize: Dimensions.fontSizeSmall,
        color: bold ? Theme.of(context).textTheme.bodyLarge?.color : Theme.of(context).hintColor,
      );
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(title, style: style),
          Text(PriceConverter.convertPrice(context, amount), style: style),
        ]),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(color: Theme.of(context).cardColor),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          '${getTranslated('gst_details', context) ?? 'GST details'} (${getTranslated('inclusive_of_all_taxes', context) ?? 'Inclusive of all taxes'})',
          style: titilliumSemiBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).textTheme.bodyLarge?.color),
        ),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        row(getTranslated('taxable_value', context) ?? 'Taxable value', taxable),
        if (inter)
          row(getTranslated('igst', context) ?? 'IGST', igst)
        else ...[
          row(getTranslated('cgst', context) ?? 'CGST', cgst),
          row(getTranslated('sgst', context) ?? 'SGST', sgst),
        ],
        row(getTranslated('total_gst', context) ?? 'Total GST', totalGst, bold: true),
        if (place != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text('${getTranslated('place_of_supply', context) ?? 'Place of supply'}: $place',
                style: titilliumRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor)),
          ),
      ]),
    );
  }
}
