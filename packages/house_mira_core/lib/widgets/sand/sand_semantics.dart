import 'package:flutter/material.dart';

/// Adds a stable accessibility identity to a custom widget.
///
/// Custom controls built from [InkWell], [GestureDetector] or decorated
/// containers do not expose a first-class identifier. Wrapping them here keeps
/// the [identifier], the [button] role and the optional [value] on one merged
/// semantics node, so a device e2e runner can find and activate the same
/// element a screen reader announces.
///
/// When no semantics property is supplied the child is returned unchanged.
class SandSemantics extends StatelessWidget {
  const SandSemantics({
    required this.child,
    super.key,
    this.identifier,
    this.button = false,
    this.value,
    this.label,
    this.enabled,
    this.selected,
  });

  /// The widget below this widget in the tree.
  final Widget child;

  /// Stable identifier used by the device e2e suite.
  final String? identifier;

  /// Whether the merged node should be announced as a button.
  final bool button;

  /// Optional accessible value, for example the selected filter name.
  final String? value;

  /// Optional accessible label for widgets that do not already provide one.
  final String? label;

  /// Whether the node is enabled; `null` keeps the child's own value.
  final bool? enabled;

  /// Whether the node is selected; `null` keeps the child's own value.
  final bool? selected;

  bool get _hasSemantics =>
      identifier != null ||
      button ||
      value != null ||
      label != null ||
      enabled != null ||
      selected != null;

  @override
  Widget build(BuildContext context) {
    if (!_hasSemantics) return child;

    return MergeSemantics(
      child: Semantics(
        identifier: identifier,
        button: button,
        value: value,
        label: label,
        enabled: enabled,
        selected: selected,
        child: child,
      ),
    );
  }
}
