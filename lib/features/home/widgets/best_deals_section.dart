import 'package:stuwrite_user/utill/color_resources.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stuwrite_user/common/basewidget/custom_image_widget.dart';
import 'package:stuwrite_user/data/datasource/remote/dio/dio_client.dart';
import 'package:stuwrite_user/di_container.dart' as di;
import 'package:stuwrite_user/features/cart/controllers/cart_controller.dart';
import 'package:stuwrite_user/features/cart/domain/models/cart_model.dart';
import 'package:stuwrite_user/features/home/widgets/home_ui.dart';
import 'package:stuwrite_user/features/product/domain/models/product_model.dart';
import 'package:stuwrite_user/helper/price_converter.dart';
import 'package:stuwrite_user/helper/route_healper.dart';
import 'package:stuwrite_user/localization/language_constrants.dart';
import 'package:stuwrite_user/theme/controllers/theme_controller.dart';
import 'package:stuwrite_user/utill/app_constants.dart';
import 'package:stuwrite_user/utill/custom_themes.dart';

const Color _gold = Color(0xFFC9A24A);
const Color _goldInk = Color(0xFFB08A2E);
const Color _pctBlue = Color(0xFF2457D6);

/// Discount of a product in whole percent (clearance sale first, then the product's own discount).
int dealPercent(Product p) {
  final double price = p.unitPrice ?? 0;
  if (price <= 0) return 0;
  final bool clearance = (p.clearanceSale?.discountAmount ?? 0) > 0;
  final double value = (clearance ? p.clearanceSale?.discountAmount : p.discount)?.toDouble() ?? 0;
  final String? type = clearance ? p.clearanceSale?.discountType : p.discountType;
  final double pct = (type == 'percent' || type == 'percentage') ? value : value / price * 100;
  return pct.isFinite ? pct.round().clamp(0, 100) : 0;
}

bool _inStock(Product p) => p.productType != 'physical' || (p.currentStock ?? 0) > 0;

/// One discount tab ("Minimum X% OFF") and its products.
class _DealTier {
  final int? percent; // null = the plain row (no tabs)
  final List<Product> products;
  _DealTier(this.percent, this.products);
}

/// Home "Explore and grab the best deals" section: banner header, discount tabs ("Minimum X% OFF"),
/// one product row per tab and "See all products".
/// Data comes from `GET /api/v1/products/best-deals`, the same as the website (admin: Promotion Management >
/// Best Deals Section). The server only returns active, in-stock products with a real discount; each tab
/// holds its own discount band in random order. When no tab has products the server sends one plain row.
/// The section hides itself when the admin turned it off, when nothing qualifies, or when the server is
/// too old to have the endpoint.
class BestDealsSection extends StatefulWidget {
  const BestDealsSection({super.key});

  @override
  State<BestDealsSection> createState() => _BestDealsSectionState();
}

class _BestDealsSectionState extends State<BestDealsSection> {
  List<_DealTier>? _tiers;
  int _maxPercent = 0;
  int _selected = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  List<Product> _parseProducts(dynamic list) =>
      (ProductModel.fromJson({'total_size': 0, 'limit': 0, 'offset': 1, 'products': list ?? []}).products ?? <Product>[])
          .where(_inStock).toList();

  Future<void> _load() async {
    try {
      final response = await di.sl<DioClient>().get(AppConstants.bestDealsUri);
      final data = Map<String, dynamic>.from(response.data);
      final List<_DealTier> tiers = [];
      if (data['enabled'] == true) {
        for (final t in (data['tiers'] as List? ?? const [])) {
          final products = _parseProducts(t['products']);
          if (products.isNotEmpty) tiers.add(_DealTier(int.tryParse('${t['percent']}'), products));
        }
        if (tiers.isEmpty) {
          final plain = _parseProducts(data['products']);
          if (plain.isNotEmpty) tiers.add(_DealTier(null, plain));
        }
      }
      if (mounted) {
        setState(() {
          _tiers = tiers;
          _selected = 0;
          _maxPercent = int.tryParse('${data['max_percent'] ?? 0}') ?? 0;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _tiers = <_DealTier>[]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<_DealTier>? tiers = _tiers;
    if (tiers == null || tiers.isEmpty) return const SizedBox.shrink();

    final bool dark = Provider.of<ThemeController>(context).darkTheme;
    final Color navy = Theme.of(context).primaryColor;
    final Color titleColor = dark ? Colors.white : navy;
    final _DealTier current = tiers[_selected.clamp(0, tiers.length - 1)];
    final bool showTabs = tiers.first.percent != null;
    final List<Product> headerThumbs = tiers.expand((t) => t.products).fold<List<Product>>([], (list, p) {
      if (list.length < 2 && list.every((x) => x.id != p.id)) list.add(p);
      return list;
    });

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: dark ? [Colors.white.withValues(alpha: .06), Colors.white.withValues(alpha: .03)]
              : [const Color(0xFFFBF7EC), const Color(0xFFF6F1E2)]),
        border: Border.all(color: _gold.withValues(alpha: .28)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // Banner header
        Container(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
          decoration: BoxDecoration(
            color: dark ? Colors.white.withValues(alpha: .04) : Colors.white.withValues(alpha: .7),
            border: Border(bottom: BorderSide(color: _gold.withValues(alpha: .25))),
          ),
          child: Row(children: [
            _SideThumb(product: headerThumbs.isNotEmpty ? headerThumbs[0] : null, angle: -.10),
            Expanded(child: Column(children: [
              Text((getTranslated('explore_and_grab', context) ?? 'Explore and grab').toUpperCase(),
                  textAlign: TextAlign.center,
                  style: robotoBold.copyWith(fontSize: 11, letterSpacing: 2.6, color: _goldInk)),
              const SizedBox(height: 2),
              Text(getTranslated('the_best_deals', context) ?? 'The best deals', textAlign: TextAlign.center,
                  style: robotoBold.copyWith(fontSize: 24, fontStyle: FontStyle.italic, color: titleColor, height: 1.1)),
              if (_maxPercent > 0) ...[
                const SizedBox(height: 3),
                Text('${getTranslated('up_to', context) ?? 'Up to'} $_maxPercent% ${getTranslated('off_on_stationery_and_books', context) ?? 'off on stationery and books'}',
                    textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: textRegular.copyWith(fontSize: 11, color: Theme.of(context).hintColor)),
              ],
            ])),
            _SideThumb(product: headerThumbs.length > 1 ? headerThumbs[1] : null, angle: .10),
          ]),
        ),

        // Discount tabs
        if (showTabs)
          Container(
            color: dark ? Colors.white.withValues(alpha: .03) : const Color(0xFFF1E8D1),
            height: 66,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              itemCount: tiers.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => _TierTab(
                percent: tiers[i].percent!, selected: i == _selected,
                onTap: () => setState(() => _selected = i),
              ),
            ),
          ),

        // Product row + see all
        Container(
          color: dark ? Theme.of(context).cardColor : Colors.white,
          padding: const EdgeInsets.fromLTRB(0, 14, 0, 14),
          child: Column(children: [
            SizedBox(
              height: 262,
              child: ListView.separated(
                key: ValueKey('tier-${current.percent}'),
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                itemCount: current.products.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) => DealProductCard(product: current.products[i]),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: _SeeAllPill(
                thumbs: current.products.take(3).toList(),
                onTap: () => RouterHelper.getOfferProductListScreenRoute(action: RouteAction.push),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

/// Folder-style tab: gold rosette with a navy "%", "Minimum" over "X% OFF". White and raised when selected.
class _TierTab extends StatelessWidget {
  final int percent;
  final bool selected;
  final VoidCallback onTap;
  const _TierTab({required this.percent, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final bool dark = Provider.of<ThemeController>(context).darkTheme;
    final Color navy = dark ? Colors.white : Theme.of(context).primaryColor;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 6, 16, 6),
        decoration: BoxDecoration(
          color: selected ? (dark ? Theme.of(context).cardColor : Colors.white)
              : (dark ? Colors.white.withValues(alpha: .05) : Colors.white.withValues(alpha: .4)),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
          border: Border(
            top: BorderSide(color: _gold.withValues(alpha: .45)),
            left: BorderSide(color: _gold.withValues(alpha: .45)),
            right: BorderSide(color: _gold.withValues(alpha: .45)),
          ),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: const Color(0xFFF6EEDC), borderRadius: BorderRadius.circular(12)),
            child: Stack(alignment: Alignment.center, children: [
              const Icon(Icons.verified_rounded, size: 34, color: _gold),
              Text('%', style: robotoBold.copyWith(fontSize: 14, color: Theme.of(context).primaryColor)),
            ]),
          ),
          const SizedBox(width: 8),
          Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(getTranslated('minimum', context) ?? 'Minimum',
                style: textRegular.copyWith(fontSize: 11, color: navy.withValues(alpha: selected ? .9 : .7))),
            Text('$percent% ${getTranslated('OFF', context) ?? 'OFF'}',
                style: robotoBold.copyWith(fontSize: 14, color: navy.withValues(alpha: selected ? 1 : .8))),
          ]),
        ]),
      ),
    );
  }
}

/// Product image in a white circle at the sides of the header.
class _SideThumb extends StatelessWidget {
  final Product? product;
  final double angle;
  const _SideThumb({required this.product, required this.angle});

  @override
  Widget build(BuildContext context) {
    if (product == null) return const SizedBox(width: 58);
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: 58, height: 58,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [BoxShadow(color: Theme.of(context).primaryColor.withValues(alpha: .15), blurRadius: 10, offset: const Offset(0, 4))]),
        child: ClipOval(child: CustomImageWidget(image: '${product!.thumbnailFullUrl?.path}', fit: BoxFit.cover)),
      ),
    );
  }
}

/// "See all products" pill with three overlapping product thumbnails.
class _SeeAllPill extends StatelessWidget {
  final List<Product> thumbs;
  final VoidCallback onTap;
  const _SeeAllPill({required this.thumbs, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final bool dark = Provider.of<ThemeController>(context).darkTheme;
    final Color fg = dark ? Colors.white : Theme.of(context).primaryColor;
    return Material(
      color: dark ? Colors.white.withValues(alpha: .06) : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          height: 50,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Theme.of(context).hintColor.withValues(alpha: .25))),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            SizedBox(
              width: thumbs.isEmpty ? 0 : 30.0 + (thumbs.length - 1) * 20,
              height: 30,
              child: Stack(children: [
                for (int i = 0; i < thumbs.length; i++)
                  Positioned(left: i * 20.0, child: Container(
                    width: 30, height: 30,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFFF3EBD6),
                        border: Border.all(color: Colors.white, width: 2)),
                    child: ClipOval(child: CustomImageWidget(image: '${thumbs[i].thumbnailFullUrl?.path}', fit: BoxFit.cover)),
                  )),
              ]),
            ),
            if (thumbs.isNotEmpty) const SizedBox(width: 10),
            Text(getTranslated('see_all_products', context) ?? 'See all products',
                style: robotoBold.copyWith(fontSize: 15, color: fg)),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, color: fg, size: 22),
          ]),
        ),
      ),
    );
  }
}

/// Deal card: image box with the round "+" (or a quantity counter) over its bottom-right corner,
/// price with the old price, "X% OFF", two-line name and rating.
class DealProductCard extends StatefulWidget {
  final Product product;
  const DealProductCard({super.key, required this.product});

  @override
  State<DealProductCard> createState() => _DealProductCardState();
}

class _DealProductCardState extends State<DealProductCard> with HomeCartActions<DealProductCard> {
  @override
  Product get cartProduct => widget.product;

  static const double _w = 150;

  @override
  Widget build(BuildContext context) {
    final Product p = widget.product;
    final bool dark = Provider.of<ThemeController>(context).darkTheme;
    final Color navy = dark ? Colors.white : Theme.of(context).primaryColor;
    final Color ink = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
    final int pct = dealPercent(p);
    final bool out = !_inStock(p);
    final bool clearance = (p.clearanceSale?.discountAmount ?? 0) > 0;
    final String? discountType = clearance ? p.clearanceSale?.discountType : p.discountType;
    final double? discount = clearance ? p.clearanceSale?.discountAmount : p.discount;
    final double rating = (p.rating != null && p.rating!.isNotEmpty) ? double.tryParse('${p.rating![0].average}') ?? 0 : 0;

    return SizedBox(
      width: _w,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => RouterHelper.getProductDetailsRoute(action: RouteAction.push, productId: p.id, slug: p.slug),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(clipBehavior: Clip.none, children: [
            Container(
              width: _w, height: _w,
              decoration: BoxDecoration(
                color: dark ? Colors.white.withValues(alpha: .06) : const Color(0xFFF7F8FA),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: HomeUi.borderOf(context)),
              ),
              child: ClipRRect(borderRadius: BorderRadius.circular(13), child: Stack(fit: StackFit.expand, children: [
                Padding(padding: const EdgeInsets.all(8),
                    child: CustomImageWidget(image: '${p.thumbnailFullUrl?.path}', fit: BoxFit.contain)),
                if (out) Align(alignment: Alignment.bottomCenter, child: Container(
                  width: double.infinity, color: const Color(0xFFFF4040), padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Text(getTranslated('out_of_stock', context) ?? 'Out of Stock', textAlign: TextAlign.center,
                      style: textMedium.copyWith(fontSize: 11, color: Colors.white)))),
              ])),
            ),
            if (!out)
              Positioned(right: -4, bottom: -16, child: Selector<CartController, CartModel?>(
                selector: (_, cart) {
                  for (final CartModel line in cart.cartList) {
                    if (line.productId == p.id) return line;
                  }
                  return null;
                },
                builder: (context, line, _) => line == null ? _plus(context) : _counter(context, line),
              )),
          ]),
          const SizedBox(height: 20),
          Wrap(crossAxisAlignment: WrapCrossAlignment.end, spacing: 6, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(color: _gold.withValues(alpha: dark ? .35 : .28), borderRadius: BorderRadius.circular(3)),
              child: Text(HomeUi.trimPrice(PriceConverter.convertPrice(context, p.unitPrice, discountType: discountType, discount: discount)),
                  style: robotoBold.copyWith(fontSize: 16, color: navy)),
            ),
            if (pct > 0)
              Text(HomeUi.trimPrice(PriceConverter.convertPrice(context, p.unitPrice)),
                  style: textRegular.copyWith(fontSize: 12, color: ColorResources.oldPrice,
                      decoration: TextDecoration.lineThrough, decorationColor: ColorResources.oldPrice)),
          ]),
          if (pct > 0)
            Padding(padding: const EdgeInsets.only(top: 2),
                child: Text('$pct% ${getTranslated('OFF', context) ?? 'OFF'}',
                    style: robotoBold.copyWith(fontSize: 13, color: dark ? const Color(0xFF7FA3FF) : _pctBlue))),
          const SizedBox(height: 2),
          Text(p.name ?? '', maxLines: 2, overflow: TextOverflow.ellipsis,
              style: textMedium.copyWith(fontSize: 13, height: 1.25, color: ink)),
          if (rating > 0) Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Row(children: [
              for (int s = 1; s <= 5; s++)
                Icon(s <= rating.round() ? Icons.star_rounded : Icons.star_border_rounded, size: 14, color: const Color(0xFFF5A623)),
              const SizedBox(width: 4),
              Text('${p.reviewCount ?? 0}', style: textRegular.copyWith(fontSize: 11, color: Theme.of(context).hintColor)),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _plus(BuildContext context) {
    final Color navy = Theme.of(context).primaryColor;
    final bool dark = Provider.of<ThemeController>(context, listen: false).darkTheme;
    return GestureDetector(
      onTap: addToCart,
      child: Container(
        width: 40, height: 40, alignment: Alignment.center,
        decoration: BoxDecoration(
          color: dark ? Theme.of(context).cardColor : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: dark ? Colors.white : navy, width: 1.6),
          boxShadow: [BoxShadow(color: navy.withValues(alpha: .15), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: busy
            ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: dark ? Colors.white : navy))
            : Icon(Icons.add_rounded, size: 26, color: dark ? Colors.white : navy),
      ),
    );
  }

  Widget _counter(BuildContext context, CartModel line) {
    final Color navy = Theme.of(context).primaryColor;
    final int qty = line.quantity ?? minQty;
    final int? stock = widget.product.productType == 'physical' ? widget.product.currentStock : null;
    final bool canIncrease = stock == null || qty < stock;
    Widget step(IconData icon, VoidCallback? onTap) => GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: busy ? null : onTap,
      child: SizedBox(width: 30, height: 40, child: Icon(icon, size: 18, color: Colors.white.withValues(alpha: onTap == null ? .45 : 1))),
    );
    return Container(
      height: 40,
      decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: navy.withValues(alpha: .25), blurRadius: 8, offset: const Offset(0, 3))]),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        step(Icons.remove_rounded, () => changeQty(line, -1)),
        busy
            ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 1.8, color: Colors.white))
            : Text('$qty', style: robotoBold.copyWith(fontSize: 14, color: Colors.white)),
        step(Icons.add_rounded, canIncrease ? () => changeQty(line, 1) : null),
      ]),
    );
  }
}
