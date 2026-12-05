import 'package:flutter/material.dart';
import 'package:stuwrite_user/common/basewidget/custom_asset_image_widget.dart';
import 'package:stuwrite_user/features/auth/controllers/auth_controller.dart';
import 'package:stuwrite_user/features/notification/controllers/notification_controller.dart';
import 'package:stuwrite_user/features/profile/controllers/profile_contrroller.dart';
import 'package:stuwrite_user/utill/custom_themes.dart';
import 'package:stuwrite_user/utill/dimensions.dart';
import 'package:provider/provider.dart';
import 'package:stuwrite_user/theme/controllers/theme_controller.dart';

class MenuButtonWidget extends StatelessWidget {
  final String image;
  final String? title;
  final Widget? navigateTo;
  final bool isNotification;
  final bool isProfile;
  final Function? onTap;
  const MenuButtonWidget({super.key, required this.image, required this.title, this.navigateTo,
    this.isNotification = false, this.isProfile = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    // Redesign: compact row - tinted icon, title, then a badge (notification/refer count) or a chevron.
    final Color accent = Theme.of(context).primaryColor;
    return ListTile(
      dense: true,
      visualDensity: const VisualDensity(vertical: 1),
      trailing: isNotification && Provider.of<AuthController>(context, listen: false).isLoggedIn() ? Consumer<NotificationController>(
        builder: (context, notificationController, _) {
          return CircleAvatar(radius: 12, backgroundColor: accent,
            child: Text(notificationController.notificationModel?.newNotificationItem.toString() ?? '0',
                style: textRegular.copyWith(color:  Theme.of(context).colorScheme.secondaryContainer, fontSize: Dimensions.fontSizeSmall)),
          );}):

      isProfile? Consumer<ProfileController>(
        builder: (context, profileProvider, _) {
          return CircleAvatar(radius: 12, backgroundColor: accent,
              child: Text(profileProvider.userInfoModel?.referCount.toString() ?? '0',
                  style: textRegular.copyWith(color:  Theme.of(context).colorScheme.secondaryContainer,
                      fontSize: Dimensions.fontSizeSmall)));}):
      Icon(Icons.chevron_right_rounded, color: accent),


      // icon sits in a very light rounded square (reference 2)
      leading: Container(width: 46, height: 46,
        decoration: BoxDecoration(color: Provider.of<ThemeController>(context).darkTheme ? accent.withValues(alpha:.12) : const Color(0xFFEEF3FF), borderRadius: BorderRadius.circular(14)),
        alignment: Alignment.center,
        child: CustomAssetImageWidget(image, width: 26, height: 26, fit: BoxFit.contain, color: accent)),
      // reference 3: dark navy row titles in light mode (dark mode keeps the theme text colour)
      title: Text(title!, style: titilliumRegular.copyWith(fontSize: Dimensions.fontSizeLarge,
          color: Provider.of<ThemeController>(context).darkTheme ? null : const Color(0xFF14285F))),
      onTap: onTap != null ? () => onTap!() : () {

      }
    );
  }
}