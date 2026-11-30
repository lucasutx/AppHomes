import 'package:flutter/material.dart';

/// Fonte única das decisões visuais do aplicativo.
abstract final class AppColors {
  static const red = Color(0xFFC6281C);
  static const darkRed = Color(0xFF8E1710);
  static const green = Color(0xFF176A3B);
  static const blue = Color(0xFF2A6FBB);
  static const orange = Color(0xFFE48A19);
  static const purple = Color(0xFF7253A6);
  static const pink = Color(0xFFD54A79);
  static const slate = Color(0xFF59656F);
  static const brown = Color(0xFF8A6A54);
  static const sweet = Color(0xFFB5617A);

  static const cream = Color(0xFFFFF8EC);
  static const warm = Color(0xFFFFE7C5);
  static const ink = Color(0xFF241A17);
  static const muted = Color(0xFF746864);
  static const line = Color(0xFFE9DED3);
  static const tertiary = Color(0xFFF2A43A);

  static const headerEnd = Color(0xFF3A241E);
  static const headerAccent = Color(0xFFFFB15C);
  static const headerEyebrow = Color(0xFFFFC47F);
  static const headerSubtitle = Color(0xFFE3D7D0);
  static const softNeutral = Color(0xFFF1E8E1);
  static const successOnDark = Color(0xFFD5E9DB);

  static const warning = Color(0xFF8A4D00);
  static const warningStrong = Color(0xFF9A5700);
  static const warningSurface = Color(0xFFFFF0DC);
  static const warningBorder = Color(0xFFF0B96E);
  static const warningText = Color(0xFF663900);
}

abstract final class AppSpacing {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const section = 48.0;
}

abstract final class AppRadius {
  static const small = 12.0;
  static const medium = 16.0;
  static const large = 20.0;
  static const sheet = 28.0;

  static const mediumBorder = BorderRadius.all(Radius.circular(medium));
  static const largeBorder = BorderRadius.all(Radius.circular(large));
}

abstract final class AppLayout {
  static const compactWidth = 560.0;
  static const wideWidth = 800.0;
  static const headerMaxWidth = 1000.0;
  static const defaultMaxWidth = 900.0;

  static const pagePadding = EdgeInsets.fromLTRB(20, 24, 20, 110);
  static const shortPagePadding = EdgeInsets.fromLTRB(20, 24, 20, 42);
  static const formPadding = EdgeInsets.all(20);
  static const cardPadding = EdgeInsets.all(22);
}
