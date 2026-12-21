import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/folio_theme.dart';
import 'card_skin.dart';
import 'procedural_card_widget.dart';

/// Horizontal carousel for selecting any of Folio's 10 procedural card skins.
class SkinCarouselPicker extends StatelessWidget {
  const SkinCarouselPicker({
    super.key,
    required this.selectedSkinId,
    required this.onSelected,
    this.suggestedSkinId,
    this.previewHeader = 'FOLIO',
    this.previewLast4 = '4682',
  });

  final String selectedSkinId;
  final ValueChanged<String> onSelected;
  final String? suggestedSkinId;
  final String previewHeader;
  final String previewLast4;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 102,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: CardSkins.all.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final skin = CardSkins.all[index];
          final isSelected = skin.id == selectedSkinId;
          final isSuggested = skin.id == suggestedSkinId;

          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              onSelected(skin.id);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              width: 108,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? context.folioAccent
                      : context.folioBorder,
                  width: isSelected ? 1.8 : 1.0,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Center(
                            child: ProceduralCardWidget(
                              skinId: skin.id,
                              headerTitle: previewHeader.isEmpty
                                  ? 'FOLIO'
                                  : previewHeader,
                              subtitle: '',
                              last4: previewLast4.length == 4
                                  ? previewLast4
                                  : '\u2022\u2022\u2022\u2022',
                              compact: true,
                              cornerRadius: 9,
                            ),
                          ),
                          if (isSuggested)
                            Positioned(
                              top: 4,
                              right: 4,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.65),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Text(
                                  'AUTO',
                                  maxLines: 1,
                                  softWrap: false,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 7,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    skin.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected
                          ? context.folioTextPrimary
                          : context.folioTextSecondary,
                      fontSize: 10,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
