import 'package:aktuel_vitrin_app/app/app.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Entry point: one provider scope for the whole app.
void main() {
  runApp(const ProviderScope(child: AktuelVitrinApp()));
}
