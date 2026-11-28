import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:stuwrite_user/common/basewidget/product_widget.dart';
import 'package:stuwrite_user/common/basewidget/slider_product_shimmer_widget.dart';
import 'package:stuwrite_user/common/basewidget/title_row_widget.dart';
import 'package:stuwrite_user/features/product/controllers/product_controller.dart';
import 'package:stuwrite_user/features/product/domain/models/product_model.dart';
import 'package:stuwrite_user/features/product/enums/product_type.dart';
import 'package:stuwrite_user/helper/responsive_helper.dart';
import 'package:stuwrite_user/helper/route_healper.dart';
import 'package:stuwrite_user/localization/language_constrants.dart';
import 'package:stuwrite_user/utill/dimensions.dart';
import 'package:provider/provider.dart';

class FeaturedProductWidget extends StatelessWidget {
  const FeaturedProductWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveHelper.isTab(context);

    final viewportFraction = isTablet ? 0.4 : 0.6;

    return Selector<ProductController, ProductModel?>(
      selector: (ctx, productController)=> productController.featuredProductModel,
        builder: (context, featuredProductModel, _) {
      return (featuredProductModel?.products?.isNotEmpty ?? false)  ? Container(
        margin: const EdgeInsets.fromLTRB(Dimensions.paddingSizeSmall, 0, Dimensions.paddingSizeSmall, Dimensions.paddingSizeSmall),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(Dimensions.paddingSizeDefault),
          boxShadow: [BoxShadow(color: Theme.of(context).hintColor.withValues(alpha: .12), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 0,
              vertical: Dimensions.paddingSizeExtraSmall,
            ),
            child: TitleRowWidget(
              title: getTranslated('featured_products', context),
              onTap: () => RouterHelper.getViewAllProductScreenRoute(productType: ProductType.featuredProduct, action: RouteAction.push),
            ),
          ),

          SizedBox(
            height: ResponsiveHelper.isTab(context)? MediaQuery.of(context).size.width * .58 : 295,
            child: CarouselSlider.builder(
              options: CarouselOptions(
                viewportFraction: viewportFraction,
                // autoPlay: true,
                pauseAutoPlayOnTouch: true,
                pauseAutoPlayOnManualNavigate: true,
                enlargeFactor: 0.3,
                enlargeCenterPage: true,
                pauseAutoPlayInFiniteScroll: true,
                disableCenter: true,
              ),
              itemCount: featuredProductModel?.products?.length ?? 0,
              itemBuilder: (context, index, next) {
                return ProductWidget(productModel: featuredProductModel!.products![index], productNameLine: 1, margin: 0,);
              },
            ),
          ),

          SizedBox(height: Dimensions.paddingSizeExtraSmall)
        ]),
      ) : featuredProductModel == null ? const SliderProductShimmerWidget() : const SizedBox();
    });
  }
}
