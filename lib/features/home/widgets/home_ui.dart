import 'package:stuwrite_user/utill/color_resources.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stuwrite_user/common/basewidget/custom_image_widget.dart';
import 'package:stuwrite_user/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:stuwrite_user/common/basewidget/slider_product_shimmer_widget.dart';
import 'package:stuwrite_user/features/cart/controllers/cart_controller.dart';
import 'package:stuwrite_user/features/cart/domain/models/cart_model.dart';
import 'package:stuwrite_user/features/category/controllers/category_controller.dart';
import 'package:stuwrite_user/features/category/widgets/category_shimmer_widget.dart';
import 'package:stuwrite_user/features/product/controllers/product_controller.dart';
import 'package:stuwrite_user/features/product/domain/models/product_model.dart';
import 'package:stuwrite_user/features/product/enums/product_type.dart';
import 'package:stuwrite_user/features/product_details/controllers/product_details_controller.dart';
import 'package:stuwrite_user/features/product_details/widgets/cart_bottom_sheet_widget.dart';
import 'package:stuwrite_user/helper/price_converter.dart';
import 'package:stuwrite_user/helper/route_healper.dart';
import 'package:stuwrite_user/localization/language_constrants.dart';
import 'package:stuwrite_user/theme/controllers/theme_controller.dart';
import 'package:stuwrite_user/utill/custom_themes.dart';

/// Look & feel of the redesigned (default theme) Home screen.
class HomeUi {
  static const Color accentBlue = Color(0xFF2347C5);
  static const Color border = Color(0xFFE3E8F5);
  static const Color priceRed = Color(0xFFE5322D);
  static const Color addGreen = Color(0xFF4A8A2B);   // ADD button / quantity counter
  /// Text of the small clock pill on product cards. There is no delivery-time data on products yet, so this is a
  /// fixed label: set it to null to hide the pill, or replace it with a real value.
  static const String? deliveryTimeLabel = null;

  /// "231.00" -> "231" (whole prices without the .00)
  static String trimPrice(String price) => price.replaceFirst(RegExp(r'\.0+(?=\D*$)'), '');

  static const Color pageColor = Color(0xFFF5F8FF);
  static const double sectionGap = 24;

  static bool isDark(BuildContext context) => Provider.of<ThemeController>(context, listen: false).darkTheme;

  /// Theme-aware colours: the light-mode values above are too dark / too bright on the dark page.
  static Color accent(BuildContext context) => isDark(context) ? const Color(0xFF86A5F2) : accentBlue;
  /// The ADD label / outline: the mid green is too dark on the dark page, so it is a lighter green there.
  static Color addGreenOf(BuildContext context) => isDark(context) ? const Color(0xFF86D15F) : addGreen;
  static Color borderOf(BuildContext context) => isDark(context) ? const Color(0xFF353D52) : border;
  /// Secondary text (old price, "Out of Stock", hints): readable in both themes.
  static Color muted(BuildContext context) => isDark(context) ? const Color(0xFF9AA5BE) : Theme.of(context).hintColor;

  /// One flat page colour, so pinned bars (search / filter) blend in perfectly while content scrolls under them.
  static Color surface(BuildContext context) => isDark(context) ? Theme.of(context).scaffoldBackgroundColor : pageColor;

  static BoxDecoration pageBackground(BuildContext context) => BoxDecoration(color: surface(context));

  static String titleCase(String text) => text.split(' ').map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}').join(' ');
}

/// "Categories  ...  View All →" style header with a leading icon.
class HomeSectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onViewAll;
  const HomeSectionHeader({super.key, required this.icon, required this.title, this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(children: [
        Icon(icon, color: HomeUi.accent(context), size: 26),
        const SizedBox(width: 8),
        Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: robotoBold.copyWith(fontSize: 20, color: Theme.of(context).textTheme.bodyLarge?.color))),
        if(onViewAll != null) InkWell(
          onTap: onViewAll,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(getTranslated('VIEW_ALL', context) ?? 'View All',
                style: textMedium.copyWith(fontSize: 14, color: HomeUi.accent(context))),
              const SizedBox(width: 4),
              Icon(Icons.arrow_forward_rounded, size: 18, color: HomeUi.accent(context)),
            ]),
          ),
        ),
      ]),
    );
  }
}

/// Horizontal strip of category tiles (image + name inside a soft white tile).
class HomeCategoryStrip extends StatelessWidget {
  const HomeCategoryStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CategoryController>(builder: (context, categoryProvider, _) {
      final categories = categoryProvider.categoryList;
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        HomeSectionHeader(
          icon: Icons.grid_view_rounded,
          title: getTranslated('CATEGORY', context) ?? 'Categories',
          onViewAll: () {
            if(categories.isNotEmpty) {
              RouterHelper.getCategoryScreenRoute(action: RouteAction.push);
            }
          },
        ),
        categories.isEmpty ? const CategoryShimmerWidget() : SizedBox(
          height: 112,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length > 10 ? 10 : categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final category = categories[index];
              return InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => RouterHelper.getBrandCategoryRoute(
                  action: RouteAction.push, isBrand: false, id: category.id, name: category.name),
                child: Container(
                  width: 82,
                  padding: const EdgeInsets.fromLTRB(5, 5, 5, 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: HomeUi.borderOf(context), width: .8),
                    boxShadow: [BoxShadow(color: HomeUi.accentBlue.withValues(alpha: .06), blurRadius: 8, offset: const Offset(0, 3))],
                  ),
                  child: Column(children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: CustomImageWidget(image: '${category.imageFullUrl?.path}', width: 72, height: 72, fit: BoxFit.cover),
                    ),
                    const Spacer(),
                    SizedBox(width: double.infinity, child: FittedBox(fit: BoxFit.scaleDown, child: Text(category.name ?? '', maxLines: 1,
                      style: textMedium.copyWith(fontSize: 13, color: Theme.of(context).textTheme.bodyLarge?.color)))),
                  ]),
                ),
              );
            },
          ),
        ),
      ]);
    });
  }
}

/// Featured products as compact cards with an "Add to Cart" button.
class HomeFeaturedStrip extends StatelessWidget {
  const HomeFeaturedStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<ProductController, ProductModel?>(
      selector: (_, productController) => productController.featuredProductModel,
      builder: (context, featured, _) {
        if(featured == null) {
          return const SliderProductShimmerWidget();
        }
        final products = featured.products ?? <Product>[];
        if(products.isEmpty) {
          return const SizedBox.shrink();
        }
        final double screenWidth = MediaQuery.of(context).size.width;
        // exactly three full cards, then only a small (12dp) peek of the fourth so the row clearly scrolls:
        //   16 (left margin) + 3 * card + 3 * 8 (gaps) + 12 (peek) = screen width
        final double cardWidth = ((screenWidth - 16 - 24 - 12) / 3).clamp(96.0, 190.0);
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          HomeSectionHeader(
            icon: Icons.star_rounded,
            title: getTranslated('featured_products', context) ?? 'Featured Products',
            onViewAll: () => RouterHelper.getViewAllProductScreenRoute(
              productType: ProductType.featuredProduct, action: RouteAction.push),
          ),
          SizedBox(
            height: cardWidth + 98, // picture + two-line name + price/ADD row
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              scrollDirection: Axis.horizontal,
              itemCount: products.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) => HomeProductCard(product: products[index], width: cardWidth),
            ),
          ),
        ]);
      },
    );
  }
}

class HomeProductCard extends StatefulWidget {
  final Product product;
  final double width;
  const HomeProductCard({super.key, required this.product, required this.width});

  @override
  State<HomeProductCard> createState() => _HomeProductCardState();
}

class _HomeProductCardState extends State<HomeProductCard> with HomeCartActions<HomeProductCard> {
  Product get product => widget.product;

  @override
  Product get cartProduct => widget.product;

  bool get _hasDiscount => (product.discount != null && product.discount! > 0) || (product.clearanceSale?.discountAmount ?? 0) > 0;

  bool get _outOfStock => (product.currentStock ?? 0) == 0 && product.productType == 'physical';


  String _discountLabel(BuildContext context) {
    final bool clearance = (product.clearanceSale?.discountAmount ?? 0) > 0;
    final double value = (clearance ? product.clearanceSale?.discountAmount : product.discount)?.toDouble() ?? 0;
    final String? type = clearance ? product.clearanceSale?.discountType : product.discountType;
    if(type == 'percent' || type == 'percentage') {
      return '${value.round()}%';
    }
    return HomeUi.trimPrice(PriceConverter.convertPrice(context, value));
  }

  @override
  Widget build(BuildContext context) {
    final discountType = (product.clearanceSale?.discountAmount ?? 0) > 0 ? product.clearanceSale?.discountType : product.discountType;
    final discount = (product.clearanceSale?.discountAmount ?? 0) > 0 ? product.clearanceSale?.discountAmount : product.discount;
    final Color ink = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;

    return SizedBox(
      width: widget.width,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        // picture + name block opens the product
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => RouterHelper.getProductDetailsRoute(action: RouteAction.push, productId: product.id, slug: product.slug),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Stack(clipBehavior: Clip.none, children: [
              Container(
                width: widget.width, height: widget.width,
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: HomeUi.borderOf(context), width: 1),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Padding(padding: const EdgeInsets.all(6),
                    child: CustomImageWidget(image: '${product.thumbnailFullUrl?.path}', fit: BoxFit.contain)),
                ),
              ),
              if(_outOfStock) Positioned.fill(child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: ColoredBox(color: Theme.of(context).cardColor.withValues(alpha: .42)),
              )),
              if(_outOfStock) Positioned(top: 0, left: 0, child: _CornerBadge(
                label: getTranslated('out_of_stock', context) ?? 'Out of Stock', grey: true))
              else if(_hasDiscount) Positioned(top: 0, left: 0, child: _CornerBadge(label: '${_discountLabel(context)} OFF')),
            ]),
            if(HomeUi.deliveryTimeLabel != null) ...[
              const SizedBox(height: 7),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(color: ink.withValues(alpha: .06), borderRadius: BorderRadius.circular(20)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.timer_outlined, size: 12, color: ink),
                  const SizedBox(width: 3),
                  Text(HomeUi.deliveryTimeLabel!, style: robotoBold.copyWith(fontSize: 10, color: ink)),
                ]),
              ),
            ],
            const SizedBox(height: 8),
            Text(product.name ?? '', maxLines: 2, overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(fontSize: 14, height: 1.2, color: ink)),
          ]),
        ),

        const Spacer(),

        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            SizedBox(width: double.infinity, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(
              HomeUi.trimPrice(PriceConverter.convertPrice(context, product.unitPrice, discountType: discountType, discount: discount)),
              style: robotoBold.copyWith(fontSize: 16, color: ink)))),
            if(_hasDiscount) SizedBox(width: double.infinity, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(
              HomeUi.trimPrice(PriceConverter.convertPrice(context, product.unitPrice)),
              style: textMedium.copyWith(fontSize: 12, color: ColorResources.oldPrice,
                decoration: TextDecoration.lineThrough, decorationColor: ColorResources.oldPrice)))),
          ])),
          const SizedBox(width: 5),
          Selector<CartController, CartModel?>(
            selector: (_, cart) {
              for(final CartModel line in cart.cartList) {
                if(line.productId == product.id) {
                  return line;
                }
              }
              return null;
            },
            builder: (context, line, _) => _outOfStock ? _soldOut(context) : (line == null ? _addButton() : _counter(line)),
          ),
        ]),
      ]),
    );
  }

  static const double _actionWidth = 56, _actionHeight = 34;

  Widget _soldOut(BuildContext context) => Container(
    width: _actionWidth, height: _actionHeight, alignment: Alignment.center,
    padding: const EdgeInsets.symmetric(horizontal: 4),
    decoration: BoxDecoration(
      color: const Color(0xFFFF4040).withValues(alpha: .12),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: const Color(0xFFFF4040).withValues(alpha: .55), width: 1),
    ),
    child: Text(getTranslated('out_of_stock', context) ?? 'Out of Stock', textAlign: TextAlign.center, maxLines: 2,
      style: textMedium.copyWith(fontSize: 10, height: 1.15, color: const Color(0xFFFF4040))),
  );

  Widget _addButton() => GestureDetector(
    onTap: addToCart,
    child: Container(
      width: _actionWidth, height: _actionHeight, alignment: Alignment.center,
      decoration: BoxDecoration(
        color: HomeUi.addGreenOf(context).withValues(alpha: HomeUi.isDark(context) ? .12 : .06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: HomeUi.addGreenOf(context), width: 1.3),
      ),
      child: busy
        ? SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: HomeUi.addGreenOf(context)))
        : Text('ADD', style: robotoBold.copyWith(fontSize: 13, color: HomeUi.addGreenOf(context))),
    ),
  );

  Widget _counter(CartModel line) {
    final int qty = line.quantity ?? minQty;
    final int? stock = product.productType == 'physical' ? product.currentStock : null;
    final bool canIncrease = stock == null || qty < stock;
    Widget step(IconData icon, VoidCallback? onTap) => Expanded(child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: busy ? null : onTap,
      child: SizedBox(height: _actionHeight, child: Icon(icon, size: 16, color: Colors.white.withValues(alpha: onTap == null ? .45 : 1))),
    ));
    return Container(
      width: _actionWidth, height: _actionHeight,
      decoration: BoxDecoration(color: HomeUi.addGreen, borderRadius: BorderRadius.circular(8)),
      child: Row(children: [
        step(Icons.remove_rounded, () => changeQty(line, -1)),
        busy
          ? const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 1.6, color: Colors.white))
          : Text('$qty', style: robotoBold.copyWith(fontSize: 13, color: Colors.white)),
        step(Icons.add_rounded, canIncrease ? () => changeQty(line, 1) : null),
      ]),
    );
  }
}

/// Sleek rounded badge tucked into the top-left corner of the picture: navy-to-blue for a discount,
/// neutral grey for "Out of Stock".
class _CornerBadge extends StatelessWidget {
  final String label;
  final bool grey;
  const _CornerBadge({required this.label, this.grey = false});

  @override
  Widget build(BuildContext context) {
    final Color navy = Theme.of(context).primaryColor;
    final List<Color> colors = grey
      ? [const Color(0xFFFF4040), const Color(0xFFFF6B6B)]
      : [navy, Color.lerp(navy, HomeUi.accentBlue, .65)!];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomRight: Radius.circular(12)),
      ),
      child: Text(label, maxLines: 1,
        style: robotoBold.copyWith(fontSize: 10, letterSpacing: .3, height: 1.1, color: Colors.white)),
    );
  }
}


/// Cart actions shared by the home product cards (Featured strip and the "Best deals" section):
/// one-tap add for simple products, the options sheet for products with colour / size / variation,
/// and +/- on the quantity (going below the minimum removes the line).
mixin HomeCartActions<T extends StatefulWidget> on State<T> {
  Product get cartProduct;

  bool busy = false;

  /// Products that need a colour / size / variation choice cannot be added with one tap.
  bool get needsOptions =>
      (cartProduct.colors?.isNotEmpty ?? false) || (cartProduct.choiceOptions?.isNotEmpty ?? false) || (cartProduct.variation?.isNotEmpty ?? false);

  int get minQty => (cartProduct.minimumOrderQuantity ?? 1) < 1 ? 1 : (cartProduct.minimumOrderQuantity ?? 1);

  Future<void> runBusy(Future<void> Function() action) async {
    if(busy) {
      return;
    }
    setState(() => busy = true);
    try {
      await action();
    } finally {
      if(mounted) {
        setState(() => busy = false);
      }
    }
  }

  Future<void> addToCart() async {
    final cartController = Provider.of<CartController>(context, listen: false);
    await runBusy(() async {
      if(!needsOptions) {
        await cartController.quickAddToCart(cartProduct.id!, minQty);
        return;
      }
      // colour / size choices: reuse the normal options sheet
      final detailsController = Provider.of<ProductDetailsController>(context, listen: false);
      await detailsController.getProductDetails(context, '${cartProduct.slug}', '${cartProduct.slug}');
      final details = detailsController.productDetailsModel;
      if(!mounted || details == null) {
        return;
      }
      await showModalBottomSheet(
        context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
        builder: (_) => CartBottomSheetWidget(product: details, callback: () {
          showCustomSnackBarWidget(getTranslated('added_to_cart', context), context, snackBarType: SnackBarType.success);
        }),
      );
    });
  }

  Future<void> changeQty(CartModel line, int delta) async {
    final cartController = Provider.of<CartController>(context, listen: false);
    final int next = (line.quantity ?? minQty) + delta;
    await runBusy(() async {
      if(next < minQty) {
        await cartController.quickRemove(line.id);      // going below the minimum order quantity removes it
      } else {
        await cartController.quickSetQuantity(line.id, next);
      }
    });
  }
}
