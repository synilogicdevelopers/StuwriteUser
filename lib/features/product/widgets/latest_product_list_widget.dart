import 'package:flutter/material.dart';
import 'package:stuwrite_user/features/home/widgets/home_ui.dart';
import 'package:stuwrite_user/common/basewidget/slider_product_shimmer_widget.dart';
import 'package:stuwrite_user/features/product/controllers/product_controller.dart';
import 'package:stuwrite_user/features/product/domain/models/product_model.dart';
import 'package:stuwrite_user/features/product/enums/product_type.dart';
import 'package:stuwrite_user/features/product/widgets/latest_product/latest_product_widget.dart';
import 'package:stuwrite_user/helper/route_healper.dart';
import 'package:stuwrite_user/localization/language_constrants.dart';
import 'package:stuwrite_user/utill/dimensions.dart';
import 'package:stuwrite_user/common/basewidget/title_row_widget.dart';
import 'package:provider/provider.dart';


class LatestProductListWidget extends StatelessWidget {
  final bool modern; // redesigned default-theme Home
  const LatestProductListWidget({super.key, this.modern = false});

  @override
  Widget build(BuildContext context) {
    return Selector<ProductController, ProductModel?>(
      selector: (ctx, productController)=> productController.latestProductModel,
      builder: (context, latestProductModel, child) {

        final size = MediaQuery.of(context).size;

        return (latestProductModel?.products?.isNotEmpty ?? false)  ? Container(
          padding: EdgeInsets.symmetric(vertical: modern ? 0 : Dimensions.paddingSizeSmall),
          color: modern ? Colors.transparent : Theme.of(context).cardColor,
          child: Column( children: [
            modern ? HomeSectionHeader(
              icon: Icons.auto_awesome_rounded,
              title: getTranslated('latest_products', context) ?? '',
              onViewAll: () => RouterHelper.getViewAllProductScreenRoute(productType: ProductType.latestProduct, action: RouteAction.push),
            ) : TitleRowWidget(
              title: getTranslated('latest_products', context),
              onTap: () => RouterHelper.getViewAllProductScreenRoute(productType: ProductType.latestProduct, action: RouteAction.push),
            ),

            SizedBox(height: modern ? 0 : Dimensions.paddingSizeSmall),



            SizedBox(
              // modern: sized from the content (rows of ~124dp) so the gap below is identical on every screen height
              height: modern
                ? ((latestProductModel?.products?.length ?? 0) > 5 ? 2 * 124.0 + 5 : 124.0)
                : ((latestProductModel?.products?.length ?? 0) > 5 ? size.height * 0.35 : size.height * 0.16),
              child: GridView.builder(
                clipBehavior: Clip.none,
                itemCount: latestProductModel?.products?.length,
                scrollDirection: Axis.horizontal,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: (latestProductModel?.products?.length ?? 0) > 5 ? 2 : 1,
                  crossAxisSpacing: Dimensions.paddingSizeExtraSmall,
                  mainAxisSpacing: Dimensions.paddingSizeExtraSmall,
                  childAspectRatio: 0.40,
                ),
                itemBuilder: (context, index) {

                  final int crossAxisCount = (latestProductModel?.products?.length ?? 0) > 5 ? 2 : 1;

                  final columnIndex = index ~/ crossAxisCount;

                  final lastColumnIndex = ((latestProductModel?.products?.length ?? 0) - 1) ~/ crossAxisCount;

                  final isLastColumn = columnIndex == lastColumnIndex;

                  return SizedBox(
                    height: 100,
                    child: Padding(
                      padding: EdgeInsets.only(right: isLastColumn ? Dimensions.paddingSizeDefault : 0),
                      child: LatestProductWidget(productModel: latestProductModel!.products![index],)
                    ),
                  );
                },
              ),
            ),
          ]),
        ) : latestProductModel == null ? const SliderProductShimmerWidget() : const SizedBox();
      },
    );
  }
}
