import 'package:flutter/material.dart';
import '../widgets/navigation_bar.dart';
import '../widgets/shows_today.dart';
import '../widgets/showtimes.dart';
import '../widgets/upcoming_shows.dart';
import '../widgets/policies.dart';
import '../widgets/deals.dart';
import '../widgets/footer.dart';
import '../widgets/calendar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _policiesKey = GlobalKey();
  final _dealsKey = GlobalKey();
  final _upcomingShowsKey = GlobalKey();
  final _showtimesKey = GlobalKey();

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
          ),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const ShowsToday(),
                  KeyedSubtree(
                    key: _showtimesKey,
                    child: const Showtimes(),
                  ),
                  KeyedSubtree(
                    key: _upcomingShowsKey,
                    child: const UpcomingShows(),
                  ),
                  KeyedSubtree(
                    key: _dealsKey,
                    child: const Deals(),
                  ),
                  RoleBasedCalendar(isAdmin: true),
                  KeyedSubtree(
                    key: _policiesKey,
                    child: const Policies(),
                  ),
                  const DaisyFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}