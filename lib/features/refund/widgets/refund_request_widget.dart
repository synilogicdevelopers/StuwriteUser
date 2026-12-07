import 'package:flutter/material.dart';
import 'package:stuwrite_user/common/basewidget/custom_app_bar_widget.dart';
import 'package:stuwrite_user/common/basewidget/custom_button_widget.dart';
import 'package:stuwrite_user/common/basewidget/custom_textfield_widget.dart';
import 'package:stuwrite_user/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:stuwrite_user/features/refund/controllers/refund_controller.dart';
import 'package:stuwrite_user/features/refund/widgets/refund_image_selection_widget.dart';
import 'package:stuwrite_user/helper/price_converter.dart';
import 'package:stuwrite_user/localization/language_constrants.dart';
import 'package:stuwrite_user/theme/controllers/theme_controller.dart';
import 'package:stuwrite_user/utill/custom_themes.dart';
import 'package:stuwrite_user/utill/dimensions.dart';
import 'package:provider/provider.dart';

import '../../product/domain/models/product_model.dart';

class RefundRequestWidget extends StatefulWidget {
  final Product? product;
  final int orderDetailsId;
  final String orderId;
  const RefundRequestWidget({super.key, this.product, required this.orderDetailsId, required this.orderId});

  @override
  State<RefundRequestWidget> createState() => _RefundRequestWidgetState();
}

class _RefundRequestWidgetState extends State<RefundRequestWidget> {

  final TextEditingController _refundReasonController = TextEditingController();
  String _refundType = 'refund'; // refund | replacement | exchange

  @override
  void dispose() {
    super.dispose();

    _refundReasonController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: getTranslated('refund_request', context)),
      body: SingleChildScrollView(
        child: Consumer<RefundController>(
            builder: (context, refundController, _) {
              return Column(children: [
                (refundController.refundInfoModel != null && refundController.refundInfoModel!.refund != null)?
                Padding(padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                      decoration: BoxDecoration(color: Theme.of(context).cardColor,
                          boxShadow: Provider.of<ThemeController>(context, listen: false).darkTheme ? null :
                          [BoxShadow(color: Colors.grey.withValues(alpha:.2), spreadRadius: 1,
                              blurRadius: 7, offset: const Offset(0, 1))],
                          borderRadius: BorderRadius.circular(Dimensions.paddingSizeExtraSmall)),
                      child: Column(children: [

                        TitleWithAmountRow(title: getTranslated('total_price', context)!,
                            amount: PriceConverter.convertPrice(context,
                                refundController.refundInfoModel!.refund!.productPrice!*refundController.refundInfoModel!.refund!.quntity!)),

                        Padding(padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
                            child: TitleWithAmountRow(title: getTranslated('product_discount', context)!,
                                amount: '-${PriceConverter.convertPrice(context, refundController.refundInfoModel!.refund!.productTotalDiscount)}')),

                        // GST is stored in the order line's GST columns (the old tax column stays 0), so show
                        // the included GST when the server sends it; otherwise the old tax value.
                        (refundController.refundInfoModel!.refund!.gstIncluded ?? 0) > 0
                            ? TitleWithAmountRow(title: getTranslated('tax_included', context) ?? 'Tax (included)',
                                amount: PriceConverter.convertPrice(context, refundController.refundInfoModel!.refund!.gstIncluded))
                            : TitleWithAmountRow(title: getTranslated('tax', context)!,
                                amount: PriceConverter.convertPrice(context, refundController.refundInfoModel!.refund!.productTotalTax)),

                        Padding(padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
                            child: TitleWithAmountRow(title: getTranslated('sub_total', context)!,
                                amount: PriceConverter.convertPrice(context, refundController.refundInfoModel!.refund!.subtotal))),

                        TitleWithAmountRow(title: getTranslated('coupon_discount', context)!,
                            amount: PriceConverter.convertPrice(context, refundController.refundInfoModel!.refund!.couponDiscount)),

                        if((refundController.refundInfoModel?.refund?.referralDiscount ?? 0) > 0) ...[
                          const SizedBox(height: Dimensions.paddingSizeSmall),

                          TitleWithAmountRow(
                            title: getTranslated('referral_discount', context)!,
                            amount: '-${PriceConverter.convertPrice(context, refundController.refundInfoModel!.refund!.referralDiscount)}',
                          ),
                        ],


                        Padding(padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
                            child: Divider(color: Theme.of(context).primaryColor.withValues(alpha:0.125), height: 2)),

                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text(getTranslated('total_refund_amount', context)!, style: robotoBold.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color) ),
                          Text(PriceConverter.convertPrice(context, refundController.refundInfoModel!.refund!.refundAmount),
                              style: robotoBold)])]))]),
                ): const SizedBox(),


                const SizedBox(height: Dimensions.paddingSizeDefault),


                // Books only: the client's return policy note about the page seal.
                if (refundController.refundInfoModel?.refund?.isBook ?? false)
                  Padding(padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeSmall, 0, Dimensions.paddingSizeSmall, Dimensions.paddingSizeSmall),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                      decoration: BoxDecoration(color: const Color(0xFFFFF8E6), borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFF2C46D))),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Icon(Icons.info_outline, size: 18, color: Color(0xFFB7791F)),
                        const SizedBox(width: Dimensions.paddingSizeSmall),
                        Expanded(child: Text(getTranslated('book_return_tagline', context) ??
                            'Return Is Not Acceptable After Remove The Seal Of The Pages Of Books Only Not The Cover And Index Of The Books',
                            style: textRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: const Color(0xFF7A5A12)))),
                      ]),
                    ),
                  ),

                // What the customer wants: Refund / Replacement / Exchange, as three equal options in one row.
                Padding(padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeSmall, Dimensions.paddingSizeSmall, Dimensions.paddingSizeSmall, 0),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(getTranslated('refund_type', context) ?? 'Refund type',
                        style: textMedium.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color)),
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                    Row(children: [
                      for (final type in const ['refund', 'replacement', 'exchange']) ...[
                        if (type != 'refund') const SizedBox(width: Dimensions.paddingSizeSmall),
                        Expanded(child: _RefundTypeOption(
                          label: getTranslated('refund_type_$type', context) ?? type,
                          selected: _refundType == type,
                          onTap: () => setState(() => _refundType = type),
                        )),
                      ],
                    ]),
                  ]),
                ),

                // Reason for the request: one labelled text box with a hint (there is no reason dropdown).
                Padding(padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeSmall, Dimensions.paddingSizeDefault, Dimensions.paddingSizeSmall, 0),
                    child: SizedBox(width: double.infinity, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(getTranslated('reason_for_request', context) ?? 'Reason for request',
                          style: textMedium.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color)),
                      const SizedBox(height: 2),
                      // Always-visible hint (the shared text field only shows its hint once focused).
                      Text(getTranslated('refund_reason_hint', context) ?? 'Tell us what went wrong with this item',
                          style: textRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor)),
                    ]))),

                Padding(padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                    child: CustomTextFieldWidget(maxLines: 4,
                        hintText: getTranslated('refund_reason_hint', context) ?? 'Tell us what went wrong with this item',
                        controller: _refundReasonController, inputAction: TextInputAction.done)
                ),


                const RefundImageSelectionWidget(),

                refundController.isLoading? const Center(child: CircularProgressIndicator()) :
                Padding(padding: const EdgeInsets.all(Dimensions.paddingSizeSmall), child: CustomButton(
                  buttonText: getTranslated('send_request', context),
                  onTap: () {String reason  = _refundReasonController.text.trim().toString();
                  if(reason.isEmpty) {
                    showCustomSnackBarWidget(getTranslated('reason_required', context)??'',  context,  snackBarType: SnackBarType.warning);
                  }else {
                    refundController.refundRequest(widget.orderId, widget.orderDetailsId, refundController.refundInfoModel!.refund!.refundAmount,reason, refundType: _refundType);
                  }
                  },
                )),
              ]);
            }
        ),
      ),
    );
  }
}


class TitleWithAmountRow extends StatelessWidget {
  final String title;
  final String amount;
  const TitleWithAmountRow({
    super.key, required this.title, required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(title, style: textRegular.copyWith(color: Theme.of(context).hintColor)),
      Text(amount, style: textRegular.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color)),
    ],
    );
  }
}


/// One of the three refund-type options: solid primary with white text when selected,
/// outlined when not. Equal widths so the row never wraps.
class _RefundTypeOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _RefundTypeOption({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final Color primary = Theme.of(context).primaryColor;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? primary : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? primary : primary.withValues(alpha: .35)),
        ),
        child: FittedBox(fit: BoxFit.scaleDown, child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(label, maxLines: 1, style: textMedium.copyWith(
              color: selected ? Colors.white : primary, fontSize: Dimensions.fontSizeDefault)),
        )),
      ),
    );
  }
}
