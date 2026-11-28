import 'package:flutter/material.dart';
import 'package:stuwrite_user/features/home/widgets/home_ui.dart';
import 'package:stuwrite_user/features/product/controllers/product_controller.dart';
import 'package:stuwrite_user/features/product/enums/product_type.dart';
import 'package:stuwrite_user/localization/language_constrants.dart';
import 'package:stuwrite_user/utill/custom_themes.dart';
import 'package:stuwrite_user/utill/dimensions.dart';
import 'package:stuwrite_user/utill/images.dart';
import 'package:provider/provider.dart';

class ProductPopupFilterWidget extends StatelessWidget {
  final bool modern; // redesigned default-theme Home
  const ProductPopupFilterWidget({super.key, this.modern = false});

  @override
  Widget build(BuildContext context) {
    return Selector<ProductController, ProductType>(
        selector: (_, productController)=> productController.productType,
        builder: (ctx, productType, _) {
          return Padding(
            padding: modern ? const EdgeInsets.symmetric(horizontal: 16, vertical: 4) : const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeSmall),
            child: Row(children: [
              if(modern) ...[
                Icon(Icons.bolt_rounded, color: HomeUi.accent(context), size: 28),
                const SizedBox(width: 8),
                Expanded(child: Text(_getFilterTypeTitle(productType, context), maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: robotoBold.copyWith(fontSize: 20, color: Theme.of(context).textTheme.bodyLarge?.color))),
              ] else
              Expanded(child: Text(_getFilterTypeTitle(productType, context), style: titleHeader.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color ))),

              PopupMenuButton<ProductType>(
                padding: EdgeInsets.zero,
                offset: const Offset(0, 40),
                itemBuilder: (context) {
                  return [
                    PopupMenuItem(
                      padding: EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                      value: ProductType.newArrival,
                      child: Text(getTranslated('new_arrival',context)!, style: textRegular.copyWith(
                        color: productType == ProductType.newArrival
                            ? Theme.of(context).primaryColor
                            :  Theme.of(context).textTheme.bodyLarge?.color,
                          fontWeight: productType == ProductType.newArrival ? FontWeight.w500 : FontWeight.w300
                      )),
                    ),

                    PopupMenuDivider(
                      height: 1,
                      thickness: 1,
                      color: Theme.of(context).hintColor.withValues(alpha: 0.30),
                    ),

                    PopupMenuItem(
                      value: ProductType.topProduct,
                      child: Text(getTranslated('top_product',context)!, style: textRegular.copyWith(
                        color: productType == ProductType.topProduct
                          ? Theme.of(context).primaryColor
                          :  Theme.of(context).textTheme.bodyLarge?.color,
                        fontWeight: productType == ProductType.topProduct ? FontWeight.w500 : FontWeight.w300
                      )),
                    ),

                    PopupMenuDivider(
                      height: 1,
                      thickness: 1,
                      color: Theme.of(context).hintColor.withValues(alpha: 0.30),
                    ),

                    PopupMenuItem(
                      value: ProductType.bestSelling,
                      child: Text(getTranslated('best_selling',context)!, style: textRegular.copyWith(
                        color: productType == ProductType.bestSelling
                            ? Theme.of(context).primaryColor
                            :  Theme.of(context).textTheme.bodyLarge?.color,
                          fontWeight: productType == ProductType.bestSelling ? FontWeight.w500 : FontWeight.w300
                      )),
                    ),

                    PopupMenuDivider(
                      height: 1,
                      thickness: 1,
                      color: Theme.of(context).hintColor.withValues(alpha: 0.30),
                    ),

                    PopupMenuItem(
                      value: ProductType.discountedProduct,
                      child: Text(getTranslated('discounted_product',context)!, style: textRegular.copyWith(
                        color: productType == ProductType.discountedProduct
                          ? Theme.of(context).primaryColor
                          : Theme.of(context).textTheme.bodyLarge?.color,
                        fontWeight: productType == ProductType.discountedProduct ? FontWeight.w500 : FontWeight.w300
                      )),
                    ),
                  ];
                },
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.paddingSizeSmall)),
                color: Theme.of(context).cardColor,
                onSelected: (ProductType value) {
                  Provider.of<ProductController>(context, listen: false).onChangeSelectedProductType(value);

                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                    border: Border.all(color: Theme.of(context).hintColor.withValues(alpha: 0.45) )
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall, vertical:Dimensions.paddingSizeExtraSmall),
                  child: Image.asset(Images.dropdown, scale: 4, color: Theme.of(context).textTheme.titleLarge?.color),
                ),
              ),
            ]),
          );
        });
  }


  String _getFilterTypeTitle(ProductType type, BuildContext context) {
    switch (type) {
      case ProductType.newArrival:
        return getTranslated('new_arrival',context)!;
      case ProductType.topProduct:
        return getTranslated('top_product',context)!;
      case ProductType.bestSelling:
        return getTranslated('best_selling',context)!;
      case ProductType.discountedProduct:
        return getTranslated('discounted_product',context)!;

      default: return getTranslated('new_arrival',context)!;

    }
  }


}
