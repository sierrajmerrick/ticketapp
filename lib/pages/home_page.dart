import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/show.dart';
import '../services/show_service.dart';
import '../widgets/calendar.dart';
import '../widgets/deals.dart';
import '../widgets/footer.dart';
import '../widgets/navigation_bar.dart';
import '../widgets/policies.dart';
import '../widgets/search_bar.dart';
import '../widgets/show_list_tile.dart';
import '../widgets/shows_today.dart';
import '../widgets/showtimes.dart';
import '../widgets/upcoming_shows.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.showsStream,
    this.authStateChanges,
    this.cartListenable,
    this.cartItemCount,
  });

  final Stream<List<Show>>? showsStream;
  final Stream<User?>? authStateChanges;
  final Listenable? cartListenable;
  final int Function()? cartItemCount;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Stream<List<Show>> _shows =
      widget.showsStream ??
      ShowService(FirebaseFirestore.instance).watchShows();

  final _policiesKey = GlobalKey();
  final _dealsKey = GlobalKey();
  final _upcomingShowsKey = GlobalKey();
  final _showtimesKey = GlobalKey();

  String _location = '';
  DateTime? _date;
  String _query = '';

  bool get _hasFilters =>
      _location.isNotEmpty || _date != null || _query.isNotEmpty;

  void _handleSearch(String location, DateTime? date, String query) {
    setState(() {
      _location = location.trim();
      _date = date;
      _query = query.trim();
    });
  }

  void _scrollToSection(GlobalKey key) {
    final sectionContext = key.currentContext;
    if (sectionContext == null) return;

    Scrollable.ensureVisible(
      sectionContext,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          DaisyNavigationBar(
            onPoliciesPressed: () => _scrollToSection(_policiesKey),
            onDealsPressed: () => _scrollToSection(_dealsKey),
            onUpcomingShowsPressed: () => _scrollToSection(_upcomingShowsKey),
            onShowtimesPressed: () => _scrollToSection(_showtimesKey),
            authStateChanges: widget.authStateChanges,
            cartListenable: widget.cartListenable,
            cartItemCount: widget.cartItemCount,
          ),
          Expanded(
            child: StreamBuilder<List<Show>>(
              stream: _shows,
              builder: (context, snapshot) {
                final shows = snapshot.data ?? const <Show>[];
                final now = DateTime.now();
                final today = DateTime.utc(now.year, now.month, now.day);
                var firstDay = DateTime.utc(now.year - 1);
                var lastDay = DateTime.utc(now.year + 3, 12, 31);
                for (final show in shows) {
                  if (show.date.isBefore(firstDay)) firstDay = show.date;
                  if (show.date.isAfter(lastDay)) lastDay = show.date;
                }

                final todaysShows = shows
                    .where((show) => DateUtils.isSameDay(show.date, today))
                    .toList();

                return SingleChildScrollView(
                  child: Column(
                    children: [
                      DaisySearchBar(
                        onSearch: _handleSearch,
                        firstDay: firstDay,
                        lastDay: lastDay,
                      ),
                      if (snapshot.hasError)
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              const Text('Could not load events.'),
                              TextButton(
                                onPressed: () => setState(() {
                                  _shows = ShowService(
                                    FirebaseFirestore.instance,
                                  ).watchShows();
                                }),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        )
                      else if (!snapshot.hasData)
                        const Padding(
                          padding: EdgeInsets.all(32),
                          child: CircularProgressIndicator(
                            semanticsLabel: 'Loading events',
                          ),
                        )
                      else ...[
                        if (_hasFilters)
                          _SearchResults(
                            shows: shows
                                .where(
                                  (show) => show.matchesSearch(
                                    location: _location,
                                    onDate: _date,
                                    query: _query,
                                  ),
                                )
                                .toList(),
                          )
                        else ...[
                          ShowsToday(shows: todaysShows),
                          KeyedSubtree(
                            key: _showtimesKey,
                            child: Showtimes(shows: todaysShows),
                          ),
                          KeyedSubtree(
                            key: _upcomingShowsKey,
                            child: UpcomingShows(
                              shows: shows
                                  .where((show) => show.date.isAfter(today))
                                  .toList(),
                            ),
                          ),
                          KeyedSubtree(key: _dealsKey, child: const Deals()),
                        ],
                        EventsCalendar(
                          shows: shows,
                          firstDay: firstDay,
                          lastDay: lastDay,
                        ),
                      ],
                      KeyedSubtree(key: _policiesKey, child: const Policies()),
                      const DaisyFooter(),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({required this.shows});

  final List<Show> shows;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 800),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Search results',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            if (shows.isEmpty)
              const Text('No events match your search.')
            else
              for (final show in shows) ShowListTile(show: show),
          ],
        ),
      ),
    );
  }
}
