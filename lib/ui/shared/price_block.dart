import 'package:aktuel_vitrin_app/design/vitrin_tokens.dart';
import 'package:aktuel_vitrin_app/ui/design/tokens.dart';
import 'package:aktuel_vitrin_app/ui/shared/bidi.dart';
import 'package:aktuel_vitrin_app/ui/shared/price_format.dart';
import 'package:material_ui/material_ui.dart';

enum _PriceSize { compact, large, row }

/// The price of an offer, in the three sizes the design uses.
///
/// Always the same order and the same parts: the current price first, the old
/// price struck through beside it, the unit price under, and the savings chip
/// last. A block never shows the old price alone.
class PriceBlock extends StatelessWidget {
  /// Card size: current price at `title`, old price beside it.
  const PriceBlock.compact({
    required this.price,
    this.oldPrice,
    this.unitPrice,
    this.savingsLabel,
    super.key,
  }) : _size = _PriceSize.compact;

  /// Product page size: current price at 24/700.
  const PriceBlock.large({
    required this.price,
    this.oldPrice,
    this.unitPrice,
    this.savingsLabel,
    super.key,
  }) : _size = _PriceSize.large;

  /// List-row size: one line, current price then the old one.
  const PriceBlock.row({
    required this.price,
    this.oldPrice,
    this.unitPrice,
    this.savingsLabel,
    super.key,
  }) : _size = _PriceSize.row;

  /// The current price.
  final double price;

  /// The price before the discount, when the source published one.
  final double? oldPrice;

  /// Price per unit and its label, when the source published one.
  final ({double value, String unit})? unitPrice;

  /// Already-localized savings text, shown in the lime chip when present.
  final String? savingsLabel;

  final _PriceSize _size;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final current = switch (_size) {
      _PriceSize.compact => VitrinType.title.copyWith(color: VitrinColors.green),
      _PriceSize.large => VitrinType.title.copyWith(
        color: VitrinColors.green,
        fontSize: 24,
        fontWeight: FontWeight.w700,
      ),
      _PriceSize.row => VitrinType.bodyStrong.copyWith(color: VitrinColors.green),
    };
    final old = switch (_size) {
      _PriceSize.row => VitrinType.caption.copyWith(
        decoration: TextDecoration.lineThrough,
        color: VitrinColors.muted,
      ),
      _ => VitrinType.label.copyWith(
        decoration: TextDecoration.lineThrough,
        color: VitrinColors.muted,
      ),
    };
    final priceText = Text(
      Bidi.isolate(PriceFormat.format(price, locale)),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: current,
    );
    final oldText = oldPrice == null
        ? null
        : Text(
            Bidi.isolate(PriceFormat.format(oldPrice!, locale)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: old,
          );

    if (_size == _PriceSize.row) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          priceText,
          if (oldText != null) ...[const SizedBox(width: 8), Flexible(child: oldText)],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Flexible(child: priceText),
            if (oldText != null) ...[const SizedBox(width: 6), Flexible(child: oldText)],
          ],
        ),
        if (unitPrice != null) ...[
          const SizedBox(height: 2),
          Text(
            Bidi.isolate(PriceFormat.perUnit(unitPrice!.value, unitPrice!.unit, locale)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: VitrinType.caption,
          ),
        ],
        if (savingsLabel != null) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: const BoxDecoration(color: VitrinColors.limeSoft, borderRadius: Radii.sm8),
            child: Text(
              savingsLabel!,
              style: VitrinType.badge.copyWith(color: VitrinColors.limeInk),
            ),
          ),
        ],
      ],
    );
  }
}
