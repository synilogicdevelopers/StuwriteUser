import 'package:flutter/material.dart';
import 'package:stuwrite_user/features/home/widgets/home_ui.dart';
import 'package:stuwrite_user/features/product/domain/models/home_category_product_model.dart';
import 'package:stuwrite_user/helper/responsive_helper.dart';
import 'package:stuwrite_user/utill/dimensions.dart';
import 'package:stuwrite_user/common/basewidget/product_widget.dart';
import 'package:stuwrite_user/common/basewidget/title_row_widget.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:stuwrite_user/helper/route_healper.dart';

class HomeCategoryProductItemWidget extends StatelessWidget {
  final HomeCategoryProduct homeCategoryProduct;
  final int index;
  final bool isHomePage;
  final bool modern; // redesigned default-theme Home
  const HomeCategoryProductItemWidget({super.key, required this.homeCategoryProduct, required this.index, required this.isHomePage, this.modern = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: modern ? Colors.transparent : (index.isEven ? Theme.of(context).cardColor : Theme.of(context).colorScheme.onTertiary),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        if(isHomePage) ...[
          SizedBox(height: modern ? HomeUi.sectionGap : Dimensions.paddingSizeSmall),

          modern ? HomeSectionHeader(
            icon: Icons.category_rounded,
            title: homeCategoryProduct.name ?? '',
            onViewAll: () => RouterHelper.getBrandCategoryRoute(
              action: RouteAction.push, isBrand: false, id: homeCategoryProduct.id, name: homeCategoryProduct.name),
          ) : TitleRowWidget(
            title: homeCategoryProduct.name,
            onTap: () {
              RouterHelper.getBrandCategoryRoute(
                action: RouteAction.push,
                isBrand: false,
                id: homeCategoryProduct.id,
                name: homeCategoryProduct.name,
              );
            },
          ),
          SizedBox(height: modern ? 0 : Dimensions.paddingSizeSmall),

        ],

        ConstrainedBox(constraints: homeCategoryProduct.products!.isNotEmpty ?
        const BoxConstraints(maxHeight: BouncingScrollSimulation.maxSpringTransferVelocity):
        const BoxConstraints(maxHeight: 0),

            child: RepaintBoundary(
              child: MasonryGridView.count(
                  itemCount: (isHomePage && homeCategoryProduct.products!.length > 4) ? 4
                      : homeCategoryProduct.products!.length,
                  padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                  physics: const BouncingScrollPhysics(),
                  crossAxisCount: ResponsiveHelper.isTab(context) ? 3 : 2,
                  shrinkWrap: true,
                  itemBuilder: (BuildContext context, int i) {
                    return InkWell(onTap: () {
                      RouterHelper.getProductDetailsRoute(action: RouteAction.push, productId: homeCategoryProduct.products![i].id! , slug: homeCategoryProduct.products![i].slug!);
                    },
                        child: ProductWidget(productModel: homeCategoryProduct.products![i]));
                  }),
            ),
        ),
        const SizedBox(height: Dimensions.paddingSizeSmall),
      ],
      ),
    );
  }
}