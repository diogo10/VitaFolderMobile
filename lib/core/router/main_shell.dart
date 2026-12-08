import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/widgets/sand/sand_semantics.dart';

class MainShell extends StatelessWidget {
  const MainShell({required this.navigationShell, super.key});
  final StatefulNavigationShell navigationShell;

  static const List<IconData> _tabIcons = [
    Icons.home_rounded,
    Icons.groups_rounded,
    Icons.note_rounded,
    Icons.notifications_rounded,
    Icons.account_circle_rounded,
  ];

  static const List<String> _tabIdentifiers = [
    'nav-home',
    'nav-people',
    'nav-notes',
    'nav-reminders',
    'nav-account',
  ];

  List<String> _tabLabels(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return [l.navHome, l.navPeople, l.navNotes, l.navReminders, l.navAccount];
  }

  Widget _buildNavigationIcon(int index, {required bool isSelected}) {
    final icon = Icon(
      _tabIcons[index],
      size: 24,
      color: isSelected ? SandPalette.sand50 : SandPalette.sand600,
    );
    final iconWithBadge = index == 3
        ? Badge(
            // Amber notification dot, per the navigation mock.
            backgroundColor: ReminderTypeColors.chores400,
            smallSize: 7,
            offset: const Offset(5, -3),
            child: icon,
          )
        : icon;

    // `BottomNavigationBar` already wraps every destination in a button node
    // carrying the label, "Tab n of 5", the selected state and the tap action.
    // Declaring `button: true` here would nest a second button inside it, which
    // a device runner cannot tap (the destination's touch points belong to the
    // nested node) and a screen reader announces twice. The identifier and the
    // selected state stay on this node: `test/widget_test.dart` and the
    // performance benchmark time a tab switch by them.
    final semantics = SandSemantics(
      identifier: _tabIdentifiers[index],
      selected: isSelected,
      child: iconWithBadge,
    );

    if (!isSelected) return semantics;

    return Container(
      width: 52,
      height: 52,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: SandPalette.sand500,
        shape: BoxShape.circle,
      ),
      child: semantics,
    );
  }

  @override
  Widget build(BuildContext context) {
    final labels = _tabLabels(context);
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: SandPalette.sand200)),
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          backgroundColor: SandPalette.sand50,
          selectedItemColor: SandPalette.sand700,
          unselectedItemColor: SandPalette.sand600,
          selectedFontSize: 12,
          currentIndex: navigationShell.currentIndex,
          onTap: (index) => navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          ),
          items: List.generate(
            labels.length,
            (i) => BottomNavigationBarItem(
              icon: _buildNavigationIcon(i, isSelected: false),
              label: labels[i],
              activeIcon: _buildNavigationIcon(i, isSelected: true),
            ),
          ),
        ),
      ),
    );
  }
}
