import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:house_mira_core/local_storage/local_storage_datasource.dart';
import 'package:house_mira_core/router/app_routes.dart';
import 'package:house_mira_core/semantics/semantics_identifiers.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_people/domain/entities/person_entity.dart';
import 'package:house_mira_people/presentation/cubit/people_cubit.dart';
import 'package:house_mira_people/presentation/widgets/add_family_member_card_widget.dart';
import 'package:house_mira_people/presentation/widgets/family_header_widget.dart';
import 'package:house_mira_people/presentation/widgets/family_member_card_widget.dart';
import 'package:house_mira_people/presentation/widgets/invite_code_card_widget.dart';
import 'package:house_mira_core/generated/app_localizations.dart';

class PeopleLoadedWidget extends StatefulWidget {
  const PeopleLoadedWidget({
    required this.people,
    required this.inviteCode,
    required this.familyName,
    required this.storage,
    super.key,
  });
  final List<PersonEntity> people;
  final String inviteCode;
  final String familyName;

  /// Dismissal-flag store, constructor-injected (no GetIt in widgets).
  final LocalStorageDatasource storage;

  @override
  State<PeopleLoadedWidget> createState() => _PeopleLoadedWidgetState();
}

class _PeopleLoadedWidgetState extends State<PeopleLoadedWidget> {
  bool _showInviteCodeCard = true;

  LocalStorageDatasource get _storage => widget.storage;

  @override
  void initState() {
    super.initState();
    unawaited(_loadInviteCodeCardVisibility());
  }

  Future<void> _loadInviteCodeCardVisibility() async {
    try {
      final dismissed = await _storage.getBool(
        'invite_code_card_dismissed_${widget.inviteCode}',
      );
      if (mounted) {
        setState(() => _showInviteCodeCard = !dismissed);
      }
    } on Object catch (_) {
      // Keep the invite-code card visible when the flag store is
      // unavailable: dismissal is best-effort and must never hide the
      // card or crash the view.
      return;
    }
  }

  Future<void> _copyToClipboard(String value, String message) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    _showMessage(message);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  List<Widget> _buildMemberCards(AppLocalizations l) {
    final colors = <FamilyMemberRole, Color>{
      FamilyMemberRole.admin: RoleColors.adminAvatar,
      FamilyMemberRole.parent: RoleColors.parentAvatar,
      FamilyMemberRole.child: RoleColors.childAvatar,
      FamilyMemberRole.member: RoleColors.memberAvatar,
    };

    final cards = <Widget>[];
    for (var i = 0; i < widget.people.length; i++) {
      if (i > 0) cards.add(const SizedBox(height: 10));
      final person = widget.people[i];
      final role = _roleFromString(person.role);
      cards.add(
        FamilyMemberCardWidget(
          key: ValueKey(person.id ?? i),
          identifier: PeopleSemanticsIds.member(person.id ?? 'index-$i'),
          name: person.name ?? '',
          relationship: _relationshipFromRole(person.role, l),
          detail: person.email ?? person.phone ?? '',
          role: role,
          avatarColor: colors[role]!,
        ),
      );
    }
    return cards;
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

  String _relationshipFromRole(String? role, AppLocalizations l) {
    switch (role?.toLowerCase()) {
      case 'admin':
        return l.roleAdmin;
      case 'parent':
        return l.roleParent;
      case 'child':
        return l.roleChild;
      default:
        return l.roleMember;
    }
  }

  void _closeInviteCodeCardClicked() {
    // Best-effort only: a failing flag store must never surface an
    // unhandled async error (matches the load-path comment in
    // [_loadInviteCodeCardVisibility]).
    unawaited(
      _storage
          .setBool(
            'invite_code_card_dismissed_${widget.inviteCode}',
            value: true,
          )
          .then((_) {}, onError: (_) {}),
    );
    setState(() => _showInviteCodeCard = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Semantics(
      identifier: PeopleSemanticsIds.loaded,
      container: true,
      child: ColoredBox(
        color: SandPalette.sand50,
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: () =>
                context.read<PeopleCubit>().getPeople(isRefresh: true),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              children: [
                const FamilyHeaderWidget(),
                const SizedBox(height: 26),
                Text(
                  l.peopleLoadedTheCircle,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: SandPalette.sand700,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l.peopleLoadedMembersCount(
                    widget.people.length,
                    widget.familyName,
                  ),
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: SandPalette.sand400),
                ),
                if (_showInviteCodeCard)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: InviteCodeCardWidget(
                      code: widget.inviteCode,
                      expiresInDays: 6,
                      onCopyPressed: () => _copyToClipboard(
                        widget.inviteCode,
                        l.peopleLoadedInviteCodeCopied,
                      ),
                      onSharePressed: () => _copyToClipboard(
                        AppRoutes.inviteLink(widget.inviteCode) ??
                            widget.inviteCode,
                        l.peopleLoadedInviteLinkCopied,
                      ),
                      onClose: _closeInviteCodeCardClicked,
                    ),
                  ),
                SizedBox(height: _showInviteCodeCard ? 26 : 8),
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.peopleLoadedMembersTitle,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: SandPalette.sand700,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                ..._buildMemberCards(l),
                const SizedBox(height: 12),
                AddFamilyMemberCardWidget(
                  onPressed: () => InvitePeopleRoute(
                    familyName: widget.familyName,
                    inviteCode: widget.inviteCode,
                  ).push(context),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
