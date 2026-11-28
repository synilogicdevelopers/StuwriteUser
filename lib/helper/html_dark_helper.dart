import 'package:flutter/material.dart';

/// Product descriptions / CMS pages are HTML that often carries its own inline `color:#000` and
/// `background-color:#fff`. On the dark theme that becomes black-on-white strips, so the colour
/// declarations are removed (the surrounding text style then supplies a readable light colour).
String adaptHtmlForTheme(BuildContext context, String html) {
  if (Theme.of(context).brightness != Brightness.dark || html.isEmpty) {
    return html;
  }
  // inline style="..." : drop color / background declarations
  final RegExp styleAttr = RegExp(r'''style\s*=\s*(["'])(.*?)\1''', caseSensitive: false, dotAll: true);
  final RegExp colorDecl = RegExp(r'(?:^|;)\s*(?:color|background(?:-color)?)\s*:[^;]*', caseSensitive: false);
  String result = html.replaceAllMapped(styleAttr, (m) {
    final String cleaned = m.group(2)!.replaceAll(colorDecl, ';').replaceAll(RegExp(r'^;+|;{2,}'), ';');
    return 'style=${m.group(1)}$cleaned${m.group(1)}';
  });
  // legacy attributes: <font color="..."> / bgcolor="..."
  result = result.replaceAll(RegExp(r'''\s(?:bgcolor|color)\s*=\s*(["']).*?\1''', caseSensitive: false), '');
  return result;
}
