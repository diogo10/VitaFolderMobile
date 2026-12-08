import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:house_mira_core/config/build_flags.dart';
import 'package:house_mira_core/router/app_routes.dart';
import 'package:house_mira_core/semantics/semantics_identifiers.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/subscriptions/usage_limits.dart';
import 'package:house_mira_core/widgets/sand/sand_primary_button.dart';
import 'package:house_mira_core/widgets/sand/sand_semantics.dart';
import 'package:house_mira_core/widgets/sand/sand_tappable.dart';
import 'package:house_mira_reminders/application/reminder_notification_service.dart';
import 'package:house_mira_reminders/domain/entities/reminder_entity.dart';
import 'package:house_mira_reminders/domain/entities/reminder_lead_time.dart';
import 'package:house_mira_reminders/domain/entities/reminder_type.dart';
import 'package:house_mira_reminders/domain/utils/reminder_date_utils.dart';
import 'package:house_mira_reminders/presentation/cubit/create_reminder_cubit.dart';
import 'package:house_mira_reminders/presentation/cubit/create_reminder_state.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:permission_handler/permission_handler.dart';

class CreateReminderScreen extends StatefulWidget {
  const CreateReminderScreen({
    super.key,
    this.initialType,
    this.reminder,
    this.notificationService,
    this.onSaved,
  });
  final ReminderType? initialType;
  final ReminderEntity? reminder;
  final IReminderNotificationService? notificationService;

  /// Refreshes the visited lists after a save. Wired by the route builder to
  /// `TabRefreshCoordinator.refreshAfterReminderSave`; `null` until a tab
  /// has been visited, in which case there is nothing to refresh.
  final void Function()? onSaved;

  @override
  State<CreateReminderScreen> createState() => _CreateReminderScreenState();
}

class _CreateReminderScreenState extends State<CreateReminderScreen> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late ReminderType _selectedType;
  String _repeatRule = 'never';
  DateTime? _dueDate;
  TimeOfDay? _dueTime;
  bool _notifyEnabled = false;
  ReminderLeadTime _leadTime = ReminderLeadTime.defaultLeadTime;
  bool _canSave = false;

  /// Deterministic input path for e2e builds: tapping the date/time fields
  /// applies a time relative to the device clock instead of opening the
  /// platform picker. A relative offset keeps the test independent of the
  /// device timezone and of the month boundary.
  static const _e2eDueDateOffset = Duration(days: 2);
  static const _e2eDueTime = TimeOfDay(hour: 9, minute: 0);

  final Map<ReminderType, IconData> _typeIcons = {
    ReminderType.renewal: Icons.refresh_rounded,
    ReminderType.appointment: Icons.calendar_month_rounded,
    ReminderType.vaccine: Icons.vaccines_rounded,
    ReminderType.reimbursement: Icons.receipt_long_rounded,
    ReminderType.birthday: Icons.cake_rounded,
    ReminderType.chores: Icons.cleaning_services_rounded,
    ReminderType.custom: Icons.star_rounded,
  };

  final Map<ReminderType, Color> _typeColors = {
    ReminderType.renewal: ReminderTypeColors.renewal500,
    ReminderType.appointment: ReminderTypeColors.appts500,
    ReminderType.vaccine: ReminderTypeColors.vaccine500,
    ReminderType.reimbursement: ReminderTypeColors.reimb500,
    ReminderType.birthday: ReminderTypeColors.bday500,
    ReminderType.chores: ReminderTypeColors.chores500,
    ReminderType.custom: ReminderTypeColors.custom500,
  };

  @override
  void initState() {
    super.initState();
    final reminder = widget.reminder;
    if (reminder != null) {
      _titleController.text = reminder.title;
      _bodyController.text = reminder.body;
      _selectedType = reminder.type;
      _repeatRule = reminder.repeatRule;
      final parsed = _parseDueDate(reminder.dueDate);
      _dueDate = parsed;
      _dueTime = parsed == null ? null : TimeOfDay.fromDateTime(parsed);
      final cubit = context.read<CreateReminderCubit>();
      final prefsService =
          widget.notificationService ?? cubit.notificationService;
      unawaited(
        prefsService.getReminderNotification(reminder.id).then((prefs) {
          if (!mounted) return;
          setState(() {
            _notifyEnabled = prefs.enabled;
            _leadTime = prefs.leadTime;
          });
        }),
      );
    } else {
      _selectedType = widget.initialType ?? ReminderType.custom;
    }
    _canSave = _titleController.text.trim().isNotEmpty;
    _titleController.addListener(_refreshCanSave);
  }

  /// The only required field is the title, so the save action stays disabled
  /// until it holds non-blank text. Keeping this in sync on every keystroke
  /// gives the user immediate feedback instead of revealing the validator
  /// only after a tap.
  void _refreshCanSave() {
    final canSave = _titleController.text.trim().isNotEmpty;
    if (canSave == _canSave || !mounted) return;
    setState(() => _canSave = canSave);
  }

  bool get _isEditing => widget.reminder != null;

  CreateReminderCubit get _editorCubit => context.read<CreateReminderCubit>();

  Future<void> _checkNotificationPermission() async {
    final cubit = _editorCubit;
    var granted = false;
    try {
      granted = await cubit.hasSystemPermission();
      if (!granted) {
        granted = await cubit.requestSystemPermission();
      }
    } on Object catch (_) {
      granted = false;
    }
    if (!mounted) return;
    final l = AppLocalizations.of(context)!;
    if (!granted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l.createReminderNotifyDisabledMessage),
            action: SnackBarAction(
              label: l.createReminderNotifyOpenSettings,
              onPressed: openAppSettings,
            ),
          ),
        );
      return;
    }
    // Notifications allowed: without exact alarms Android may delay alerts
    // significantly, so point the user to the system setting once.
    var exact = true;
    try {
      exact = await cubit.canScheduleExactAlarms();
    } on Object catch (_) {
      exact = true;
    }
    if (!exact && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l.createReminderNotifyExactAlarmMessage),
            action: SnackBarAction(
              label: l.createReminderNotifyOpenSettings,
              onPressed: () async {
                await cubit.requestExactAlarmPermission();
              },
            ),
          ),
        );
    }
  }

  SnackBar _saveSnackBar({
    required AppLocalizations l,
    required bool notificationsBlocked,
    required bool timePassed,
    required bool inexact,
    required bool isUpdate,
  }) {
    if (timePassed) {
      return SnackBar(
        content: Text(
          isUpdate
              ? l.createReminderNotifyUpdatedTimePassed
              : l.createReminderNotifySavedTimePassed,
        ),
      );
    }
    if (inexact) {
      return SnackBar(
        content: Text(
          isUpdate
              ? l.createReminderNotifyUpdatedInexact
              : l.createReminderNotifySavedInexact,
        ),
        action: SnackBarAction(
          label: l.createReminderNotifyOpenSettings,
          onPressed: openAppSettings,
        ),
      );
    }
    if (notificationsBlocked) {
      return SnackBar(
        content: Text(
          isUpdate
              ? l.createReminderNotifyUpdatedWithoutPermission
              : l.createReminderNotifySavedWithoutPermission,
        ),
        action: SnackBarAction(
          label: l.createReminderNotifyOpenSettings,
          onPressed: openAppSettings,
        ),
      );
    }
    return SnackBar(
      content: Text(
        isUpdate
            ? l.createReminderUpdatedMessage
            : l.createReminderSuccessMessage,
      ),
    );
  }

  DateTime? _parseDueDate(String dueDate) =>
      ReminderDateUtils.parseDueDate(dueDate);

  @override
  void dispose() {
    _titleController
      ..removeListener(_refreshCanSave)
      ..dispose();
    _bodyController.dispose();
    super.dispose();
  }

  String _typeLabel(ReminderType type, AppLocalizations l) {
    switch (type) {
      case ReminderType.renewal:
        return l.createReminderTypeRenewal;
      case ReminderType.appointment:
        return l.createReminderTypeAppointment;
      case ReminderType.vaccine:
        return l.createReminderTypeVaccine;
      case ReminderType.reimbursement:
        return l.createReminderTypeReimbursement;
      case ReminderType.birthday:
        return l.createReminderTypeBirthday;
      case ReminderType.chores:
        return l.createReminderTypeChores;
      case ReminderType.custom:
        return l.createReminderTypeCustom;
    }
  }

  String _formatTime(TimeOfDay time) {
    return MaterialLocalizations.of(context).formatTimeOfDay(time);
  }

  Future<void> _pickDueDate() async {
    if (BuildFlags.e2eMode) {
      setState(
        () => _dueDate = _mergeDateTime(
          DateTime.now().add(_e2eDueDateOffset),
          _dueTime,
        ),
      );
      return;
    }
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) {
      setState(() => _dueDate = _mergeDateTime(picked, _dueTime));
    }
  }

  Future<void> _pickDueTime() async {
    if (BuildFlags.e2eMode) {
      setState(() {
        _dueTime = _e2eDueTime;
        _dueDate = _mergeDateTime(
          _dueDate ?? DateTime.now().add(_e2eDueDateOffset),
          _dueTime,
        );
      });
      return;
    }
    final picked = await showTimePicker(
      context: context,
      initialTime: _dueTime ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) {
      setState(() {
        _dueTime = picked;
        _dueDate = _mergeDateTime(_dueDate ?? DateTime.now(), picked);
      });
    }
  }

  DateTime? _mergeDateTime(DateTime date, TimeOfDay? time) {
    // A date without a time means "morning": default to 09:00 instead of
    // midnight so lead-time subtraction stays on the same day.
    final resolved = time ?? const TimeOfDay(hour: 9, minute: 0);
    return DateTime(
      date.year,
      date.month,
      date.day,
      resolved.hour,
      resolved.minute,
    );
  }

  // The create-reminder route only provides its editor cubit; the tab
  // cubits live in their own StatefulShellBranch subtrees. The route builder
  // injects [onSaved], which refreshes only visited tabs — unvisited tabs
  // stay unbuilt and load on first visit instead.
  void _refreshLists() {
    widget.onSaved?.call();
  }

  Future<void> _onSave() async {
    final cubit = context.read<CreateReminderCubit>();
    if (!_canSave) return;
    if (!cubit.authService.isLoggedIn()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.needToBeLoggedIn)),
      );
      return;
    }

    if (_formKey.currentState?.validate() ?? false) {
      final reminder = widget.reminder;
      if (reminder != null) {
        await cubit.updateReminder(
          reminder: reminder,
          title: _titleController.text.trim(),
          body: _bodyController.text.trim(),
          type: _selectedType,
          dueDate: _dueDate,
          repeatRule: _repeatRule,
          notifyEnabled: _notifyEnabled,
          leadTime: _leadTime,
        );
      } else {
        await cubit.createReminder(
          title: _titleController.text.trim(),
          body: _bodyController.text.trim(),
          type: _selectedType,
          dueDate: _dueDate,
          repeatRule: _repeatRule,
          notifyEnabled: _notifyEnabled,
          leadTime: _leadTime,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: SandPalette.sand50,
      body: BlocConsumer<CreateReminderCubit, CreateReminderState>(
        listener: (context, state) async {
          if (state is CreateReminderSuccess) {
            if (!context.mounted) return;
            _refreshLists();
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                _saveSnackBar(
                  l: l,
                  notificationsBlocked:
                      _notifyEnabled &&
                      !state.notificationArmed &&
                      !state.notificationTimePassed,
                  timePassed: _notifyEnabled && state.notificationTimePassed,
                  inexact:
                      _notifyEnabled &&
                      state.notificationArmed &&
                      state.notificationInexact,
                  isUpdate: false,
                ),
              );
            context.pop();
          }
          if (state is UpdatedReminderSuccess) {
            if (!context.mounted) return;
            _refreshLists();
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                _saveSnackBar(
                  l: l,
                  notificationsBlocked:
                      _notifyEnabled &&
                      !state.notificationArmed &&
                      !state.notificationTimePassed,
                  timePassed: _notifyEnabled && state.notificationTimePassed,
                  inexact:
                      _notifyEnabled &&
                      state.notificationArmed &&
                      state.notificationInexact,
                  isUpdate: true,
                ),
              );
            context.pop();
          }
          if (state is CreateReminderError) {
            // Coded errors map to their localized string; anything else
            // (including a raw `message` from the data layer) falls back to
            // the generic error so untyped English never reaches the UI.
            final message = switch (state.code) {
              CreateReminderErrorCode.noFamily => l.createReminderErrorNoFamily,
              CreateReminderErrorCode.authRequired =>
                l.createReminderErrorAuthRequired,
              CreateReminderErrorCode.notAllowed =>
                l.createReminderErrorUpdateBlocked,
              CreateReminderErrorCode.limitReached =>
                l.createReminderErrorLimitReached(
                  UsageLimits.freeRemindersLimit,
                ),
              _ => l.createReminderErrorGeneric,
            };
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(message),
                  action: state.code == CreateReminderErrorCode.limitReached
                      ? SnackBarAction(
                          label: l.limitReachedUpgrade,
                          onPressed: () => context.push(AppRoutes.paywall),
                        )
                      : null,
                ),
              );
          }
        },
        builder: (context, state) {
          final isLoading = state is CreateReminderLoading;

          return SafeArea(
            child: Column(
              children: [
                _buildHeader(l),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          _buildTitleField(l),
                          const SizedBox(height: 24),
                          _buildDescriptionField(l),
                          const SizedBox(height: 24),
                          _buildTypeChips(l),
                          const SizedBox(height: 24),
                          _buildDateTimeFields(l),
                          const SizedBox(height: 24),
                          _buildNotifySection(l),
                          const SizedBox(height: 24),
                          _buildRepeatSelector(l),
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ),
                ),
                _buildSaveButton(l, isLoading),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: const BoxDecoration(
        color: SandPalette.sand50,
        boxShadow: [
          BoxShadow(
            color: SandPalette.shadowSoft,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Material(
            color: Colors.transparent,
            child: SandSemantics(
              identifier: RemindersSemanticsIds.editorBack,
              button: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppConstants.radiusLG),
                onTap: () => context.pop(),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: SandPalette.surface,
                    borderRadius: BorderRadius.circular(AppConstants.radiusLG),
                    border: Border.all(color: SandPalette.sand300),
                  ),
                  child: const Icon(
                    Icons.chevron_left_rounded,
                    color: SandPalette.sand600,
                    size: 24,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              _isEditing ? l.createReminderTitleEdit : l.createReminderTitle,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: AppConstants.fontSizeSectionTitle,
                color: SandPalette.sand700,
              ),
            ),
          ),
          const SizedBox(width: 56),
        ],
      ),
    );
  }

  Widget _buildTitleField(AppLocalizations l) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.createReminderTitleLabel,
          style: const TextStyle(
            color: SandPalette.sand500,
            fontSize: AppConstants.fontSizeBodySmall,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          identifier: RemindersSemanticsIds.editorTitle,
          textField: true,
          label: l.createReminderTitleLabel,
          child: TextFormField(
            controller: _titleController,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(
              color: SandPalette.sand700,
              fontWeight: FontWeight.w600,
              fontSize: AppConstants.fontSizeBodyLarge,
            ),
            decoration: InputDecoration(
              hintText: l.createReminderTitleHint,
              hintStyle: const TextStyle(
                color: SandPalette.sand400,
                fontWeight: FontWeight.normal,
              ),
              filled: true,
              fillColor: SandPalette.sand200,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
                borderSide: const BorderSide(color: SandPalette.sand300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
                borderSide: const BorderSide(color: SandPalette.sand300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
                borderSide: const BorderSide(
                  color: SandPalette.sand500,
                  width: 2,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
                borderSide: const BorderSide(
                  color: StatusColors.error,
                  width: 2,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
                borderSide: const BorderSide(
                  color: StatusColors.error,
                  width: 2,
                ),
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return l.createReminderTitleRequired;
              }
              return null;
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionField(AppLocalizations l) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${l.createReminderBodyLabel} (${l.createReminderOptional})',
          style: const TextStyle(
            color: SandPalette.sand500,
            fontSize: AppConstants.fontSizeBodySmall,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          identifier: RemindersSemanticsIds.editorBody,
          textField: true,
          label: l.createReminderBodyLabel,
          child: TextFormField(
            controller: _bodyController,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: SandPalette.sand600,
              fontSize: AppConstants.fontSizeBodyLarge,
            ),
            decoration: InputDecoration(
              hintText: l.createReminderBodyHint,
              hintStyle: const TextStyle(color: SandPalette.sand400),
              filled: true,
              fillColor: SandPalette.sand200,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
                borderSide: const BorderSide(color: SandPalette.sand300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
                borderSide: const BorderSide(color: SandPalette.sand300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
                borderSide: const BorderSide(
                  color: SandPalette.sand500,
                  width: 2,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTypeChips(AppLocalizations l) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.createReminderTypeLabel,
          style: const TextStyle(
            color: SandPalette.sand500,
            fontSize: AppConstants.fontSizeBodySmall,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: ReminderType.values.map((type) {
            final isSelected = _selectedType == type;
            final color = _typeColors[type] ?? SandPalette.sand500;
            return SandTappable(
              identifier: RemindersSemanticsIds.type(type.name),
              selected: isSelected,
              onTap: () => setState(() => _selectedType = type),
              borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? color : SandPalette.surface,
                  borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
                  border: Border.all(
                    color: isSelected ? color : SandPalette.sand300,
                    width: 2,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _typeIcons[type] ?? Icons.star_rounded,
                      size: 16,
                      color: isSelected ? SandPalette.surface : color,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _typeLabel(type, l),
                      style: TextStyle(
                        color: isSelected
                            ? SandPalette.surface
                            : SandPalette.sand600,
                        fontWeight: FontWeight.w600,
                        fontSize: AppConstants.fontSizeBodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDateTimeFields(AppLocalizations l) {
    return Row(
      children: [
        Expanded(flex: 3, child: _buildDateField(l)),
        const SizedBox(width: 12),
        Expanded(flex: 2, child: _buildTimeField(l)),
      ],
    );
  }

  Widget _buildDateField(AppLocalizations l) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.createReminderDueDateLabel,
          style: const TextStyle(
            color: SandPalette.sand500,
            fontSize: AppConstants.fontSizeBodySmall,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        SandTappable(
          identifier: RemindersSemanticsIds.editorDate,
          onTap: _pickDueDate,
          borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: SandPalette.sand200,
              borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
              border: Border.all(color: SandPalette.sand300),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 20,
                  color: SandPalette.sand400,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _dueDate == null
                        ? l.createReminderDueDateLabel
                        : '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _dueDate == null
                          ? SandPalette.sand400
                          : SandPalette.sand700,
                      fontSize: AppConstants.fontSizeBodyMedium,
                      fontWeight: _dueDate == null
                          ? FontWeight.normal
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeField(AppLocalizations l) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.createReminderTimeLabel,
          style: const TextStyle(
            color: SandPalette.sand500,
            fontSize: AppConstants.fontSizeBodySmall,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        SandTappable(
          identifier: RemindersSemanticsIds.editorTime,
          onTap: _pickDueTime,
          borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: SandPalette.sand200,
              borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
              border: Border.all(color: SandPalette.sand300),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.access_time_rounded,
                  size: 20,
                  color: SandPalette.sand400,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _dueTime == null
                        ? l.createReminderTimeLabel
                        : _formatTime(_dueTime!),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _dueTime == null
                          ? SandPalette.sand400
                          : SandPalette.sand700,
                      fontSize: AppConstants.fontSizeBodyMedium,
                      fontWeight: _dueTime == null
                          ? FontWeight.normal
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _leadLabel(ReminderLeadTime lead, AppLocalizations l) {
    switch (lead) {
      case ReminderLeadTime.atTime:
        return l.createReminderNotifyAtTime;
      case ReminderLeadTime.fifteenMinutes:
        return l.createReminderNotify15Min;
      case ReminderLeadTime.oneHour:
        return l.createReminderNotify1Hour;
      case ReminderLeadTime.oneDay:
        return l.createReminderNotify1Day;
    }
  }

  Widget _buildNotifySection(AppLocalizations l) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.createReminderNotifyTitle,
          style: const TextStyle(
            color: SandPalette.sand500,
            fontSize: AppConstants.fontSizeBodySmall,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        // Material (not a coloured Container) so the tile's ink splashes paint
        // on the nearest Material ancestor instead of being hidden by a
        // DecoratedBox background.
        Material(
          color: SandPalette.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
            side: const BorderSide(color: SandPalette.sand300),
          ),
          clipBehavior: Clip.antiAlias,
          child: SandSemantics(
            identifier: RemindersSemanticsIds.editorNotify,
            child: SwitchListTile(
              value: _notifyEnabled,
              onChanged: (value) async {
                setState(() => _notifyEnabled = value);
                if (value) await _checkNotificationPermission();
              },
              title: Text(
                l.createReminderNotifyToggle,
                style: const TextStyle(
                  color: SandPalette.sand700,
                  fontWeight: FontWeight.w600,
                  fontSize: AppConstants.fontSizeBodyMedium,
                ),
              ),
              secondary: Icon(
                _notifyEnabled
                    ? Icons.notifications_active_rounded
                    : Icons.notifications_outlined,
                color: SandPalette.sand500,
              ),
              activeTrackColor: SandPalette.sand500,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
              ),
            ),
          ),
        ),
        if (_notifyEnabled) ...[
          const SizedBox(height: 12),
          if (_dueDate == null)
            Text(
              l.createReminderNotifyNoDateHint,
              style: const TextStyle(
                color: SandPalette.sand400,
                fontSize: AppConstants.fontSizeBodySmall,
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ReminderLeadTime.values.map((lead) {
                final isSelected = _leadTime == lead;
                return SandSemantics(
                  identifier: RemindersSemanticsIds.leadTime(lead.name),
                  selected: isSelected,
                  child: ChoiceChip(
                    label: Text(_leadLabel(lead, l)),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _leadTime = lead),
                    selectedColor: SandPalette.sand500,
                    backgroundColor: SandPalette.surface,
                    labelStyle: TextStyle(
                      color: isSelected
                          ? SandPalette.surface
                          : SandPalette.sand600,
                      fontWeight: FontWeight.w600,
                      fontSize: AppConstants.fontSizeBodySmall,
                    ),
                    side: BorderSide(
                      color: isSelected
                          ? SandPalette.sand500
                          : SandPalette.sand300,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusLG,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
        ],
      ],
    );
  }

  Widget _buildRepeatSelector(AppLocalizations l) {
    final repeatOptions = [
      ('never', l.createReminderRepeatNever),
      ('daily', l.createReminderRepeatDaily),
      ('weekly', l.createReminderRepeatWeekly),
      ('monthly', l.createReminderRepeatMonthly),
      ('yearly', l.createReminderRepeatYearly),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.createReminderRepeatRuleLabel,
          style: const TextStyle(
            color: SandPalette.sand500,
            fontSize: AppConstants.fontSizeBodySmall,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: SandPalette.sand200,
            borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
          ),
          child: Row(
            children: repeatOptions.map((option) {
              final isSelected = _repeatRule == option.$1;
              return Expanded(
                child: SandTappable(
                  identifier: RemindersSemanticsIds.repeatOption(option.$1),
                  selected: isSelected,
                  onTap: () => setState(() => _repeatRule = option.$1),
                  borderRadius: BorderRadius.circular(AppConstants.radiusLG),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? SandPalette.sand500
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusLG,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        option.$2,
                        style: TextStyle(
                          color: isSelected
                              ? SandPalette.surface
                              : SandPalette.sand500,
                          fontSize: AppConstants.fontSizeBodySmall,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton(AppLocalizations l, bool isLoading) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            SandPalette.sand50.withValues(alpha: 0),
            SandPalette.sand50,
            SandPalette.sand50,
          ],
        ),
      ),
      child: SafeArea(
        top: false,
        child: SandPrimaryButton(
          identifier: RemindersSemanticsIds.editorSave,
          label: _isEditing
              ? l.createReminderSaveButtonEdit
              : l.createReminderSaveButton,
          icon: Icons.check_rounded,
          isLoading: isLoading,
          onPressed: isLoading || !_canSave ? null : _onSave,
        ),
      ),
    );
  }
}
