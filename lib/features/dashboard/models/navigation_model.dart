import 'package:flutter/material.dart';

class NavigationModel {
  String name;
  String icon;
  Widget screen;
  bool? showCartIcon;
  IconData? iconData;
  NavigationModel({required this.name, required this.icon,  required this.screen, this.showCartIcon = false, this.iconData});
}

