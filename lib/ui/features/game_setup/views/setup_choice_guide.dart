import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_strings.dart';
import '../../../core/panels/lounge_medallion.dart';
import '../../../core/theme/lounge_tokens.dart';

/// One option in a [showSetupChoiceGuide] sheet.
class SetupGuideEntry<T> {
  /// Creates a guide entry.
  const SetupGuideEntry({
    required this.value,
    required this.icon,
    required this.name,
    required this.tagline,
    required this.traits,
  });

  /// The setup value this entry selects.
  final T value;

  /// Medallion icon for the option.
  final IconData icon;

  /// The option's name, as the choice labels it.
  final String name;

  /// One-line summary.
  final String tagline;

  /// The concrete differences, one line each.
  final List<String> traits;
}

/// Opens a sheet that sets every option of one setup choice side by side,
/// so a player can see what each level actually changes before picking it.
///
/// Tapping an option closes the sheet and returns its value; dismissing the
/// sheet returns null and leaves the choice alone.
Future<T?> showSetupChoiceGuide<T>({
  required BuildContext context,
  required String title,
  required String intro,
  required List<SetupGuideEntry<T>> entries,
  required T selected,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: LoungeTokens.panel,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(LoungeTokens.radiusPanel),
      ),
    ),
    builder: (context) => _SetupChoiceGuide<T>(
      title: title,
      intro: intro,
      entries: entries,
      selected: selected,
    ),
  );
}

class _SetupChoiceGuide<T> extends StatelessWidget {
  const _SetupChoiceGuide({
    required this.title,
    required this.intro,
    required this.entries,
    required this.selected,
  });

  final String title;
  final String intro;
  final List<SetupGuideEntry<T>> entries;
  final T selected;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.86;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(
          LoungeTokens.space5,
          0,
          LoungeTokens.space5,
          LoungeTokens.space6,
        ),
        children: [
          Text(title, style: LoungeTokens.heading),
          const SizedBox(height: LoungeTokens.space2),
          Text(intro, style: LoungeTokens.bodyMuted),
          const SizedBox(height: LoungeTokens.space4),
          for (final entry in entries) ...[
            _GuideEntryCard<T>(
              entry: entry,
              isSelected: entry.value == selected,
              onTap: () => Navigator.of(context).pop(entry.value),
            ),
            const SizedBox(height: LoungeTokens.space3),
          ],
        ],
      ),
    );
  }
}

class _GuideEntryCard<T> extends StatelessWidget {
  const _GuideEntryCard({
    required this.entry,
    required this.isSelected,
    required this.onTap,
  });

  final SetupGuideEntry<T> entry;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final radius = BorderRadius.circular(LoungeTokens.radiusPanel);
    // The chosen option reads as picked (sand edge, lit medallion); the
    // others stay quiet so the comparison is the content, not the chrome.
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Ink(
            decoration: loungeLitPanel(
              strength: isSelected ? 0.12 : 0.04,
              edge: isSelected
                  ? LoungeTokens.stateSelected.withValues(alpha: 0.75)
                  : LoungeTokens.line.withValues(alpha: 0.18),
            ).copyWith(boxShadow: LoungeTokens.elevationL2),
            padding: const EdgeInsets.all(LoungeTokens.space4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: LoungeMedallion(
                    icon: entry.icon,
                    size: 36,
                    tone: isSelected
                        ? LoungeMedallionTone.lit
                        : LoungeMedallionTone.lacquer,
                  ),
                ),
                const SizedBox(width: LoungeTokens.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              entry.name,
                              style: LoungeTokens.heading.copyWith(
                                fontSize: 16,
                              ),
                            ),
                          ),
                          if (isSelected)
                            _SelectedPill(label: strings.setupGuideSelected),
                        ],
                      ),
                      const SizedBox(height: LoungeTokens.space1),
                      Text(entry.tagline, style: LoungeTokens.body),
                      const SizedBox(height: LoungeTokens.space2),
                      for (final trait in entry.traits)
                        Padding(
                          padding: const EdgeInsets.only(
                            top: LoungeTokens.space1,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 7),
                                child: Icon(
                                  Icons.circle,
                                  size: 5,
                                  color: LoungeTokens.line,
                                ),
                              ),
                              const SizedBox(width: LoungeTokens.space2),
                              Expanded(
                                child: Text(
                                  trait,
                                  style: LoungeTokens.bodyMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectedPill extends StatelessWidget {
  const _SelectedPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: LoungeTokens.space2,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(LoungeTokens.radiusPill),
        border: Border.all(
          color: LoungeTokens.stateSelected.withValues(alpha: 0.75),
        ),
      ),
      child: Text(
        label,
        style: LoungeTokens.titleSmall.copyWith(
          color: LoungeTokens.stateSelected,
          fontSize: 11,
        ),
      ),
    );
  }
}
