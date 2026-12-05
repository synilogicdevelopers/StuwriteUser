import 'package:flutter/material.dart';
import 'package:stuwrite_user/features/product_details/controllers/product_details_controller.dart';
import 'package:stuwrite_user/features/review/controllers/review_controller.dart';
import 'package:stuwrite_user/localization/language_constrants.dart';
import 'package:stuwrite_user/theme/controllers/theme_controller.dart';
import 'package:stuwrite_user/utill/custom_themes.dart';
import 'package:stuwrite_user/utill/dimensions.dart';
import 'package:provider/provider.dart';

/// Product detail tab bar: Description | Specification | Seller / Manufacturer / Publisher | Reviews.
/// The seller tab is only shown when [showSellerInfo] is true, reviews only when there are ratings.
class ReviewAndSpecificationSectionWidget extends StatelessWidget {
  final double? averageReview;
  final bool showSellerInfo;
  const ReviewAndSpecificationSectionWidget({
    super.key,
    this.averageReview,
    this.showSellerInfo = false,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductDetailsController>(
      builder: (context, controller, _) {
        final bool dark = Provider.of<ThemeController>(context, listen: false).darkTheme;
        final int selected = controller.selectedDetailTab;

        Widget tab(int index, String label, {bool badge = false}) {
          final bool isSelected = selected == index;
          final Color activeColor = Theme.of(context).primaryColor;
          final Widget content = Column(children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSizeDefault,
                vertical: Dimensions.paddingSizeSmall,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Dimensions.paddingSizeExtraSmall),
                color: isSelected
                    ? (dark ? Theme.of(context).hintColor.withValues(alpha: .25) : activeColor.withValues(alpha: .05))
                    : Colors.transparent,
              ),
              child: Text(label,
                  style: textMedium.copyWith(
                    color: dark ? Theme.of(context).hintColor : (isSelected ? activeColor : Theme.of(context).hintColor),
                  )),
            ),
            if (isSelected) Container(width: 40, height: 2, color: activeColor),
          ]);
          return InkWell(
            onTap: () => controller.selectDetailTab(index),
            child: badge
                ? Stack(clipBehavior: Clip.none, children: [
                    content,
                    Positioned(
                      top: -10,
                      right: -10,
                      child: Consumer<ReviewController>(builder: (context, reviewController, _) {
                        return Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(Dimensions.paddingSizeDefault),
                            color: Theme.of(context).primaryColor,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: Dimensions.paddingSizeExtraSmall,
                              horizontal: Dimensions.paddingSizeSmall,
                            ),
                            child: Text(
                              '${reviewController.reviewList != null ? reviewController.reviewList!.length : 0}',
                              style: textBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.white),
                            ),
                          ),
                        );
                      }),
                    ),
                  ])
                : content,
          );
        }

        final tabs = <Widget>[
          tab(0, '${getTranslated('description', context)}'),
          tab(1, '${getTranslated('specification', context)}'),
          if (showSellerInfo) tab(2, '${getTranslated('seller_manufacturer_publisher', context)}'),
          if ((averageReview ?? 0) > 0) tab(3, '${getTranslated('reviews', context)}', badge: true),
        ];

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < tabs.length; i++) ...[
                  if (i > 0) const SizedBox(width: Dimensions.paddingSizeSmall),
                  tabs[i],
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
