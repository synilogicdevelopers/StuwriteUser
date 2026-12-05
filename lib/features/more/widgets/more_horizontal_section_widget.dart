import 'package:flutter/material.dart';
import 'package:stuwrite_user/features/more/widgets/square_item_widget.dart';
import 'package:stuwrite_user/features/splash/domain/models/config_model.dart';
import 'package:stuwrite_user/features/wishlist/controllers/wishlist_controller.dart';
import 'package:stuwrite_user/helper/route_healper.dart';
import 'package:stuwrite_user/localization/language_constrants.dart';
import 'package:stuwrite_user/features/cart/controllers/cart_controller.dart';
import 'package:stuwrite_user/features/auth/controllers/auth_controller.dart';
import 'package:stuwrite_user/features/profile/controllers/profile_contrroller.dart';
import 'package:stuwrite_user/features/splash/controllers/splash_controller.dart';
import 'package:stuwrite_user/utill/images.dart';
import 'package:provider/provider.dart';

class MoreHorizontalSection extends StatelessWidget {
  const MoreHorizontalSection({super.key});

  static const double _boxHeight = 104;
  static const double _gridSpacing = 10;

  @override
  Widget build(BuildContext context) {
    final ConfigModel? configModel = Provider.of<SplashController>(context, listen: false).configModel;

    return Consumer<ProfileController>(builder: (context, profileProvider,_) {
      final bool isGuestMode = !Provider.of<AuthController>(context, listen: false).isLoggedIn();
      // Reference 3: logged-in users with exactly 4 tiles get a 2x2 grid of wide cards; guests (3 tiles) and
      // layouts with wallet / loyalty tiles keep the vertical-card rows.
      final int tileCount = 3 + (!isGuestMode ? 1 : 0) + ((!isGuestMode && configModel?.walletStatus == 1) ? 1 : 0)
          + ((!isGuestMode && configModel?.loyaltyPointStatus == 1) ? 1 : 0);
      final bool wide = !isGuestMode && tileCount == 4;
      final double boxH = wide ? 84 : _boxHeight;
      final List<Widget> items = [
        SquareButtonWidget(
          image: Images.offerIcon,
          icon: Icons.local_offer_rounded,
          title: getTranslated('offers', context),
          navigateTo: null,
          count: 0,
          hasCount: false,
          boxWidth: double.infinity,
          boxHeight: boxH,
          boxPadding: EdgeInsets.zero,
          wide: wide,
          onTap: () {
            RouterHelper.getOfferProductListScreenRoute(action: RouteAction.push);
          },
        ),

        if(!isGuestMode && configModel?.walletStatus == 1)
          SquareButtonWidget(
            image: Images.wallet,
            title: getTranslated('wallet', context),
            navigateTo: null,
            boxWidth: double.infinity,
            boxHeight: boxH,
            boxPadding: EdgeInsets.zero,
          wide: wide,
            onTap: () {
              RouterHelper.getWalletRoute(action: RouteAction.push, isBackButtonExist: true);
            },
            count: 1,
            hasCount: false,
            subTitle: 'amount',
            isWallet: true,
            balance: profileProvider.balance,
          ),

        if(!isGuestMode && configModel?.loyaltyPointStatus == 1)
          SquareButtonWidget(
            image: Images.loyaltyPoint,
            title: getTranslated('loyalty_point', context),
            boxWidth: double.infinity,
            boxHeight: boxH,
            boxPadding: EdgeInsets.zero,
          wide: wide,
            onTap: () => RouterHelper.getLoyaltyPointScreenRoute(action: RouteAction.push),
            count: 1,
            hasCount: false,
            isWallet: true,
            subTitle: 'point',
            balance: profileProvider.loyaltyPoint, isLoyalty: true,
          ),

        if(!isGuestMode)
          SquareButtonWidget(
            image: Images.shoppingImage,
            icon: Icons.shopping_bag_rounded,
            title: getTranslated('orders', context),
            navigateTo: null,
            boxWidth: double.infinity,
            boxHeight: boxH,
            boxPadding: EdgeInsets.zero,
          wide: wide,
            onTap: () {
              RouterHelper.getOrderScreenRoute(isBackButtonExist: true);
            },
            count: 1,
            hasCount: false,
            isWallet: true,
            subTitle: 'orders',
            balance: profileProvider.userInfoModel?.totalOrder ?? 0,
            isLoyalty: true,
          ),

        SquareButtonWidget(
          image: Images.cartImage,
          icon: Icons.shopping_cart_rounded,
          title: getTranslated('cart', context),
          boxWidth: double.infinity,
          boxHeight: boxH,
          boxPadding: EdgeInsets.zero,
          wide: wide,
          onTap: () => RouterHelper.getCartScreenRoute(action: RouteAction.push),
          navigateTo: null,
          count: Provider.of<CartController>(context,listen: false).cartList.length,
          // Only show the red badge when the cart actually has items.
          hasCount: Provider.of<CartController>(context,listen: false).cartList.isNotEmpty,
        ),

        Consumer<WishListController>(builder: (context, wishListController, _) {
          return SquareButtonWidget(
            image: Images.wishlist, icon: Icons.favorite_rounded, title: getTranslated('wishlist', context),
            navigateTo: null,
            boxWidth: double.infinity,
            boxHeight: boxH,
            boxPadding: EdgeInsets.zero,
          wide: wide,
            onTap: () {
              RouterHelper.getWishListRoute(action: RouteAction.push);
            },
            count: wishListController.wishList?.length ?? 0,
            hasCount: (!isGuestMode  && (wishListController.wishList?.length ?? 0) > 0),
          );
        }),
      ];

      // Reference 2: one row of vertical tiles (3 for guests, 4 when logged in); with more than 4 tiles
      // (wallet / loyalty enabled) use 3 per row. Short last rows are padded so tile widths stay equal.
      final int perRow = wide ? 2 : (items.length <= 4 ? items.length : 3);
      final List<Widget> rows = [];
      for (int i = 0; i < items.length; i += perRow) {
        final List<Widget> cells = [];
        for (int j = 0; j < perRow; j++) {
          if (j > 0) cells.add(const SizedBox(width: _gridSpacing));
          cells.add(Expanded(child: (i + j) < items.length
              ? SizedBox(height: boxH, child: items[i + j])
              : SizedBox(height: boxH)));
        }
        rows.add(Padding(padding: EdgeInsets.only(top: i == 0 ? 0 : _gridSpacing), child: Row(children: cells)));
      }
      return Column(children: rows);
    });
  }
}
