// kit-shape: a screen or error family kept with its private parts.
// kit-boundary: uses the domain types of another feature directly; features export no public index yet.
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/bottom_bar.dart';
import '../../../common/empty_state.dart';
import '../../../common/network_failure.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/theme.dart';
import '../../../theme/tokens.dart';
import '../../session/domain/session_exceptions.dart';
import '../../session/presentation/load_failure.dart';
import '../../session/presentation/session.dart';
import '../../spaces/domain/space.dart';
import '../../spaces/presentation/spaces.dart';
import '../domain/venue.dart';
import '../domain/venue_summary.dart';
import 'venue_card.dart';
import 'venue_card_skeleton.dart';
import 'venues.dart';

export 'venue_card.dart' show VenueCard;

/// «Todas las sedes»: the catalog of the club, from the «SEDES» tab.
class VenuesScreen extends StatefulWidget {
  const VenuesScreen({
    super.key,
    required this.venues,
    required this.spaces,
    required this.session,
  });

  final Venues venues;
  final Spaces spaces;
  final Session session;

  @override
  State<VenuesScreen> createState() => _VenuesScreenState();
}

class _VenuesScreenState extends State<VenuesScreen> {
  (List<Venue>, Catalog)? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    // The venue or the court that was opened may report that it is gone: it is read
    // again.
    widget.venues.addListener(_load);
    widget.spaces.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    widget.venues.removeListener(_load);
    widget.spaces.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    Object? failure;
    var expired = false;
    try {
      final catalog = await widget.spaces.repository.catalog();
      final venues = await widget.venues.repository.active();
      if (!mounted) return;
      setState(() {
        _data = (venues, catalog);
        _loading = false;
      });
      return;
    } on SessionExpired {
      expired = true;
    } on NetworkFailure catch (e) {
      failure = e;
    }
    if (!mounted) return;
    // Without fresh data nothing is shown: neither partial nor old.
    setState(() {
      _data = null;
      _loading = false;
    });
    // Covered by the venue or the times it does not report: the screen above already
    // reports its own.
    await notifyLoadFailure(
      context,
      session: widget.session,
      expired: expired,
      error: failure,
      retry: _load,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final data = _data;
    return Scaffold(
      backgroundColor: p.bgBase,
      bottomNavigationBar: const BottomBar(current: Section.venues),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: SingleChildScrollView(
            key: const PageStorageKey('sedes'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              Spacing.s24,
              Spacing.s24,
              Spacing.s24,
              Spacing.s40,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    AppLocalizations.of(context).venuesTitle,
                    style: Texts.h1.copyWith(color: p.textPrimary),
                  ),
                ),
                if (data != null) ...[
                  const SizedBox(height: Spacing.s4),
                  Text(
                    AppLocalizations.of(context).venuesSummary(
                      AppLocalizations.of(context).venueSpaceCount(
                        data.$1.fold(0, (n, s) => n + s.spaceCount),
                      ),
                      AppLocalizations.of(context).venueCount(data.$1.length),
                    ),
                    style: Texts.caption.copyWith(color: p.textSecondary),
                  ),
                  const SizedBox(height: Spacing.s16),
                  if (data.$1.isEmpty)
                    EmptyState(
                      title: AppLocalizations.of(context).venuesNoneTitle,
                      text: AppLocalizations.of(context).venuesNoneText,
                    ),
                  for (final venue in data.$1) ...[
                    VenueCard(
                      venue: venue,
                      sports: sportsOf(venue, data.$2),
                      onTap: () => context.go('/venues/${venue.id}'),
                    ),
                    const SizedBox(height: Spacing.s16),
                  ],
                ],
                if (data == null && _loading) const VenueCardSkeletons(),
                if (data == null && !_loading)
                  EmptyState(
                    title: AppLocalizations.of(context).venuesFailedTitle,
                    text: AppLocalizations.of(context).venuesFailedText,
                    action: AppLocalizations.of(context).bookingRetry,
                    onTap: _load,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
