import 'package:flutter/material.dart';
import 'package:stuwrite_user/features/cart/domain/models/cart_model.dart';
import 'package:stuwrite_user/helper/route_healper.dart';
import 'package:stuwrite_user/localization/language_constrants.dart';
import 'package:stuwrite_user/utill/custom_themes.dart';
import 'package:stuwrite_user/utill/dimensions.dart';

/// Star rating (+ review count) of a cart / checkout item and a "View details" link that opens
/// the seller, brand / manufacturer, publisher and author details that are available for it.
class CartItemRatingInfo extends StatelessWidget {
  final CartModel? cartModel;
  const CartItemRatingInfo({super.key, required this.cartModel});

  @override
  Widget build(BuildContext context) {
    final info = cartModel?.productInfo;
    if (cartModel == null || info == null) return const SizedBox.shrink();

    final double rating = info.averageReview;
    final int count = info.reviewsCount;

    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 2),
      child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 6, children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          for (int i = 1; i <= 5; i++)
            Icon(
              i <= rating.floor() ? Icons.star_rounded
                  : (i == rating.floor() + 1 && (rating - rating.floor()) >= 0.5) ? Icons.star_half_rounded
                  : Icons.star_outline_rounded,
              size: 15, color: Colors.orange,
            ),
          const SizedBox(width: 3),
          Text(
            count > 0
                ? '${rating.toStringAsFixed(1)} ($count)'
                : (getTranslated('no_reviews_yet', context) ?? 'No reviews yet'),
            style: textRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor),
          ),
        ]),
        InkWell(
          onTap: () => _showDetails(context),
          child: Text(
            getTranslated('view_details', context) ?? 'View details',
            style: textMedium.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: Theme.of(context).primaryColor,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ]),
    );
  }

  void _showDetails(BuildContext context) {
    final info = cartModel!.productInfo!;
    final rows = <MapEntry<String, String>>[
      MapEntry(getTranslated('seller', context) ?? 'Seller', cartModel?.sellerShopName ?? '-'),
      if ((info.brandName ?? '').isNotEmpty)
        MapEntry(getTranslated('brand_manufacturer', context) ?? 'Brand / Manufacturer', info.brandName!),
      if (info.publishingHouseNames.isNotEmpty)
        MapEntry(getTranslated('publishing_house', context) ?? 'Publishing House', info.publishingHouseNames.join(', ')),
      if (info.authorNames.isNotEmpty)
        MapEntry(getTranslated('author', context) ?? 'Author', info.authorNames.join(', ')),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        decoration: BoxDecoration(
          color: Theme.of(sheetContext).cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(Dimensions.paddingSizeDefault)),
        ),
        child: SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(cartModel?.name ?? '', maxLines: 2, overflow: TextOverflow.ellipsis,
                style: textBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Text(getTranslated('seller_details', context) ?? 'Seller details',
                style: textMedium.copyWith(color: Theme.of(sheetContext).hintColor)),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
            for (final row in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(width: 130, child: Text('${row.key}:', style: textRegular.copyWith(color: Theme.of(sheetContext).hintColor))),
                  Expanded(child: Text(row.value, style: textRegular)),
                ]),
              ),
            const SizedBox(height: Dimensions.paddingSizeDefault),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  RouterHelper.getProductDetailsRoute(action: RouteAction.push, productId: cartModel?.productId, slug: cartModel?.slug);
                },
                child: Text(getTranslated('view_product_page', context) ?? 'View product page'),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
