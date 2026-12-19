import 'package:aktuel_vitrin_app/design/vitrin_tokens.dart';
import 'package:aktuel_vitrin_app/ui/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Height of a chip or the sort control, from the component spec.
const double _chipHeight = 32;

/// The sort control: 32dp tall, 8 radius, label plus a caret.
///
/// Tapping opens a menu of the given options. It never cycles through them on
/// tap: the user picks, the control does not guess.
class SortButton<T> extends StatelessWidget {
  /// Creates the control.
  const SortButton({
    required this.label,
    required this.options,
    required this.onSelected,
    super.key,
  });

  /// The label of the current sort.
  final String label;

  /// The menu entries, in the order they are offered.
  final List<({T value, String label})> options;

  /// Called with the picked value.
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Center(
        child: PopupMenuButton<T>(
          tooltip: label,
          onSelected: onSelected,
          itemBuilder: (_) => [
            for (final option in options)
              PopupMenuItem<T>(value: option.value, child: Text(option.label)),
          ],
          child: Container(
            height: _chipHeight,
            padding: const EdgeInsetsDirectional.only(start: 12, end: 8),
            decoration: BoxDecoration(
              color: VitrinColors.surface,
              borderRadius: Radii.sm8,
              border: Border.all(color: VitrinColors.line),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: VitrinType.label.copyWith(color: VitrinColors.muted, fontSize: 12),
                ),
                const Icon(Icons.arrow_drop_down, size: 18, color: VitrinColors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
