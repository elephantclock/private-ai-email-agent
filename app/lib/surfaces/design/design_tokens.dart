import 'package:flutter/material.dart';

abstract final class AppColors {
  static const private900 = Color(0xFF1E2519);
  static const private800 = Color(0xFF2D3628);
  static const private700 = Color(0xFF394633);
  static const agent = Color(0xFFC29B40);
  static const agentDark = Color(0xFFB58B2F);
  static const attention = Color(0xFFA85C2F);
  static const canvas = Color(0xFFF5F0E8);
  static const canvasLight = Color(0xFFFAF7F1);
  static const canvasStrong = Color(0xFFEEE8DE);
  static const surface = Color(0xFFFFFFFF);
  static const sideRail = Color(0xFFFCFAF6);
  static const ink = Color(0xFF171915);
  static const bodyInk = Color(0xFF4D514B);
  static const mutedInk = Color(0xFF71766E);
  static const border = Color(0xFFE2DDD3);
  static const strongBorder = Color(0xFFD0C9BB);
  static const primary = private800;
  static const primarySoft = Color(0xFFF3ECD8);
  static const secondary = Color(0xFF2F6B55);
  static const secondarySoft = Color(0xFFE3EEE8);
  static const warning = Color(0xFF9A641A);
  static const warningSoft = Color(0xFFF5ECD9);
  static const danger = Color(0xFFB23A35);
  static const dangerSoft = Color(0xFFF6E4E2);
  static const attentionSoft = Color(0xFFF5E8DE);
  static const info = Color(0xFF356F8A);
  static const infoSoft = Color(0xFFE4EDF1);
}

abstract final class AppSpacing {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

abstract final class AppRadii {
  static const precise = 6.0;
  static const small = 8.0;
  static const medium = 10.0;
  static const surface = 14.0;
}

abstract final class AppSizes {
  static const minimumTarget = 44.0;
  static const sideRailWidth = 247.0;
  static const conversationWidth = 760.0;
  static const contentMaxWidth = 1040.0;
}
