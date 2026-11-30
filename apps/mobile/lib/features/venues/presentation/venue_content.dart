// kit-boundary: uses the domain types of another feature directly; features export no public index yet.
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/list_loading.dart';
import '../../../common/skeleton.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/theme.dart';
import '../../../theme/tokens.dart';
import '../../spaces/domain/space.dart';
import '../../spaces/presentation/sport_icons.dart';
import '../domain/venue.dart';
import '../domain/venue_summary.dart';
import 'cover_with_title.dart';
import 'light_label.dart';
import 'photos.dart';
import 'space_card_skeleton.dart';
import 'space_filter.dart';
import 'space_list.dart';

class VenueContent extends StatelessWidget {
  const VenueContent({
    super.key,
    required this.venue,
    required this.spaces,
    required this.allSpaces,
    required this.catalog,
    required this.sport,
    required this.kind,
    required this.sportKinds,
    required this.enabled,
    required this.filtering,
    required this.onSportSelected,
    required this.onKindSelected,
  });

  final Venue venue;

  /// The ones that pass the filter; [allSpaces] are those of the venue, where the sports
  /// come from.
  final List<Space> spaces;
  final List<Space> allSpaces;
  final Catalog catalog;
  final String? sport;
  final String? kind;
  final List<String> sportKinds;
  final bool enabled;

  /// While the filtered list arrives, the loading is seen in its place.
  final bool filtering;
  final ValueChanged<String> onSportSelected;
  final ValueChanged<String?> onKindSelected;

  String _kindName(String key) =>
      catalog
          .sport(sport ?? '')
          ?.kinds
          .where((x) => x.key == key)
          .firstOrNull
          ?.name ??
      key;

  /// «4 CANCHAS · FÚTBOL · TODOS LOS TIPOS», like the prototype.
  String _counter(AppLocalizations l) {
    final count = l.venueSpaceCount(spaces.length);
    final d = sport;
    final t = kind;
    if (allSpaces.isEmpty) return count.toUpperCase();
    if (d == null) return '$count · ${l.venueAllSports}'.toUpperCase();
    if (t != null) return '$count · ${_kindName(t)}'.toUpperCase();
    final sportName = catalog.sport(d)?.name ?? d;
    if (sportKinds.length > 1) {
      return '$count · $sportName · ${l.venueAllKinds}'.toUpperCase();
    }
    return '$count · $sportName'.toUpperCase();
  }

  Widget _filters(AppLocalizations l) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SpaceFilter(
        title: l.venueSportTitle,
        options: [
          for (final d in catalog.sports)
            if (allSpaces.any((c) => c.sport == d.key))
              (d.key, d.name, sportIcon(d.key)),
        ],
        selected: sport,
        enabled: enabled,
        prefix: l.venueSportPrefix,
        onSelected: (key) {
          if (key != null) onSportSelected(key);
        },
      ),
      if (sport != null && sportKinds.length > 1) ...[
        const SizedBox(height: Spacing.s16),
        SpaceFilter(
          title: l.venueKindTitle,
          options: [
            (null, l.venueKindAll, null),
            for (final t in sportKinds) (t, _kindName(t), null),
          ],
          selected: kind,
          enabled: enabled,
          prefix: l.venueKindPrefix,
          onSelected: onKindSelected,
        ),
      ],
      const SizedBox(height: Spacing.s24),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    final sports = sportsOf(venue, catalog);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CoverWithTitle(
            image: venueCover(venue.id),
            backTo: l.venueBack,
            onBack: () => context.go('/venues'),
            gap: Spacing.s40,
            overline: l
                .venueAddressHours(venue.address, venue.closing, venue.opening)
                .toUpperCase(),
            name: venue.name,
            extra: [
              if (sports.isNotEmpty) ...[
                const SizedBox(height: Spacing.s8),
                Wrap(
                  spacing: Spacing.s4,
                  runSpacing: Spacing.s4,
                  children: [for (final d in sports) LightLabel(text: d)],
                ),
              ],
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Spacing.s24,
              Spacing.s24,
              Spacing.s24,
              Spacing.s40,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (allSpaces.isNotEmpty) _filters(l),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _counter(l),
                    style: Texts.overline.copyWith(color: p.accentInk),
                  ),
                ),
                const SizedBox(height: Spacing.s12),
                ListSwitcher(
                  child: filtering
                      ? const SkeletonZone(
                          key: ValueKey('carga'),
                          child: SpaceCardSkeletons(),
                        )
                      : SpaceList(
                          key: ValueKey((sport, kind)),
                          venueId: venue.id,
                          spaces: spaces,
                          allSpaces: allSpaces,
                          catalog: catalog,
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
