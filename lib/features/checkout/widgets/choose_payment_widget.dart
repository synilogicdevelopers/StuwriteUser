import 'package:flutter/material.dart';
import 'package:stuwrite_user/common/basewidget/custom_asset_image_widget.dart';
import 'package:stuwrite_user/features/checkout/controllers/checkout_controller.dart';
import 'package:stuwrite_user/localization/language_constrants.dart';
import 'package:stuwrite_user/features/splash/controllers/splash_controller.dart';
import 'package:stuwrite_user/utill/custom_themes.dart';
import 'package:stuwrite_user/utill/dimensions.dart';
import 'package:stuwrite_user/utill/images.dart';
import 'package:stuwrite_user/common/basewidget/custom_image_widget.dart';
import 'package:stuwrite_user/features/checkout/widgets/payment_method_bottom_sheet_widget.dart';
import 'package:provider/provider.dart';

class ChoosePaymentWidget extends StatelessWidget {
  final bool onlyDigital;
  const ChoosePaymentWidget({super.key, required this.onlyDigital});

  @override
  Widget build(BuildContext context) {
    return Consumer<CheckoutController>(
      builder: (context, orderProvider,_) {
        return Consumer<SplashController>(
          builder: (context, configProvider, _) {
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 0),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                boxShadow: [BoxShadow(color: Theme.of(context).hintColor.withValues(alpha:0.2), spreadRadius:3, blurRadius: 3)],
              ),
              child: Column(crossAxisAlignment:CrossAxisAlignment.start, children: [
                SizedBox(height: Dimensions.paddingSizeDefault),

                Padding(
                  padding:  EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
                  child: Row(mainAxisAlignment:MainAxisAlignment.start, crossAxisAlignment:CrossAxisAlignment.center, children: [
                    CustomAssetImageWidget(Images.paymentMethodSelectIcon, height: 15, width: 15,),
                    SizedBox(width: Dimensions.paddingSizeDefault),

                    Expanded(
                      child: Text(
                        '${getTranslated('payment_method', context)}',
                        style: textMedium.copyWith(
                          fontSize: Dimensions.fontSizeLarge,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (c) => PaymentMethodBottomSheetWidget(onlyDigital: onlyDigital),
                      ),
                      child: SizedBox(width: 20, child: Image.asset(Images.edit, scale: 3)),
                    ),
                  ]),
                ),
                const SizedBox(height: Dimensions.paddingSizeDefault),

                if(orderProvider.isCODChecked  ||  orderProvider.isOfflineChecked ||  orderProvider.isWalletChecked || (orderProvider.paymentMethodIndex != -1))
                  SizedBox(height: 1, child: const Divider(thickness: .200)),

                if(orderProvider.isCODChecked  ||  orderProvider.isOfflineChecked ||  orderProvider.isWalletChecked || (orderProvider.paymentMethodIndex != -1))
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      SizedBox(height: Dimensions.paddingSizeDefault),

                      (orderProvider.paymentMethodIndex != -1 && orderProvider.selectedPaymentOption.isNotEmpty)?
                      Row(children: [
                        Icon(orderProvider.selectedPaymentOption == 'upi' ? Icons.account_balance_wallet_outlined : Icons.credit_card,
                            size: 22, color: Theme.of(context).primaryColor),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                          child: Text(
                            orderProvider.selectedPaymentOption == 'upi' ? (getTranslated('upi', context) ?? 'UPI')
                                : orderProvider.selectedPaymentOption == 'credit_card' ? (getTranslated('credit_card', context) ?? 'Credit Card')
                                : (getTranslated('debit_card', context) ?? 'Debit Card'),
                            style: textRegular.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color),
                          ),
                        ),
                      ],) :
                      (orderProvider.paymentMethodIndex != -1)?
                      Row(children: [
                        SizedBox(
                          width: 40,
                          child: CustomImageWidget(
                            image: '${configProvider.configModel?.paymentMethodImagePath}/${configProvider.configModel!.paymentMethods![orderProvider.paymentMethodIndex].additionalDatas!.gatewayImage??''}',
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                          child: Text(
                            configProvider.configModel!.paymentMethods![orderProvider.paymentMethodIndex].additionalDatas!.gatewayTitle??'',
                            style: textRegular.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color),
                          ),
                        ),
                      ],) : orderProvider.isCODChecked?
                      Text(getTranslated('cash_on_delivery', context)??'', style: textRegular.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color)) :orderProvider.isOfflineChecked?
                      Text(getTranslated('offline_payment', context)??'', style: textRegular.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color)) :orderProvider.isWalletChecked?
                      Text(getTranslated('wallet_payment', context)??'', style: textRegular.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color)
                      ) :

                      InkWell(onTap: () => showModalBottomSheet(context: context,
                          isScrollControlled: true, backgroundColor: Colors.transparent,
                          builder: (c) =>   PaymentMethodBottomSheetWidget(onlyDigital: onlyDigital,)),
                          child: Row(children: [
                            Padding(padding: const EdgeInsets.only(right: Dimensions.paddingSizeSmall),
                              child: Icon(Icons.add_circle_outline_outlined, size: 20, color: Theme.of(context).primaryColor),),
                            Text('${getTranslated('add_payment_method', context)}',
                                style: titilliumRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyLarge?.color),
                                maxLines: 3, overflow: TextOverflow.fade)])),

                      SizedBox(height: Dimensions.paddingSizeDefault),
                    ]
                    ),
                  ),
                // : SizedBox(),

              ],
              ),
            );
          }
        );
      }
    );
  }
}
