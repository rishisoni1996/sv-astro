import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const MaterialColor scaffoldBG =
      MaterialColor(0xffeef1f8, <int, Color>{
        100: Color(0x0deef1f8),
        200: Color(0x33eef1f8),
        300: Color(0x59eef1f8),
        400: Color(0x80eef1f8),
        500: Color(0x99eef1f8),
        600: Color(0xb3eef1f8),
        700: Color(0xcceef1f8),
        800: Color(0xe6eef1f8),
        900: Color(0xffeef1f8),
      });
  static const MaterialColor white = MaterialColor(0xffffffff, <int, Color>{});
  static const MaterialColor black = MaterialColor(0xff000000, <int, Color>{
    100: Color(0x0d000000),
    200: Color(0x33000000),
    300: Color(0x59000000),
    400: Color(0x80000000),
    500: Color(0x99000000),
    600: Color(0xb3000000),
    700: Color(0xcc000000),
    800: Color(0xe6000000),
    900: Color(0xff000000),
  });
  static const MaterialColor textGrey = MaterialColor(0xff7e8183, <int, Color>{
    100: Color(0xffdbe1e1),
    200: Color(0xffc6cccc),
    300: Color(0xffaab2b2),
    400: Color(0xff95999a),
    500: Color(0xff7e8183),
    600: Color(0xff666769),
    700: Color(0xff565759),
    800: Color(0xff4a4a4d),
    900: Color(0xff3c3c3f),
  });

  static const MaterialColor primary = MaterialColor(0xff000000, <int, Color>{
    100: Color(0x11000000),
    200: Color(0x22000000),
    300: Color(0x33000000),
    400: Color(0x44000000),
    500: Color(0x55000000),
    600: Color(0x66000000),
    700: Color(0x77000000),
    800: Color(0xaa000000),
    900: Color(0xff000000),
  });

  static const MaterialColor accent = MaterialColor(0xFFFFC801, <int, Color>{
    100: Color(0xFFFFC801),
    200: Color(0xFFFFC801),
    300: Color(0xFFFFC801),
    400: Color(0xFFFFC801),
    500: Color(0xFFFFC801),
    600: Color(0xFFFFC801),
    700: Color(0xFFFFC801),
    800: Color(0xFFFFC801),
    900: Color(0xFFFFC801),
  });

  static const MaterialColor appBarBG = MaterialColor(0xffe5f2fd, <int, Color>{
    100: Color(0xffe7edf5),
    200: Color(0xffe5f2fd),
  });

  static const MaterialColor planViewBGColor = MaterialColor(
    0xAADDE7F3,
    <int, Color>{100: Color(0xAADDE7F3), 200: Color(0xAADDE7F3)},
  );

  static const Color buttonRed = Color(0xFFDD0406);
  static const Color buttonBlue = Color(0xFF2073FF);
  static const Color buttonLightGrey = Color(0xFFF0F0F0);
  static const Color commentBG = Color(0xFFF2F7F8);
  static const Color sidePanelBG = Color(0xFFF3F3F3);
  static const Color lightWhite = Color(0xFFEFEFEF);
  static const Color contentPillBG = Color(0xFFF2F7F8);
}
