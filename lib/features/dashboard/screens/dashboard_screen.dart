import 'package:flutter/material.dart';
import 'package:stuwrite_user/features/auth/controllers/auth_controller.dart';
import 'package:stuwrite_user/features/cart/controllers/cart_controller.dart';
import 'package:stuwrite_user/features/category/screens/category_screen.dart';
import 'package:stuwrite_user/features/chat/controllers/chat_controller.dart';
import 'package:stuwrite_user/features/dashboard/models/navigation_model.dart';
import 'package:stuwrite_user/features/dashboard/widgets/curved_bottom_bar.dart';
import 'package:stuwrite_user/features/home/widgets/home_ui.dart';
import 'package:stuwrite_user/features/deal/controllers/flash_deal_controller.dart';
import 'package:stuwrite_user/features/restock/controllers/restock_controller.dart';
import 'package:stuwrite_user/features/search_product/controllers/search_product_controller.dart';
import 'package:stuwrite_user/features/wishlist/controllers/wishlist_controller.dart';
import 'package:stuwrite_user/helper/network_info.dart';
import 'package:stuwrite_user/features/splash/controllers/splash_controller.dart';
import 'package:stuwrite_user/main.dart';
import 'package:stuwrite_user/features/dashboard/widgets/app_exit_card_widget.dart';
import 'package:stuwrite_user/features/chat/screens/inbox_screen.dart';
import 'package:stuwrite_user/utill/images.dart';
import 'package:stuwrite_user/features/home/screens/aster_theme_home_screen.dart';
import 'package:stuwrite_user/features/home/screens/fashion_theme_home_screen.dart';
import 'package:stuwrite_user/features/home/screens/home_screens.dart';
import 'package:stuwrite_user/features/more/screens/more_screen_view.dart';
import 'package:stuwrite_user/features/order/screens/order_screen.dart';
import 'package:provider/provider.dart';

class DashBoardScreen extends StatefulWidget {
  final int? pageIndex;
  const DashBoardScreen({super.key, required this.pageIndex});
  @override
  DashBoardScreenState createState() => DashBoardScreenState();
}

class DashBoardScreenState extends State<DashBoardScreen> {
  int _pageIndex = 0;
  late List<NavigationModel> _screens ;
  final GlobalKey<ScaffoldMessengerState> _scaffoldKey = GlobalKey();
  final PageStorageBucket bucket = PageStorageBucket();

  bool singleVendor = false;


  @override
  void initState() {
    super.initState();

    Provider.of<FlashDealController>(context, listen: false).getFlashDealList(true, true);
    Provider.of<SplashController>(context, listen: false).getBusinessPagesList('default');
    Provider.of<SplashController>(context, listen: false).getBusinessPagesList('pages');
    if(Provider.of<AuthController>(context, listen: false).isLoggedIn()) {
      Provider.of<CartController>(context, listen: false).mergeGuestCart();
      Provider.of<WishListController>(context, listen: false).getWishList('');
      Provider.of<ChatController>(context, listen: false).getChatList(1, reload: false, userType: 0);
      Provider.of<ChatController>(context, listen: false).getChatList(1, reload: false, userType: 1);
      Provider.of<RestockController>(context, listen: false).getRestockProductList(1, getAll: true);
    }

    final SplashController splashController = Provider.of<SplashController>(context, listen: false);
    singleVendor = splashController.configModel?.businessMode == "single";
    Provider.of<SearchProductController>(context, listen: false).getAuthorList(null);
    Provider.of<SearchProductController>(context, listen: false).getPublishingHouseList(null);

    if(widget.pageIndex != null) {
      _pageIndex = widget.pageIndex!;
    }

    if(splashController.configModel?.activeTheme == "default") {

      HomePage.loadData(false);

    }else if(splashController.configModel?.activeTheme == "theme_aster") {
      AsterThemeHomeScreen.loadData(false);
    }else{
      FashionThemeHomePage.loadData(false);
    }

      _screens = [
        NavigationModel(
          name: 'home',
          icon: Images.homeImage,
          iconData: Icons.home_rounded,
          screen: (splashController.configModel?.activeTheme == "default")
            ? const HomePage() : (splashController.configModel?.activeTheme == "theme_aster")
            ? const AsterThemeHomeScreen(): const HomePage(),
        ),

        NavigationModel(name: 'inbox', icon: Images.messageImage, iconData: Icons.mail_outline_rounded, screen: InboxScreen(fromDashboard: true)),
        NavigationModel(name: 'CATEGORY', icon: Images.category, iconData: Icons.grid_view_rounded, screen: const CategoryScreen(showBackButton: false)),
        NavigationModel(name: 'orders', icon: Images.shoppingImage, iconData: Icons.assignment_turned_in_outlined, screen:  const OrderScreen(isBacButtonExist: false, fromDashboard: true)),
        NavigationModel(name: 'accounts', icon: Images.moreImage, iconData: Icons.person_rounded, screen:  const MoreScreen()),
      ];


    NetworkInfo.checkConnectivity(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if(_pageIndex != 0) {
          _setPage(0);
          return;
        }else {
          await Future.delayed(const Duration(milliseconds: 150));
          if(context.mounted){
            if (!Navigator.of(context).canPop()) {
              showModalBottomSheet(backgroundColor: Colors.transparent,
                  context: Get.context!, builder: (_)=> const AppExitCard());
            }
          }
        }
        return;
      },
      child: Scaffold(
        key: _scaffoldKey,

        body: PageStorage(bucket: bucket, child: _screens[_pageIndex].screen),
        // the strip above the curved bar (where the raised button sits) matches the page behind it
        bottomNavigationBar: ColoredBox(
          color: _pageIndex == 0 ? HomeUi.surface(context) : Theme.of(context).scaffoldBackgroundColor,
          child: CurvedBottomBar(screens: _screens, selectedIndex: _pageIndex, onTap: _setPage))));
  }


  void _setPage(int pageIndex) {
    setState(() {
      _pageIndex = pageIndex;
    });
  }
}
