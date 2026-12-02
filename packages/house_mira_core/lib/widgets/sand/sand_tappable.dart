import 'package:flutter/material.dart';
import 'package:house_mira_core/widgets/sand/sand_semantics.dart';

/// A transparent material tap target carrying [SandSemantics] metadata.
///
/// Use it for custom controls whose visuals live in [child]: it supplies the
/// [InkWell], the splash shape ([borderRadius]) and one merged semantics node
/// with a stable [identifier], a [button] role and an optional [value].
class SandTappable extends StatelessWidget {
  const SandTappable({
    required this.child,
    super.key,
    this.onTap,
    this.identifier,
    this.value,
    this.label,
    this.borderRadius,
    this.button = true,
    this.enabled,
    this.selected,
  });

  /// The visible content below this widget in the tree.
  final Widget child;

  /// Called when the tap target is tapped; `null` disables it.
  final VoidCallback? onTap;

  /// Stable identifier used by the device e2e suite.
  final String? identifier;

  /// Optional accessible value, for example the selected option name.
  final String? value;

  /// Optional accessible label for widgets that do not already provide one.
  final String? label;

  /// Shape of the ink splash.
  final BorderRadius? borderRadius;

  /// Whether the merged node should be announced as a button.
  final bool button;

  /// Whether the node is enabled; defaults to whether [onTap] is set.
  final bool? enabled;

  /// Whether the node is selected; `null` keeps the child's own value.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    return SandSemantics(
      identifier: identifier,
      button: button,
      value: value,
      label: label,
      enabled: enabled ?? onTap != null,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(onTap: onTap, borderRadius: borderRadius, child: child),
      ),
    );
  }
}
