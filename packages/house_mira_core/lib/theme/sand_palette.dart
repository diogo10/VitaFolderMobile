import 'package:flutter/material.dart';

/// Brand sand ramp.
///
/// The only neutrals in the product (see `DESIGN.md`). Nothing in the UI uses a
/// pure grey: every neutral carries a little warmth.
abstract final class SandPalette {
  static const Color sand50 = Color(0xFFFAF8F5);
  static const Color sand100 = Color(0xFFF0EBE3);
  static const Color sand200 = Color(0xFFE4DACE);
  static const Color sand300 = Color(0xFFC9B99A);
  static const Color sand400 = Color(0xFFB8A080);
  static const Color sand500 = Color(0xFF8A7254);
  static const Color sand600 = Color(0xFF7A6348);
  static const Color sand700 = Color(0xFF634F39);

  /// Cards, list tiles, inputs and illustration tiles.
  static const Color surface = Color(0xFFFFFFFF);

  /// Modal barriers and image scrims. Never a surface fill.
  static const Color scrim = Color(0xFF000000);

  /// Warm depth shadows, derived from [sand600] at three strengths.
  ///
  /// Level 1 (resting cards) uses [shadowSoft], level 2 (primary CTA, FAB)
  /// [shadowMedium], level 3 (illustration tiles, sheets) [shadowStrong].
  static const Color shadowSoft = Color(0x0F7A6348);
  static const Color shadowMedium = Color(0x267A6348);
  static const Color shadowStrong = Color(0x4D7A6348);

  // Warm near-black surfaces for the (unwired) dark scheme. Light mode never
  // uses them; they exist so a future dark mode cannot start from grey.
  static const Color night600 = Color(0xFF332B25);
  static const Color night500 = Color(0xFF3A322B);
  static const Color night700 = Color(0xFF2A231E);
  static const Color night800 = Color(0xFF241E1A);
  static const Color night900 = Color(0xFF1A1512);
  static const Color night950 = Color(0xFF120E0C);
}

/// The accent hue ramps, single source for every non-sand color.
///
/// Five steps per hue: `50` (wash), `100` (border/tile), `400` (bright icon),
/// `500` (solid), `600` (ink on the wash). Reuse a step instead of writing a
/// new hex; a hue that is not listed here does not exist in the system.
abstract final class AppHues {
  // Amber — chores, warnings, invite highlights.
  static const Color amber50 = Color(0xFFFFF8E1);
  static const Color amber100 = Color(0xFFFFF3D0);
  static const Color amber400 = Color(0xFFFFB300);
  static const Color amber500 = Color(0xFFF57F17);
  static const Color amber600 = Color(0xFFE65100);

  // Blue — appointments, info.
  static const Color blue50 = Color(0xFFE3F2FD);
  static const Color blue100 = Color(0xFFBBDEFB);
  static const Color blue400 = Color(0xFF42A5F5);
  static const Color blue500 = Color(0xFF2196F3);
  static const Color blue600 = Color(0xFF1E88E5);

  // Rose — birthdays, destructive affordances.
  static const Color rose50 = Color(0xFFFCE4EC);
  static const Color rose100 = Color(0xFFF8BBD0);
  static const Color rose400 = Color(0xFFEC407A);
  static const Color rose500 = Color(0xFFE91E63);
  static const Color rose600 = Color(0xFFD81B60);

  // Teal — renewals.
  static const Color teal50 = Color(0xFFE0F2F1);
  static const Color teal100 = Color(0xFFB2DFDB);
  static const Color teal400 = Color(0xFF26A69A);
  static const Color teal500 = Color(0xFF009688);
  static const Color teal600 = Color(0xFF00897B);

  // Purple — vaccines.
  static const Color purple50 = Color(0xFFEDE7F6);
  static const Color purple100 = Color(0xFFD1C4E9);
  static const Color purple400 = Color(0xFF7E57C2);
  static const Color purple500 = Color(0xFF673AB7);
  static const Color purple600 = Color(0xFF5E35B1);

  // Green — reimbursements, success.
  static const Color green50 = Color(0xFFE8F5E9);
  static const Color green100 = Color(0xFFC8E6C9);
  static const Color green400 = Color(0xFF66BB6A);
  static const Color green500 = Color(0xFF4CAF50);
  static const Color green600 = Color(0xFF388E3C);

  // Grey — the "custom" reminder type only; never a page neutral.
  static const Color grey50 = Color(0xFFF5F5F5);
  static const Color grey100 = Color(0xFFEEEEEE);
  static const Color grey400 = Color(0xFF9E9E9E);
  static const Color grey500 = Color(0xFF757575);
  static const Color grey600 = Color(0xFF616161);
}

/// Per-reminder-type ramp used by chips, cards and calendar dots.
///
/// Aliases of [AppHues] so a type and a hue can never drift apart. This is the
/// only reminder palette in the app: cards, tiles, chips, the calendar and the
/// create-reminder pickers all read from here.
abstract final class ReminderTypeColors {
  // Chores - Amber
  static const Color chores50 = AppHues.amber50;
  static const Color chores100 = AppHues.amber100;
  static const Color chores400 = AppHues.amber400;
  static const Color chores500 = AppHues.amber500;
  static const Color chores600 = AppHues.amber600;

  // Appointments - Blue
  static const Color appts50 = AppHues.blue50;
  static const Color appts100 = AppHues.blue100;
  static const Color appts400 = AppHues.blue400;
  static const Color appts500 = AppHues.blue500;
  static const Color appts600 = AppHues.blue600;

  // Birthdays - Rose
  static const Color bday50 = AppHues.rose50;
  static const Color bday100 = AppHues.rose100;
  static const Color bday400 = AppHues.rose400;
  static const Color bday500 = AppHues.rose500;
  static const Color bday600 = AppHues.rose600;

  // Renewal - Teal
  static const Color renewal50 = AppHues.teal50;
  static const Color renewal100 = AppHues.teal100;
  static const Color renewal400 = AppHues.teal400;
  static const Color renewal500 = AppHues.teal500;
  static const Color renewal600 = AppHues.teal600;

  // Vaccine - Purple
  static const Color vaccine50 = AppHues.purple50;
  static const Color vaccine100 = AppHues.purple100;
  static const Color vaccine400 = AppHues.purple400;
  static const Color vaccine500 = AppHues.purple500;
  static const Color vaccine600 = AppHues.purple600;

  // Reimbursement - Green
  static const Color reimb50 = AppHues.green50;
  static const Color reimb100 = AppHues.green100;
  static const Color reimb400 = AppHues.green400;
  static const Color reimb500 = AppHues.green500;
  static const Color reimb600 = AppHues.green600;

  // Custom - Grey
  static const Color custom50 = AppHues.grey50;
  static const Color custom100 = AppHues.grey100;
  static const Color custom400 = AppHues.grey400;
  static const Color custom500 = AppHues.grey500;
  static const Color custom600 = AppHues.grey600;
}

/// Status colors: state only, never a page or card background.
abstract final class StatusColors {
  static const Color success = Color(0xFF2E7D32);
  static const Color successSoft = Color(0xFFD9F5EA);
  static const Color successInk = Color(0xFF27835F);
  static const Color warning = Color(0xFFF57C00);
  static const Color info = Color(0xFF1976D2);
  static const Color error = Color(0xFFBA1A1A);
  static const Color errorSoft = Color(0xFFFDF2F2);
  static const Color errorBorder = Color(0xFFFAD1D1);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  /// Dark-scheme error tint (the light [error] is unreadable on night surfaces).
  static const Color errorDark = Color(0xFFFFB4AB);
}

/// Family role chips, permission tiles and avatars.
///
/// Four roles, three values each: the chip `background`/`ink` pair and the
/// muted `avatar` ring used on the people list.
abstract final class RoleColors {
  static const Color adminBackground = Color(0xFFF6D584);
  static const Color adminInk = Color(0xFF9B6500);
  static const Color adminAvatar = Color(0xFF70969A);

  static const Color parentBackground = Color(0xFFD9E8FF);
  static const Color parentInk = Color(0xFF3974C9);
  static const Color parentAvatar = Color(0xFF3D76A8);

  static const Color childBackground = Color(0xFFE8DFFF);
  static const Color childInk = Color(0xFF6D4BD2);
  static const Color childAvatar = Color(0xFFB47D88);

  static const Color memberBackground = Color(0xFFD9F5EA);
  static const Color memberInk = Color(0xFF27835F);
  static const Color memberAvatar = Color(0xFF8A7592);
}

/// Tinted accent surfaces for illustration cards, banners and prompts.
///
/// Each hue is a five-step ramp: `soft` (50, surface), `tile` (100, icon
/// square), `border` (200/300, hairline), `icon` (500/600, illustration
/// stroke) and `ink` (600/700, text on the soft surface). Pick a step here
/// instead of a shade by hand, and never mix steps from two different hues.
abstract final class AccentColors {
  static const Color amberSoft = Color(0xFFFFFBEB);
  static const Color amberTile = Color(0xFFFEF3C7);
  static const Color amberBorder = Color(0xFFFDE68A);
  static const Color amberIcon = Color(0xFFD97706);
  static const Color amberInk = Color(0xFFB45309);

  static const Color blueSoft = Color(0xFFEFF6FF);
  static const Color blueTile = Color(0xFFDBEAFE);
  static const Color blueBorder = Color(0xFFBFDBFE);
  static const Color blueIcon = Color(0xFF3B82F6);
  static const Color blueInk = Color(0xFF1D4ED8);

  static const Color roseSoft = Color(0xFFFFF1F2);
  static const Color roseTile = Color(0xFFFFE4E6);
  static const Color roseBorder = Color(0xFFFECDD3);
  static const Color roseIcon = Color(0xFFFB7185);
  static const Color roseInk = Color(0xFFE11D48);

  static const Color greenSoft = Color(0xFFF0FDF4);
  static const Color greenTile = Color(0xFFDCFCE7);
  static const Color greenIcon = Color(0xFF16A34A);

  static const Color orangeSoft = Color(0xFFFFF7ED);
  static const Color orangeTile = Color(0xFFFFEDD5);
  static const Color orangeIcon = Color(0xFFEA580C);
}
