import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// `find.byTooltip` for the app's `material_ui` widgets.
///
/// flutter_test's `byTooltip` reads a tooltip's own message only for the
/// `Tooltip` class from `package:flutter/material.dart`. The app now builds
/// `material_ui`'s `Tooltip`, a different class, so a tooltip with
/// `excludeFromSemantics: true` (no semantics tooltip to fall back on) is
/// never found. This applies the same matching to `material_ui`'s `Tooltip`
/// and to `RawTooltip`, and otherwise behaves like `byTooltip`. It does not
/// match a `flutter/material` `Tooltip` built with `excludeFromSemantics`;
/// use `find.byTooltip` for those.
extension MaterialUiTooltipFinder on CommonFinders {
  Finder tooltip(Pattern message, {bool skipOffstage = true}) {
    bool matches(String text) =>
        message is RegExp ? message.hasMatch(text) : text == message;
    return byWidgetPredicate((widget) {
      if (widget is Tooltip) {
        final text = widget.message ?? widget.richMessage!.toPlainText();
        if ((widget.excludeFromSemantics ?? false) || text.isEmpty) {
          return matches(text);
        }
      }
      return widget is RawTooltip && matches(widget.semanticsTooltip ?? '');
    }, skipOffstage: skipOffstage);
  }
}
