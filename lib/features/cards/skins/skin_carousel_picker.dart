import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/folio_colors.dart';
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
    this.network = 'Other',
    this.previewHeader = 'FOLIO',
    this.previewLast4 = '4682',
  });

  final String selectedSkinId;
  final ValueChanged<String> onSelected;
  final String? suggestedSkinId;
  final String network;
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
        separatorBuilder: (_, _) => const SizedBox(width: FolioSpacing.sm),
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
              duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              width: 108,
              padding: const EdgeInsets.all(FolioSpacing.xxs),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(FolioRadius.sm),
                border: Border.all(
                  color: isSelected
                      ? context.folioAccent
                      : context.folioBorder,
                  width: isSelected ? 1.5 : FolioBorders.hairline,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(FolioRadius.xs),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Center(
                            child: ProceduralCardWidget(
                              network:network,
                              skinId: skin.id,
                              headerTitle: previewHeader.isEmpty
                                  ? 'FOLIO'
                                  : previewHeader,
                              subtitle: '',
                              last4: previewLast4.length == 4
                                  ? previewLast4
                                  : '\u2022\u2022\u2022\u2022',
                              compact: true,
                              cornerRadius: FolioRadius.xs,
                            ),
                          ),
                          if (isSuggested)
                            Positioned(
                              top: FolioSpacing.xxs,
                              right: FolioSpacing.xxs,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: FolioSpacing.xxs,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.65),
                                  borderRadius:
                                      BorderRadius.circular(FolioRadius.pill),
                                ),
                                child: const Text(
                                  'AUTO',
                                  maxLines: 1,
                                  softWrap: false,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 7,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: FolioSpacing.xxs),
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
