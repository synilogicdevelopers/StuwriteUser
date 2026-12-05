import 'package:flutter/material.dart';
import 'package:stuwrite_user/localization/language_constrants.dart';
import 'package:stuwrite_user/utill/custom_themes.dart';
import 'package:stuwrite_user/utill/dimensions.dart';

/// Two column key / value table used by the Specification tab and the seller tab.
class ProductSpecTableWidget extends StatelessWidget {
  final List<MapEntry<String, String>> rows;
  final bool showEmptyMessage;
  const ProductSpecTableWidget({super.key, required this.rows, this.showEmptyMessage = false});

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      if (!showEmptyMessage) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeExtraLarge),
        child: Center(
          child: Text(getTranslated('no_specification_provided', context) ?? 'No specification provided',
              style: textRegular.copyWith(color: Theme.of(context).hintColor)),
        ),
      );
    }
    final Color line = Theme.of(context).hintColor.withValues(alpha: .25);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border.all(color: line),
        borderRadius: BorderRadius.circular(Dimensions.paddingSizeExtraSmall),
      ),
      child: Column(children: [
        for (int i = 0; i < rows.length; i++)
          Container(
            decoration: BoxDecoration(border: i == 0 ? null : Border(top: BorderSide(color: line))),
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeSmall),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(flex: 4, child: Text(rows[i].key, style: textBold.copyWith(fontSize: Dimensions.fontSizeDefault))),
              const SizedBox(width: Dimensions.paddingSizeSmall),
              Expanded(flex: 6, child: Text(rows[i].value, style: textRegular.copyWith(fontSize: Dimensions.fontSizeDefault))),
            ]),
          ),
      ]),
    );
  }
}
