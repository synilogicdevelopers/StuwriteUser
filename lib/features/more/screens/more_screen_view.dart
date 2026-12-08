import 'package:flutter/material.dart';
import 'package:stuwrite_user/features/profile/controllers/profile_contrroller.dart';
import 'package:stuwrite_user/features/splash/domain/models/business_pages_model.dart';
import 'package:stuwrite_user/helper/route_healper.dart';
import 'package:stuwrite_user/utill/app_constants.dart';
import 'package:stuwrite_user/features/more/widgets/logout_confirm_bottom_sheet_widget.dart';
import 'package:stuwrite_user/localization/language_constrants.dart';
import 'package:stuwrite_user/features/auth/controllers/auth_controller.dart';
import 'package:stuwrite_user/features/splash/controllers/splash_controller.dart';
import 'package:stuwrite_user/theme/controllers/theme_controller.dart';
import 'package:stuwrite_user/utill/custom_themes.dart';
import 'package:stuwrite_user/utill/dimensions.dart';
import 'package:stuwrite_user/utill/images.dart';
import 'package:stuwrite_user/features/more/widgets/profile_info_section_widget.dart';
import 'package:stuwrite_user/features/more/widgets/more_horizontal_section_widget.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:stuwrite_user/features/more/widgets/title_button_widget.dart';


class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});
  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  String? version;
  bool singleVendor = false;


  @override
  void initState() {

    if(Provider.of<AuthController>(context, listen: false).isLoggedIn()) {
      version = Provider.of<SplashController>(context,listen: false).configModel!.softwareVersion ?? 'version';
      Provider.of<ProfileController>(context, listen: false).getUserInfo(context);

    }
    singleVendor = Provider.of<SplashController>(context, listen: false).configModel?.businessMode == "single";

    super.initState();
  }


  @override
  Widget build(BuildContext context) {
    // var authController = Provider.of<AuthController>(context, listen: false);

    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          floating: true,
          elevation: 0,
          expandedHeight: 148,
          pinned: true,
          centerTitle: false,
          automaticallyImplyLeading: false,
          backgroundColor: Theme.of(context).highlightColor,
          collapsedHeight: 148,
          flexibleSpace: const ProfileInfoSectionWidget()
        ),

        SliverToBoxAdapter(child: Container(decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor),
          child: Consumer<AuthController>(
            builder: (ctx, authController, _) {
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      8,
                      16,
                      0,
                    ),
                    child: MoreHorizontalSection(),
                  ),

                  Padding(padding: const EdgeInsets.fromLTRB( Dimensions.paddingSizeDefault,
                      Dimensions.paddingSizeDefault,  Dimensions.paddingSizeDefault,0),
                    child: _SectionTitle(title: getTranslated('general', context)??'')),

                  Consumer<SplashController>(
                      builder: (context, splashController, _) {
                        return Padding(padding:  const EdgeInsets.all(Dimensions.paddingSizeDefault),
                          child: Container(padding:  const EdgeInsets.all(Dimensions.paddingSizeSmall),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(22),
                                boxShadow: [BoxShadow(color: Theme.of(context).primaryColor.withValues(alpha:.08),
                                    blurRadius: 14, offset: const Offset(0,4))],
                                color: Provider.of<ThemeController>(context).darkTheme ?
                                Colors.white.withValues(alpha:.05) : Theme.of(context).cardColor),
                            child: Column(children: _divided([


                              MenuButtonWidget(image: Images.trackOrderIcon, title: getTranslated('TRACK_ORDER', context),
                                onTap: () {
                                  RouterHelper.getGuestTrackOrderRoute(action: RouteAction.push);
                                },
                              ),

                              if(authController.isLoggedIn())
                                MenuButtonWidget(image: Images.user, title: getTranslated('profile', context),
                                  onTap: () {
                                    RouterHelper.getProfileScreen1Route(action: RouteAction.push);
                                  },
                                ),

                              MenuButtonWidget(image: Images.address, title: getTranslated('addresses', context),
                                onTap: () {
                                  RouterHelper.getAddressListScreen(action: RouteAction.push);
                                },

                              ),

                              MenuButtonWidget(image: Images.coupon, title: getTranslated('coupons', context),
                                onTap: () {
                                  RouterHelper.getCouponListScreenRoute();
                                },
                              ),

                              if(authController.isLoggedIn())
                                if(splashController.configModel?.refEarningStatus == "1")
                                  MenuButtonWidget(image: Images.refIcon, title: getTranslated('refer_and_earn', context),
                                    isProfile: true,
                                    onTap: () {
                                      RouterHelper.getReferAndEarnRoute(action: RouteAction.push);
                                    },
                                  ),


                              if((splashController.configModel?.earnFromStuwriteLink ?? '').trim().isNotEmpty)
                                MenuButtonWidget(image: Images.refIcon, title: getTranslated('earn_from_stuwrite', context),
                                  onTap: () {
                                    launchUrlString(splashController.configModel!.earnFromStuwriteLink!.trim(), mode: LaunchMode.externalApplication);
                                  },
                                ),

                              MenuButtonWidget(image: Images.category, title: getTranslated('CATEGORY', context),
                                onTap: () {
                                  RouterHelper.getCategoryScreenRoute(action: RouteAction.push);
                                },
                              ),

                              if(authController.isLoggedIn())
                                MenuButtonWidget(image: Images.restockIcon, title: getTranslated('restock_requests', context),
                                  onTap: () {
                                    RouterHelper.getRestockListRoute(action: RouteAction.push);
                                  },
                                ),

                              if(splashController.configModel!.activeTheme != "default" && authController.isLoggedIn())
                                MenuButtonWidget(image: Images.compare, title: getTranslated('compare_products', context),
                                  onTap: () {
                                    RouterHelper.getCompareProductScreenRoute();
                                  },
                                ),

                              MenuButtonWidget(image: Images.notification, title: getTranslated('notification', context,),
                                isNotification: true,
                                onTap: () {
                                  RouterHelper.getNotificationRoute(action: RouteAction.push);
                                },
                              ),

                              MenuButtonWidget(image: Images.settings, title: getTranslated('settings', context),
                                onTap: () {
                                  RouterHelper.getSettingsRoute(action: RouteAction.push);
                                },
                              ),

                              if(splashController.configModel?.blogUrl?.isNotEmpty ?? false) MenuButtonWidget(
                                image: Images.blogIcon,
                                title: getTranslated('blog', context),
                                onTap: () {
                                  RouterHelper.getBlogScreenRoute(action: RouteAction.push, url: splashController.configModel?.blogUrl ?? '');
                                }
                              ),
                            ])),
                          ),
                        );
                      }
                  ),


                  Padding(padding: const EdgeInsets.fromLTRB( Dimensions.paddingSizeDefault,
                    Dimensions.paddingSizeDefault,  Dimensions.paddingSizeDefault,0),
                    child: _SectionTitle(title: getTranslated('help_and_support', context)??'')
                  ),


                  Padding(padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                    child: Container(
                      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [BoxShadow(color: Theme.of(context).primaryColor.withValues(alpha:.08),
                              blurRadius: 14, offset: const Offset(0,4))],
                          color: Provider.of<ThemeController>(context).darkTheme ?
                          Colors.white.withValues(alpha:.05) : Theme.of(context).cardColor),
                      child: Consumer<SplashController>(
                        builder: (context, splashController, _){
                          return Column(children: _divided([

                            singleVendor?const SizedBox():
                            MenuButtonWidget(image: Images.chats, title: getTranslated('inbox', context),
                              onTap: () {
                                RouterHelper.getInboxScreenRoute(action: RouteAction.push);
                              },
                            ),

                            MenuButtonWidget(image: Images.callIcon, title: getTranslated('contact_us', context),
                              onTap: () {
                                RouterHelper.getContactUsScreenRoute();
                              },
                            ),

                            MenuButtonWidget(image: Images.preference, title: getTranslated('support_ticket', context),
                              onTap: () {
                                RouterHelper.getSupportTicketRoute(action: RouteAction.push);
                              },
                            ),


                            if(splashController.defaultBusinessPages != null && splashController.defaultBusinessPages!.isNotEmpty)...[
                              if(getPageBySlug('terms-and-conditions', splashController.defaultBusinessPages) != null)
                                MenuButtonWidget(image: Images.termCondition, title: getTranslated('terms_condition', context),
                                    onTap: () => RouterHelper.getHtmlViewRoute(
                                        page: getPageBySlug('terms-and-conditions', splashController.defaultBusinessPages)!)),


                              if(getPageBySlug('privacy-policy', splashController.defaultBusinessPages) != null)
                                MenuButtonWidget(image: Images.privacyPolicy, title: getTranslated('privacy_policy', context),
                                    onTap: () => RouterHelper.getHtmlViewRoute(page: getPageBySlug('privacy-policy', splashController.defaultBusinessPages)!)),


                              if(getPageBySlug('refund-policy', splashController.defaultBusinessPages) != null)
                                MenuButtonWidget(image: Images.termCondition, title: getTranslated('refund_policy', context),
                                    onTap: () => RouterHelper.getHtmlViewRoute(page: getPageBySlug('refund-policy', splashController.defaultBusinessPages)!)),

                              if(getPageBySlug('return-policy', splashController.defaultBusinessPages) != null)
                                MenuButtonWidget(image: Images.termCondition, title: getTranslated('return_policy', context),
                                    onTap: () => RouterHelper.getHtmlViewRoute(page: getPageBySlug('return-policy', splashController.defaultBusinessPages)!)),

                              if(getPageBySlug('cancellation-policy', splashController.defaultBusinessPages) != null)
                                MenuButtonWidget(image: Images.termCondition, title: getTranslated('cancellation_policy', context),
                                    onTap: () => RouterHelper.getHtmlViewRoute(page: getPageBySlug('cancellation-policy', splashController.defaultBusinessPages)!)),

                              if(getPageBySlug('shipping-policy', splashController.defaultBusinessPages) != null)
                                MenuButtonWidget(image: Images.termCondition, title: getTranslated('shipping_policy', context),
                                    onTap: () => RouterHelper.getHtmlViewRoute(page: getPageBySlug('shipping-policy', splashController.defaultBusinessPages)!)),
                            ],


                            MenuButtonWidget(image: Images.faq, title: getTranslated('faq', context),
                              onTap: () {
                                RouterHelper.getFaqRoute(action: RouteAction.push);
                              },
                            ),

                            if(getPageBySlug('about-us', splashController.defaultBusinessPages) != null)
                              MenuButtonWidget(image: Images.user, title: getTranslated('about_us', context),
                                onTap: () => RouterHelper.getHtmlViewRoute(
                                  page: getPageBySlug('about-us', splashController.defaultBusinessPages)!)),


                            if(splashController.businessPages != null && splashController.businessPages!.isNotEmpty)
                              ListView.builder(
                                  itemCount: splashController.businessPages?.length,
                                  shrinkWrap: true,
                                  padding: EdgeInsets.zero,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemBuilder: (context, index) {
                                    return MenuButtonWidget(image: Images.termCondition, title: splashController.businessPages?[index].title,
                                      onTap: () {
                                        RouterHelper.getHtmlViewRoute(page: splashController.businessPages![index]);
                                      },
                                    );
                                  }
                              )


                          ]));
                        }
                    ))
                  ),


                  // Guests: a sign-in card with a short benefit line and a full-width button.
                  // Logged-in users: a matching card row for Sign Out.
                  Padding(padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeDefault, Dimensions.paddingSizeSmall, Dimensions.paddingSizeDefault, 0),
                    child: !authController.isLoggedIn()
                        ? _GuestSignInCard(onTap: () => RouterHelper.getLoginRoute(action: RouteAction.push, fromPage: '${RouterHelper.dashboardScreen}?page=more'))
                        : _SignOutRow(onTap: () => showModalBottomSheet(backgroundColor: Colors.transparent,
                            context: context, builder: (_) => const LogoutCustomBottomSheetWidget())),
                  ),

                  Builder(builder: (context) {
                    final links = (Provider.of<SplashController>(context).configModel?.socialMedia ?? [])
                        // Only Facebook, Instagram, YouTube and Twitter are shown in "Follow Us On".
                        .where((e) => e.link.trim().isNotEmpty
                            && ['facebook', 'instagram', 'youtube', 'twitter'].any((k) => e.name.toLowerCase().contains(k))).toList();
                    if (links.isEmpty) return const SizedBox.shrink();
                    // Full width so the title and the icon row are centred on the screen.
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeLarge),
                      child: SizedBox(width: double.infinity, child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
                        Text(getTranslated('follow_us_on', context) ?? 'Follow Us On', textAlign: TextAlign.center,
                          style: titilliumRegular.copyWith(fontSize: Dimensions.fontSizeLarge, fontWeight: FontWeight.w600)),
                        const SizedBox(height: Dimensions.paddingSizeSmall),
                        Wrap(spacing: 12, runSpacing: 8, alignment: WrapAlignment.center, children: links.map((e) {
                          final n = e.name.toLowerCase();
                          final IconData icon = n.contains('facebook') ? Icons.facebook
                              : n.contains('instagram') ? Icons.camera_alt_rounded
                              : n.contains('youtube') ? Icons.play_circle_fill_rounded
                              : n.contains('twitter') ? Icons.alternate_email
                              : n.contains('linkedin') ? Icons.business_center_rounded
                              : n.contains('pinterest') ? Icons.push_pin_rounded
                              : Icons.link_rounded;
                          final Color color = n.contains('facebook') ? const Color(0xFF1877F2)
                              : n.contains('instagram') ? const Color(0xFFE1306C)
                              : n.contains('youtube') ? const Color(0xFFFF0000)
                              : n.contains('twitter') ? const Color(0xFF1DA1F2)
                              : n.contains('linkedin') ? const Color(0xFF0A66C2)
                              : n.contains('pinterest') ? const Color(0xFFE60023)
                              : Theme.of(context).primaryColor;
                          return InkWell(
                            onTap: () => launchUrlString(e.link.trim(), mode: LaunchMode.externalApplication),
                            borderRadius: BorderRadius.circular(22),
                            child: CircleAvatar(radius: 22, backgroundColor: color.withValues(alpha: 0.12),
                              child: Icon(icon, color: color, size: 24)),
                          );
                        }).toList()),
                      ])),
                    );
                  }),

                  Padding(
                    padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(
                        '${getTranslated('version', context)} ${AppConstants.appVersion}',
                        style: textRegular.copyWith(
                            fontSize: Dimensions.fontSizeSmall,
                            // dark text in light mode (was the faint hint colour); light text in dark mode
                            color: Theme.of(context).textTheme.bodyLarge?.color),
                      ),
                    ]),
                  ),
                ]);
            }
          ),
        )),
      ]),
    );
  }


  /// Redesign: puts a thin divider between the menu rows (skips empty placeholders and the page list).
  List<Widget> _divided(List<Widget> items) {
    final List<Widget> visible = items.where((w) => !(w is SizedBox && w.child == null)).toList();
    final List<Widget> out = [];
    for (int i = 0; i < visible.length; i++) {
      out.add(visible[i]);
      if (i < visible.length - 1 && visible[i] is! ListView) {
        out.add(Divider(height: 1, thickness: 1, indent: 70, endIndent: 14, color: Provider.of<ThemeController>(context).darkTheme ? Colors.white.withValues(alpha:.08) : const Color(0xFFE3E9F5)));
      }
    }
    return out;
  }

  BusinessPageModel? getPageBySlug(String slug, List<BusinessPageModel>? pagesList) {
    BusinessPageModel? pageModel;
    if(pagesList != null && pagesList.isNotEmpty){
      for (var page in pagesList) {
        if(page.slug == slug) {
          pageModel = page;
        }
      }
    }
    return pageModel;
  }

}


/// Redesign: "General" / "Help & Support" heading - accent bar, bold title and a thin line.
class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    final Color accent = Theme.of(context).primaryColor;
    final bool dark = Provider.of<ThemeController>(context).darkTheme;
    final Color textColor = dark ? Theme.of(context).colorScheme.secondaryContainer : accent;
    return Row(children: [
      Container(width: 5, height: 26, decoration: BoxDecoration(color: textColor, borderRadius: BorderRadius.circular(3))),
      const SizedBox(width: 12),
      Text(title, style: textBold.copyWith(fontSize: 22, color: textColor)),
      const SizedBox(width: 14),
      Expanded(child: Divider(height: 1, thickness: 1, color: textColor.withValues(alpha:.18))),
    ]);
  }
}


/// Guest sign-in card: icon, title, benefit line and a full-width primary button.
class _GuestSignInCard extends StatelessWidget {
  final VoidCallback onTap;
  const _GuestSignInCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final Color primary = Theme.of(context).primaryColor;
    final bool dark = Provider.of<ThemeController>(context).darkTheme;
    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: dark ? Colors.white.withValues(alpha: .06) : Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: primary.withValues(alpha: .08), blurRadius: 14, offset: const Offset(0, 4))],
      ),
      child: Column(children: [
        Row(children: [
          Container(width: 48, height: 48,
            decoration: BoxDecoration(color: primary.withValues(alpha: .08), borderRadius: BorderRadius.circular(14)),
            child: Icon(Icons.person_outline_rounded, color: dark ? Colors.white : primary, size: 26)),
          const SizedBox(width: Dimensions.paddingSizeDefault),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(getTranslated('sign_in_to_your_account', context) ?? 'Sign in to your account',
                style: textBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: dark ? Colors.white : primary)),
            const SizedBox(height: 2),
            Text(getTranslated('sign_in_benefits', context) ?? 'Track orders, save addresses and keep your wishlist',
                style: textRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor)),
          ])),
        ]),
        const SizedBox(height: Dimensions.paddingSizeDefault),
        SizedBox(width: double.infinity, height: 48,
          child: ElevatedButton.icon(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(backgroundColor: primary, foregroundColor: Colors.white, elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            icon: const Icon(Icons.login_rounded, size: 20),
            label: Text(getTranslated('sign_in', context) ?? 'Sign In',
                style: textMedium.copyWith(fontSize: Dimensions.fontSizeLarge, color: Colors.white)),
          )),
      ]),
    );
  }
}


/// Sign Out as a white card row matching the menu cards.
class _SignOutRow extends StatelessWidget {
  final VoidCallback onTap;
  const _SignOutRow({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final Color primary = Theme.of(context).primaryColor;
    final Color danger = Theme.of(context).colorScheme.error;
    final bool dark = Provider.of<ThemeController>(context).darkTheme;
    return Material(
      color: dark ? Colors.white.withValues(alpha: .06) : Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: 12),
          child: Row(children: [
            Container(width: 44, height: 44,
              decoration: BoxDecoration(color: danger.withValues(alpha: .08), borderRadius: BorderRadius.circular(12)),
              child: Padding(padding: const EdgeInsets.all(11), child: Image.asset(Images.logOut, color: danger))),
            const SizedBox(width: Dimensions.paddingSizeDefault),
            Expanded(child: Text(getTranslated('sign_out', context) ?? 'Sign Out',
                style: textMedium.copyWith(fontSize: Dimensions.fontSizeLarge, color: danger))),
            Icon(Icons.chevron_right_rounded, color: primary.withValues(alpha: .6)),
          ]),
        ),
      ),
    );
  }
}
