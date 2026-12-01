import 'package:material_ui/material_ui.dart';

import 'package:tangle/progression/cosmetics.dart';
import 'package:tangle/progression/player_save.dart';
import 'package:tangle/progression/shop.dart';
import 'package:tangle/shell/tangle_colors.dart';
import 'package:tangle/shell/tangle_page.dart';
import 'package:tangle/shell/tangle_scope.dart';

/// Owned looks. Tapping one selects it for the next round.
class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = TangleScope.watch(context);
    final save = services?.progress.save ?? const PlayerSave.initial();
    final List<Cosmetic> owned = <Cosmetic>[
      for (final Cosmetic cosmetic in cosmeticCatalog)
        if (save.owns(cosmetic.id)) cosmetic,
    ];

    return TanglePage(
      title: 'Collection',
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        itemCount: owned.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(height: 8),
        itemBuilder: (BuildContext context, int index) {
          final Cosmetic cosmetic = owned[index];
          final bool selected = switch (cosmetic.slot) {
            CosmeticSlot.theme => save.selectedTheme == cosmetic.id,
            CosmeticSlot.objectSkin => save.selectedObjectSkin == cosmetic.id,
            CosmeticSlot.container => save.selectedContainer == cosmetic.id,
            CosmeticSlot.background => save.selectedBackground == cosmetic.id,
          };
          return Material(
            color: const Color(0xFF243140),
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: services == null
                  ? null
                  : () {
                      final PlayerSave next = selectCosmetic(save, cosmetic.id);
                      if (identical(next, save)) {
                        return;
                      }
                      services.progress.replaceSave(next);
                    },
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: selected
                      ? Border.all(color: TangleColors.coral, width: 2)
                      : null,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              cosmetic.name,
                              style: const TextStyle(
                                color: TangleColors.cream,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              cosmetic.detail,
                              style: const TextStyle(color: TangleColors.mist),
                            ),
                          ],
                        ),
                      ),
                      if (selected)
                        const Text(
                          'Selected',
                          style: TextStyle(
                            color: TangleColors.coral,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
