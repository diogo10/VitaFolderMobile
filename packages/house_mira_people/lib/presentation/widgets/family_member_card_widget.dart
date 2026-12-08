import 'package:flutter/material.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/widgets/sand/sand_semantics.dart';

enum FamilyMemberRole {
  admin(RoleColors.adminBackground, RoleColors.adminInk),
  parent(RoleColors.parentBackground, RoleColors.parentInk),
  child(RoleColors.childBackground, RoleColors.childInk),
  member(RoleColors.memberBackground, RoleColors.memberInk);

  const FamilyMemberRole(this.backgroundColor, this.foregroundColor);

  final Color backgroundColor;
  final Color foregroundColor;

  String localizedLabel(AppLocalizations l) {
    switch (this) {
      case FamilyMemberRole.admin:
        return l.roleAdmin;
      case FamilyMemberRole.parent:
        return l.roleParent;
      case FamilyMemberRole.child:
        return l.roleChild;
      case FamilyMemberRole.member:
        return l.roleMember;
    }
  }
}

class FamilyMemberCardWidget extends StatelessWidget {
  const FamilyMemberCardWidget({
    required this.name,
    required this.relationship,
    required this.detail,
    required this.role,
    required this.avatarColor,
    super.key,
    this.identifier,
  });
  final String name;
  final String relationship;
  final String detail;
  final FamilyMemberRole role;
  final Color avatarColor;
  final String? identifier;

  @override
  Widget build(BuildContext context) {
    const brown = SandPalette.sand700;
    final l = AppLocalizations.of(context)!;

    return SandSemantics(
      identifier: identifier,
      child: Material(
        color: SandPalette.sand100,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
          side: const BorderSide(color: SandPalette.sand200),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
          child: Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: avatarColor,
                    child: Text(
                      _initials(name),
                      style: const TextStyle(
                        color: SandPalette.surface,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  color: brown,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: role.backgroundColor,
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusFull,
                            ),
                          ),
                          child: Text(
                            role.localizedLabel(l),
                            style: TextStyle(
                              color: role.foregroundColor,
                              fontSize: AppConstants.fontSizeNavLabel,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$relationship · $detail',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: SandPalette.sand400,
                        fontSize: AppConstants.fontSizeLabelSmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _initials(String value) {
    if (value.isEmpty) return '';
    final words = value.trim().split(RegExp(r'\s+'));
    return words.take(2).map((word) => word[0].toUpperCase()).join();
  }
}
