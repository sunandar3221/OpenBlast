import 'package:material_ui/material_ui.dart';

/// Color palette inspired by the reference visual layout and 3D beveled style.
class AppColors {
  AppColors._();

  // Primary Home & Game Over vertical gradient (rich royal blue)
  static const Color royalBlueTop = Color(0xFF154BB3);
  static const Color royalBlueMid = Color(0xFF175EC7);
  static const Color royalBlueBottom = Color(0xFF1770DE);

  // Gameplay & Adventure background (slate royal blue)
  static const Color slateBlueTop = Color(0xFF3E5699);
  static const Color slateBlueBottom = Color(0xFF31467D);

  // Adventure top/bottom bar
  static const Color barBlue = Color(0xFF4964B8);
  static const Color barBlueBorder = Color(0xFF5D7AD1);

  // 8x8 Board colors
  static const Color boardBg = Color(0xFF1B2442);
  static const Color boardBorder = Color(0xFF4E68B0);
  static const Color boardInnerGrid = Color(0xFF28355E);
  static const Color boardHighlightLine = Color(0x44FFFFFF);

  // Level map tiles
  static const Color levelLockedBg = Color(0xFF28396B);
  static const Color levelLockedBorder = Color(0xFF394F8C);
  static const Color levelLockedText = Color(0xFF6B84C2);
  static const Color levelCompletedBg = Color(0xFF15B886);
  static const Color levelCompletedBorder = Color(0xFF49E8B8);
  static const Color levelCurrentBg = Color(0xFFFFC11E);
  static const Color levelCurrentBorder = Color(0xFFFFF099);

  // Glossy 3D button colors
  static const Color greenBtn = Color(0xFF25C80B);
  static const Color greenBtnBevel = Color(0xFF148504);
  static const Color orangeBtn = Color(0xFFFFA51F);
  static const Color orangeBtnBevel = Color(0xFFD67800);
  static const Color tealBtn = Color(0xFF12CA93);
  static const Color tealBtnBevel = Color(0xFF0A8F67);
  static const Color cyanBtn = Color(0xFF19B5F6);
  static const Color cyanBtnBevel = Color(0xFF0C84BA);

  // Settings wood/terracotta modal
  static const Color modalFrame = Color(0xFFDE9B7A);
  static const Color modalFrameShadow = Color(0xFF8E503C);
  static const Color modalBody = Color(0xFFA05E4E);
  static const Color modalPanel = Color(0xFF8E5040);
  static const Color modalTitle = Color(0xFFFFEEE4);

  // Accents
  static const Color gold = Color(0xFFFFC524);
  static const Color goldDark = Color(0xFFD48800);
  static const Color cyanText = Color(0xFF3EC7FF);
  static const Color alertRed = Color(0xFFE92D2D);
  static const Color white = Color(0xFFFFFFFF);
}
