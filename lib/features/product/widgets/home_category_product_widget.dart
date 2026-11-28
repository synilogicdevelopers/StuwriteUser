import 'package:flutter/material.dart';
import 'package:stuwrite_user/features/product/controllers/product_controller.dart';
import 'package:stuwrite_user/features/product/widgets/home_category_item_widget.dart';
import 'package:provider/provider.dart';

class HomeCategoryProductWidget extends StatelessWidget {
  final bool isHomePage;
  final bool modern; // redesigned default-theme Home
  const HomeCategoryProductWidget({super.key, required this.isHomePage, this.modern = false});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductController>(
      builder: (context, homeCategoryProductController, child) {
        return homeCategoryProductController.homeCategoryProductList.isNotEmpty ?
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              return HomeCategoryProductItemWidget(homeCategoryProduct: homeCategoryProductController.homeCategoryProductList[index],
                index: index, isHomePage: isHomePage, modern: modern);
            },
            childCount: homeCategoryProductController.homeCategoryProductList.length,
          ),
        ) : SliverToBoxAdapter(child: const SizedBox());
      },
    );
  }
}


