import 'package:aktuel_vitrin_app/design/vitrin_tokens.dart';
import 'package:aktuel_vitrin_app/ui/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Touch height. Material wants 48 even when the chip draws at 32.
const double _touchHeight = 48;

/// A single line of filter chips: 32dp tall, 8 apart, 16 at the edges, never
/// wraps and never grows.
class ChipBar extends StatelessWidget {
  /// Creates a bar over [children].
  const ChipBar({required this.children, super.key});

  /// The chips, left to right.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _touchHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
        itemCount: children.length,
        separatorBuilder: (_, _) => const SizedBox(width: Insets.sm),
        itemBuilder: (_, index) => children[index],
      ),
    );
  }
}

/// One chip of a [ChipBar]: pill, 32dp, 12 inline padding.
///
/// Unselected is a plain surface with a hairline border; selected fills with
/// lime and switches the label to 12/700 in green.
class VitrinChip extends StatelessWidget {
  /// Creates a chip.
  const VitrinChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    super.key,
  });

  /// The chip's text.
  final String label;

  /// Whether the chip is the active one.
  final bool selected;

  /// Called when the chip is tapped.
  final VoidCallback onTap;

  /// Optional leading icon.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final style = VitrinType.label.copyWith(
      fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
      color: selected ? VitrinColors.green : VitrinColors.muted,
      fontSize: 12,
    );
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Center(
        child: Material(
          color: selected ? VitrinColors.lime : VitrinColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: Radii.pill,
            side: BorderSide(color: selected ? VitrinColors.lime : VitrinColors.line),
          ),
          child: InkWell(
            borderRadius: Radii.pill,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 16, color: style.color),
                    const SizedBox(width: 6),
                  ],
                  Text(label, style: style),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
