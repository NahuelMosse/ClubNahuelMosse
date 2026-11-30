// kit-boundary: uses the domain types of another feature directly; features export no public index yet.
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/motion.dart';
import '../../../common/sport_tile.dart';
import '../../../theme/tokens.dart';
import '../../spaces/domain/space.dart';
import '../../venues/presentation/photos.dart';
import '../domain/tile_animation.dart';
import 'home_sports_section.dart';

/// The sports of the club. Each one opens «Buscar cancha» with that sport chosen.
class HomeSports extends StatelessWidget {
  const HomeSports({
    super.key,
    required this.catalog,
    required this.alreadyEntered,
  });

  final Catalog catalog;
  final bool alreadyEntered;

  @override
  Widget build(BuildContext context) {
    return HomeSportsSection(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Spacing.s24),
        child: Row(
          children: [
            for (final (i, d) in catalog.sports.indexed) ...[
              if (i > 0) const SizedBox(width: Spacing.s12),
              FadeIn(
                delay: tileEntrance + tileStep * i,
                duration: const Duration(milliseconds: 550),
                fromX: 120,
                fromY: 0,
                turn: -8 / 360,
                curve: AppMotion.bounce,
                alreadyEntered: alreadyEntered,
                child: SportTile(
                  image: sportPhoto(d.key),
                  emoji: sportEmoji(d.key),
                  name: d.name,
                  onTap: () => context.go(
                    Uri(
                      path: '/home/search',
                      queryParameters: {'sport': d.key},
                    ).toString(),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The emoji of a sport of the catalog; one the app does not know carries 🏅.
String sportEmoji(String key) => switch (key) {
  'Futbol' => '⚽',
  'Tenis' => '🎾',
  'Padel' => '🏓',
  'Voley' => '🏐',
  'Hockey' => '🏑',
  'Basquet' => '🏀',
  'Golf' => '⛳',
  _ => '🏅',
};
