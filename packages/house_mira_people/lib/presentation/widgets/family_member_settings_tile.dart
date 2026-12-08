import 'package:flutter/material.dart';
import 'package:house_mira_core/semantics/semantics_identifiers.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/widgets/sand/sand_semantics.dart';
import 'package:house_mira_people/domain/entities/person_entity.dart';
import 'package:house_mira_people/presentation/widgets/family_member_card_widget.dart';
import 'package:house_mira_core/generated/app_localizations.dart';

class FamilyMemberSettingsTile extends StatelessWidget {
  const FamilyMemberSettingsTile({
    required this.person,
    required this.currentUserId,
    required this.familyName,
    super.key,
    this.identifier,
    this.onRemove,
    this.isRemoving = false,
  });
  final PersonEntity person;
  final String currentUserId;
  final String familyName;
  final String? identifier;
  final VoidCallback? onRemove;
  final bool isRemoving;

  bool get isCurrentUser => person.id == currentUserId;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final role = _roleFromString(person.role);
    final (avatarColor, roleColor) = _colorsForRole(role);

    return Container(
      decoration: BoxDecoration(
        color: SandPalette.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusLG),
        border: Border.all(color: SandPalette.sand100),
        boxShadow: const [
          BoxShadow(
            color: SandPalette.shadowSoft,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 18,
              backgroundColor: avatarColor,
              child: Text(
                _initials(person.name ?? ''),
                style: const TextStyle(
                  color: SandPalette.surface,
                  fontWeight: FontWeight.bold,
                  fontSize: AppConstants.fontSizeBodySmall,
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Name and role
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          person.name ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                color: SandPalette.sand700,
                                fontWeight: FontWeight.w700,
                                fontSize: AppConstants.fontSizeBodySmall,
                              ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (isCurrentUser)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: SandPalette.sand100,
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusFull,
                            ),
                          ),
                          child: Text(
                            l.youBadge,
                            style: const TextStyle(
                              color: SandPalette.sand400,
                              fontSize: AppConstants.fontSizeNavLabel,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: roleColor.$1,
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusFull,
                            ),
                          ),
                          child: Text(
                            _roleLabel(role, l),
                            style: TextStyle(
                              color: roleColor.$2,
                              fontSize: AppConstants.fontSizeNavLabel,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            // Remove button (admin-only: hidden when onRemove is null)
            if (!isCurrentUser && onRemove != null)
              SandSemantics(
                identifier:
                    identifier ??
                    PeopleSemanticsIds.memberRemove(person.id ?? ''),
                button: true,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: isRemoving ? null : onRemove,
                    borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: StatusColors.errorSoft,
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusMD,
                        ),
                      ),
                      child: const Icon(
                        Icons.person_remove_rounded,
                        color: StatusColors.error,
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  FamilyMemberRole _roleFromString(String? role) {
    switch (role?.toLowerCase()) {
      case 'admin':
        return FamilyMemberRole.admin;
      case 'parent':
        return FamilyMemberRole.parent;
      case 'child':
        return FamilyMemberRole.child;
      default:
        return FamilyMemberRole.member;
    }
  }

  (Color, (Color, Color)) _colorsForRole(FamilyMemberRole role) {
    switch (role) {
      case FamilyMemberRole.admin:
        return (
          RoleColors.adminAvatar,
          (RoleColors.adminBackground, RoleColors.adminInk),
        );
      case FamilyMemberRole.parent:
        return (
          RoleColors.parentAvatar,
          (RoleColors.parentBackground, RoleColors.parentInk),
        );
      case FamilyMemberRole.child:
        return (
          RoleColors.childAvatar,
          (RoleColors.childBackground, RoleColors.childInk),
        );
      case FamilyMemberRole.member:
        return (
          RoleColors.memberAvatar,
          (RoleColors.memberBackground, RoleColors.memberInk),
        );
    }
  }

  String _roleLabel(FamilyMemberRole role, AppLocalizations l) {
    switch (role) {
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

  String _initials(String value) {
    if (value.isEmpty) return '';
    final words = value.trim().split(RegExp(r'\s+'));
    return words.take(2).map((word) => word[0].toUpperCase()).join();
  }
}
