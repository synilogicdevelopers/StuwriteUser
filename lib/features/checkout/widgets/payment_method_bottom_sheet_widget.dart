
import 'package:flutter/material.dart';
import 'package:stuwrite_user/common/basewidget/no_internet_screen_widget.dart';
import 'package:stuwrite_user/features/checkout/controllers/checkout_controller.dart';
import 'package:stuwrite_user/features/checkout/widgets/change_amount_widget.dart';
import 'package:stuwrite_user/features/offline_payment/domain/models/offline_payment_model.dart';
import 'package:stuwrite_user/features/splash/domain/models/config_model.dart';
import 'package:stuwrite_user/localization/language_constrants.dart';
import 'package:stuwrite_user/features/auth/controllers/auth_controller.dart';
import 'package:stuwrite_user/localization/controllers/localization_controller.dart';
import 'package:stuwrite_user/features/splash/controllers/splash_controller.dart';
import 'package:stuwrite_user/main.dart';
import 'package:stuwrite_user/utill/custom_themes.dart';
import 'package:stuwrite_user/utill/dimensions.dart';
import 'package:stuwrite_user/utill/images.dart';
import 'package:stuwrite_user/common/basewidget/custom_button_widget.dart';
import 'package:stuwrite_user/features/checkout/widgets/custom_check_box_widget.dart';
import 'package:stuwrite_user/features/checkout/widgets/payment_option_tile_widget.dart';
import 'package:provider/provider.dart';

class PaymentMethodBottomSheetWidget extends StatefulWidget {
  final bool onlyDigital;
  const PaymentMethodBottomSheetWidget({super.key, required this.onlyDigital,});
  @override
  PaymentMethodBottomSheetWidgetState createState() => PaymentMethodBottomSheetWidgetState();
}
class PaymentMethodBottomSheetWidgetState extends State<PaymentMethodBottomSheetWidget> {
  final TextEditingController changeAmountTextController = TextEditingController();
  final ConfigModel? configModel = Provider.of<SplashController>(Get.context!, listen: false).configModel;
  CheckoutController checkoutController = Provider.of<CheckoutController>(Get.context!, listen: false);

  @override
  void initState() {
    changeAmountTextController.text = '${Provider.of<CheckoutController>(context, listen: false).cashChangesAmount ?? ''}';
    if((configModel?.cashOnDelivery ?? false) && !widget.onlyDigital && !checkoutController.isCODChecked) {
      checkoutController.setOfflineChecked('cod', notify: false);
    }
    super.initState();
  }


  @override
  Widget build(BuildContext context) {

    final ConfigModel? configModel = Provider.of<SplashController>(context, listen: false).configModel;
    final bool isLtr = Provider.of<LocalizationController>(context, listen: false).isLtr;
    final List<Widget> onlineEntries = _onlinePaymentEntries(context);

    return Consumer<CheckoutController>(
      builder: (context, checkoutController, _) {
        return PopScope(
          onPopInvokedWithResult: (_, __){
            if(checkoutController.isCODChecked) {
              checkoutController.onChangeCashChangesAmount(double.tryParse(changeAmountTextController.text));
            }else {
              checkoutController.onChangeCashChangesAmount(null);

            }
          },
          child: Container(constraints : BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7,
              minHeight: MediaQuery.of(context).size.height * 0.5 ),
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            decoration: BoxDecoration(color: Theme.of(context).highlightColor,
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20))),
            child: Column(mainAxisSize: MainAxisSize.min,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const SizedBox(height: Dimensions.paddingSizeSmall),
                      Padding(padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
                        child: Center(child: Container(width: 35,height: 4,decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(Dimensions.paddingSizeDefault),
                          color: Theme.of(context).hintColor.withValues(alpha:.5))))),

                      Padding(padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

                          Text(
                            getTranslated('choose_payment_method', context)??'',
                            style: titilliumSemiBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).textTheme.bodyLarge?.color),
                          ),

                          Expanded(child: Padding(padding: const EdgeInsets.only(left: Dimensions.paddingSizeExtraSmall),
                            child: Text(
                              '${getTranslated('click_one_of_the_option_below', context)}',
                              style: textRegular.copyWith(color: Theme.of(context).hintColor, fontSize: Dimensions.fontSizeSmall),
                            ),
                          )),
                        ]),
                      ),


                        _isPaymentMethodsAvailable(Get.context!, checkoutController.offlinePaymentModel?.offlineMethods) ?
                        Column(crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min, children: [

                            Row(children: [
                              if((configModel?.cashOnDelivery ?? false) && !widget.onlyDigital) Expanded(child: CustomButton(
                                isBorder: true,
                                leftIcon: Images.cod,
                                backgroundColor: checkoutController.isCODChecked? Theme.of(context).primaryColor : Theme.of(context).cardColor,
                                textColor:  checkoutController.isCODChecked? Colors.white : Theme.of(context).textTheme.bodyLarge?.color,
                                fontSize: Dimensions.fontSizeSmall,
                                onTap: () => checkoutController.setOfflineChecked('cod'),
                                buttonText: '${getTranslated('cash_on_delivery', context)}',
                              )),
                              const SizedBox(width: Dimensions.paddingSizeDefault),

                              if(configModel?.walletStatus == 1 && Provider.of<AuthController>(context, listen: false).isLoggedIn())
                                Expanded(child: CustomButton(
                                  onTap: () => checkoutController.setOfflineChecked('wallet'),
                                  isBorder: true,
                                  leftIcon: Images.payWallet,
                                  backgroundColor: checkoutController.isWalletChecked ? Theme.of(context).primaryColor : Theme.of(context).cardColor,
                                  textColor:  checkoutController.isWalletChecked? Colors.white : Theme.of(context).textTheme.bodyLarge?.color,
                                  fontSize: Dimensions.fontSizeSmall,
                                  buttonText: '${getTranslated('pay_via_wallet', context)}',
                                )),
                            ]),


                            ///change amount
                            ChangeAmountWidget(changeAmountTextController: changeAmountTextController),


                            if((configModel?.digitalPayment ?? false) && onlineEntries.isNotEmpty && !checkoutController.isCODChecked)
                              SizedBox(height: Dimensions.paddingSizeSmall),


                            if((configModel?.digitalPayment ?? false) && onlineEntries.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                border: Border.all(width: 1, color: Theme.of(context).hintColor.withValues(alpha: .125),
                                ),
                                borderRadius: BorderRadius.circular(Dimensions.paddingSizeExtraSmall),
                              ),

                              child: Column(
                                children: [
                                  if((configModel?.digitalPayment ?? false) && onlineEntries.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall, top: Dimensions.paddingSizeDefault),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('${getTranslated('pay_via_online', context)}', style: titilliumBold.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color)),
                                        ],
                                      ),
                                    ),

                                  if((configModel?.digitalPayment ?? false) && onlineEntries.isNotEmpty)
                                    Column(children: [
                                      for (int i = 0; i < onlineEntries.length; i++) ...[
                                        if (i > 0) SizedBox(height: Dimensions.paddingSizeSmall),
                                        onlineEntries[i],
                                      ],
                                    ]),
                                ],
                              ),
                            ),

                            if((configModel?.digitalPayment ?? false) && onlineEntries.isNotEmpty)
                            SizedBox(height: Dimensions.paddingSizeSmall),



                            if(configModel?.offlinePayment != null && (checkoutController.offlinePaymentModel?.offlineMethods?.isNotEmpty ?? false))
                              Container(
                                  decoration: BoxDecoration(
                                    color: checkoutController.isOfflineChecked?Theme.of(context).primaryColor.withValues(alpha:.15): null,
                                    borderRadius: BorderRadius.circular(Dimensions.paddingSizeSmall),
                                  ),
                                  child: Column(children: [

                                    InkWell(
                                      onTap: () {
                                        if(checkoutController.offlinePaymentModel?.offlineMethods != null &&
                                            checkoutController.offlinePaymentModel!.offlineMethods!.isNotEmpty){
                                          checkoutController.setOfflineChecked('offline');
                                        }
                                      },
                                      child: Padding(padding: const EdgeInsets.all(8.0), child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(Dimensions.paddingSizeExtraSmall)),
                                        child: Row(children: [
                                          Theme(
                                            data: Theme.of(context).copyWith(unselectedWidgetColor: Theme.of(context).primaryColor.withValues(alpha:.25)),
                                            child: Checkbox(
                                              visualDensity: VisualDensity.compact,
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.paddingSizeExtraLarge)),
                                              checkColor: Colors.white,
                                              value: checkoutController.isOfflineChecked, activeColor: Colors.green,
                                              onChanged: (bool? isChecked){
                                                if(checkoutController.offlinePaymentModel?.offlineMethods?.isNotEmpty ?? false){
                                                  checkoutController.setOfflineChecked('offline');
                                                }},
                                            ),
                                          ),

                                          Text('${getTranslated('pay_offline', context)}', style: textBold.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color)),
                                        ]),
                                      )),
                                    ),


                                    if((checkoutController.offlinePaymentModel?.offlineMethods?.isNotEmpty ?? false) && checkoutController.isOfflineChecked)
                                      Padding(
                                        padding: EdgeInsets.only(
                                          left: isLtr ? Dimensions.paddingSizeDefault : 0,
                                          bottom: Dimensions.paddingSizeDefault,
                                          right: isLtr ? 0 : Dimensions.paddingSizeDefault,
                                          top: Dimensions.paddingSizeSmall,
                                        ),
                                        child: SizedBox(height: 40, child: ListView.builder(
                                          padding: EdgeInsets.zero,
                                          shrinkWrap: true,
                                          scrollDirection: Axis.horizontal,
                                          itemCount: checkoutController.offlinePaymentModel!.offlineMethods!.length,
                                          itemBuilder: (context, index){
                                            return InkWell(
                                              onTap: (){
                                                if(checkoutController.offlinePaymentModel?.offlineMethods?.isNotEmpty ?? false) {
                                                  checkoutController.setOfflinePaymentMethodSelectedIndex(index);
                                                }
                                              },
                                              child: Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall),
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    color: Theme.of(context).cardColor,
                                                    borderRadius: BorderRadius.circular(Dimensions.paddingSizeExtraSmall),
                                                    border: checkoutController.offlineMethodSelectedIndex == index
                                                        ? Border.all(color: Theme.of(context).primaryColor, width: 1)
                                                        : Border.all(color: Theme.of(context).primaryColor.withValues(alpha:.5), width: .25),
                                                  ),
                                                  child: Padding(
                                                    padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
                                                    child: Center(child: Text(checkoutController.offlinePaymentModel?.offlineMethods?[index].methodName ??'')),
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        )),
                                      ),
                                  ])),


                          ],
                        ) : const NoInternetOrDataScreenWidget(isNoInternet: false, message: 'no_payment_method_available_right_now',),

                    ]),
                  ),
                ),

                CustomButton(
                  buttonText: '${getTranslated('save', context)}',
                  onTap: () {
                    Navigator.of(context).pop();
                    if((configModel?.cashOnDelivery ?? false) && !widget.onlyDigital) {
                      checkoutController.updatePaymentSelection();
                    }
                  },
                ),

              ],
            ),
          ),
        );
      }
    );
  }
}



bool _isPaymentMethodsAvailable(BuildContext context, List<OfflineMethods>? offlineMethods){
  final ConfigModel? configModel = Provider.of<SplashController>(context, listen: false).configModel;

  bool isCashOnDeliveryOn = configModel?.cashOnDelivery ?? false;
  bool isWalletOn = configModel?.walletStatus == 1 && Provider.of<AuthController>(context, listen: false).isLoggedIn();
  bool isOnlinePaymentMethodsOn = _onlinePaymentEntries(context).isNotEmpty;
  bool isOfflinePaymentMethodsOn = offlineMethods?.isNotEmpty ?? false;

  return isCashOnDeliveryOn || isWalletOn || isOnlinePaymentMethodsOn || isOfflinePaymentMethodsOn;
}



/// Online payment rows. The Razorpay gateway is shown as separate UPI / Credit Card / Debit Card
/// options (each controlled by its own admin toggle); every other gateway is listed as before.
List<Widget> _onlinePaymentEntries(BuildContext context) {
  final ConfigModel? configModel = Provider.of<SplashController>(context, listen: false).configModel;
  final List<Widget> entries = [];
  final methods = configModel?.paymentMethods ?? [];
  for (int i = 0; i < methods.length; i++) {
    final method = methods[i];
    if (method.keyName == 'razor_pay') {
      if (configModel?.upiPayment ?? true) {
        entries.add(PaymentOptionTileWidget(gatewayIndex: i, gatewayName: method.keyName!, option: 'upi',
            title: getTranslated('upi', context) ?? 'UPI',
            subtitle: getTranslated('upi_apps_subtitle', context) ?? 'Google Pay, PhonePe, Paytm and any UPI app'));
      }
      if (configModel?.creditCardPayment ?? true) {
        entries.add(PaymentOptionTileWidget(gatewayIndex: i, gatewayName: method.keyName!, option: 'credit_card',
            title: getTranslated('credit_card', context) ?? 'Credit Card',
            subtitle: getTranslated('card_networks_subtitle', context) ?? 'Visa, Mastercard, RuPay and more'));
      }
      if (configModel?.debitCardPayment ?? true) {
        entries.add(PaymentOptionTileWidget(gatewayIndex: i, gatewayName: method.keyName!, option: 'debit_card',
            title: getTranslated('debit_card', context) ?? 'Debit Card',
            subtitle: getTranslated('card_networks_subtitle', context) ?? 'Visa, Mastercard, RuPay and more'));
      }
    } else {
      entries.add(CustomCheckBoxWidget(index: i,
        padding: 0,
        icon: '${configModel?.paymentMethodImagePath}/${method.additionalDatas?.gatewayImage ?? ''}',
        name: method.keyName!,
        title: method.additionalDatas?.gatewayTitle ?? '',
      ));
    }
  }
  return entries;
}
