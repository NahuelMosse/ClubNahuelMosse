// kit-shape: a widget with its private parts kept together.
import 'package:material_ui/material_ui.dart';

import '../../../common/skeleton.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/tokens.dart';
import 'home_sports_section.dart';
import 'home_title.dart';

/// The Home while it arrives: the card of the next booking, the sports and the shortcuts,
/// with the same measures they will have when they arrive.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  static const _bookingHeight = 280.0;
  static const _tileWidth = 124.0;
  static const _tileHeight = 148.0;
  static const _tileRadius = 20.0;
  static const _shortcutHeight = 134.0;
  static const _tileCount = 3;

  @override
  Widget build(BuildContext context) {
    return SkeletonZone(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Booking(),
          const HomeSportsSection(child: _Tiles()),
          const _Shortcuts(),
        ],
      ),
    );
  }
}

class _Shortcuts extends StatelessWidget {
  const _Shortcuts();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      Spacing.s24,
      Spacing.s32,
      Spacing.s24,
      Spacing.s40,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeTitle(AppLocalizations.of(context).homeQuickAccess),
        const SizedBox(height: Spacing.s12),
        const Row(
          children: [
            Expanded(
              child: Skeleton(
                key: ValueKey('skeleton-shortcut'),
                height: HomeSkeleton._shortcutHeight,
                radius: Spacing.radiusLg,
              ),
            ),
            SizedBox(width: Spacing.s12),
            Expanded(
              child: Skeleton(
                key: ValueKey('skeleton-shortcut'),
                height: HomeSkeleton._shortcutHeight,
                radius: Spacing.radiusLg,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _Booking extends StatelessWidget {
  const _Booking();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Spacing.s24,
        Spacing.s24,
        Spacing.s24,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeTitle(AppLocalizations.of(context).homeNextBooking),
          const SizedBox(height: Spacing.s12),
          Container(
            key: const ValueKey('skeleton-card'),
            height: HomeSkeleton._bookingHeight,
            padding: const EdgeInsets.all(Spacing.s16),
            decoration: BoxDecoration(
              border: Border.all(color: p.borderDefault),
              borderRadius: BorderRadius.circular(Spacing.radiusLg),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Skeleton(width: 120, height: 14),
                SizedBox(height: Spacing.s12),
                Skeleton(width: 200, height: 20),
                SizedBox(height: Spacing.s8),
                Skeleton(width: 160, height: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Tiles extends StatelessWidget {
  const _Tiles();

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.symmetric(horizontal: Spacing.s24),
    child: Row(
      children: [
        for (var i = 0; i < HomeSkeleton._tileCount; i++) ...[
          if (i > 0) const SizedBox(width: Spacing.s12),
          const _Tile(),
        ],
      ],
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile();

  @override
  Widget build(BuildContext context) => const Skeleton(
    key: ValueKey('skeleton-tile'),
    width: HomeSkeleton._tileWidth,
    height: HomeSkeleton._tileHeight,
    radius: HomeSkeleton._tileRadius,
  );
}
