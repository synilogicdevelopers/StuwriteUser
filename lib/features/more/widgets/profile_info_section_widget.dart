import 'package:flutter/material.dart';
import 'package:stuwrite_user/features/auth/controllers/auth_controller.dart';
import 'package:stuwrite_user/features/profile/controllers/profile_contrroller.dart';
import 'package:stuwrite_user/theme/controllers/theme_controller.dart';
import 'package:stuwrite_user/utill/custom_themes.dart';
import 'package:stuwrite_user/utill/dimensions.dart';
import 'package:stuwrite_user/utill/images.dart';
import 'package:stuwrite_user/common/basewidget/custom_image_widget.dart';
import 'package:stuwrite_user/common/basewidget/not_logged_in_bottom_sheet_widget.dart';
import 'package:provider/provider.dart';
import 'package:stuwrite_user/helper/route_healper.dart';
import 'package:stuwrite_user/localization/language_constrants.dart';
import 'package:stuwrite_user/utill/app_constants.dart';

class ProfileInfoSectionWidget extends StatelessWidget {
  const ProfileInfoSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileController>(
      builder: (context,profile,_) {
          bool isGuestMode = !Provider.of<AuthController>(context, listen: false).isLoggedIn();
          final bool dark = Provider.of<ThemeController>(context).darkTheme;
          final Color nameColor = dark ? Theme.of(context).colorScheme.secondaryContainer : Theme.of(context).primaryColor;
          // Redesign: soft light header (fades into the page background) with a large avatar,
          // bold name/phone and a round white theme-toggle button.
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: dark
                    ? [Theme.of(context).primaryColor.withValues(alpha:.30), Theme.of(context).scaffoldBackgroundColor]
                    : [const Color(0xFFE9EFFB), Theme.of(context).scaffoldBackgroundColor])),
            child: Padding(padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeDefault, 48.0, Dimensions.paddingSizeDefault, 8),
              child: Row(children: [
                InkWell(onTap: () {
                  if(isGuestMode) {
                    showModalBottomSheet(backgroundColor: Colors.transparent,context:context, builder: (_)=>  NotLoggedInBottomSheetWidget(fromPage: RouterHelper.profileScreen1));
                  } else {if(profile.userInfoModel != null) {
                      RouterHelper.getProfileScreen1Route(action: RouteAction.push);
                    }
                  }
                  },
                  child: SizedBox(width: 84, height: 84, child: Stack(clipBehavior: Clip.none, children: [
                    Container(width: 84, height: 84,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFFD6E8FF),
                        boxShadow: [BoxShadow(color: Theme.of(context).primaryColor.withValues(alpha:.10), blurRadius: 12, offset: const Offset(0, 4))]),
                      child: ClipOval(child: isGuestMode
                          ? Image.asset(Images.guestProfile, fit: BoxFit.cover)
                          : CustomImageWidget(image: '${profile.userInfoModel?.imageFullUrl?.path}', width: 84, height: 84, fit: BoxFit.cover, placeholder: Images.guestProfile))),
                    // small navy camera badge on the avatar (reference design)
                    Positioned(right: 0, bottom: 0, child: Container(width: 28, height: 28,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: Theme.of(context).primaryColor,
                        border: Border.all(color: Colors.white, width: 2)),
                      child: const Icon(Icons.photo_camera_outlined, color: Colors.white, size: 14))),
                  ]))),
                const SizedBox(width: Dimensions.paddingSizeDefault),

                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(!isGuestMode ? '${profile.userInfoModel?.fName??''} ${profile.userInfoModel?.lName??''}' : 'Guest',
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: textBold.copyWith(color: nameColor, fontSize: 22)),
                  if(!isGuestMode && profile.userInfoModel?.phone != null && profile.userInfoModel!.phone!.isNotEmpty)
                    const SizedBox(height: 4),
                  if(!isGuestMode)
                    Text(profile.userInfoModel?.phone??'', style: textRegular.copyWith(color: nameColor.withValues(alpha:.9), fontSize: Dimensions.fontSizeLarge)),
                  // Logged-in users get the same short accent underline below the phone number (reference 3).
                  if(!isGuestMode) ...[
                    const SizedBox(height: 6),
                    Container(width: 50, height: 3, decoration: BoxDecoration(color: nameColor, borderRadius: BorderRadius.circular(2))),
                  ],
                  // Guests get a welcome line with a short accent underline (reference design).
                  if(isGuestMode) ...[
                    const SizedBox(height: 4),
                    Text((getTranslated('welcome_to_app', context) ?? 'Welcome to {app}').replaceAll('{app}', AppConstants.appName),
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: textRegular.copyWith(color: nameColor.withValues(alpha:.8), fontSize: Dimensions.fontSizeLarge)),
                    const SizedBox(height: 6),
                    Container(width: 50, height: 3, decoration: BoxDecoration(color: nameColor, borderRadius: BorderRadius.circular(2))),
                  ],
                ])),

                InkWell(onTap: ()=> Provider.of<ThemeController>(context, listen: false).toggleTheme(),
                  customBorder: const CircleBorder(),
                  child: Container(width: 52, height: 52,
                    decoration: BoxDecoration(shape: BoxShape.circle,
                      color: dark ? Colors.white.withValues(alpha:.08) : Colors.white,
                      boxShadow: [BoxShadow(color: Theme.of(context).primaryColor.withValues(alpha:.12), blurRadius: 10, offset: const Offset(0, 3))]),
                    child: Padding(padding: const EdgeInsets.all(13),
                      child: Image.asset(dark ? Images.sunnyDay : Images.theme, color: dark ? Colors.white : Theme.of(context).primaryColor)))),
              ])));
        });
  }
}
