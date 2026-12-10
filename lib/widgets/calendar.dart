import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../models/show.dart';
import 'show_list_tile.dart';

class EventsCalendar extends StatefulWidget {
  const EventsCalendar({
    super.key,
    required this.shows,
    required this.firstDay,
    required this.lastDay,
  });

  final List<Show> shows;
  final DateTime firstDay;
  final DateTime lastDay;

  @override
  State<EventsCalendar> createState() => _EventsCalendarState();
}

class _EventsCalendarState extends State<EventsCalendar> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  @override
  void didUpdateWidget(covariant EventsCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_focusedDay.isBefore(widget.firstDay) ||
        _focusedDay.isAfter(widget.lastDay)) {
      _focusedDay = DateTime.now();
    }
    if (_selectedDay.isBefore(widget.firstDay) ||
        _selectedDay.isAfter(widget.lastDay)) {
      _selectedDay = _focusedDay;
    }
  }

  @override
  Widget build(BuildContext context) {
    final showsByDay = <DateTime, List<Show>>{};
    for (final show in widget.shows) {
      showsByDay.putIfAbsent(normalizeDate(show.date), () => []).add(show);
    }

    List<Show> eventsForDay(DateTime day) =>
        showsByDay[normalizeDate(day)] ?? const [];

    final selectedEvents = eventsForDay(_selectedDay);

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Events Calendar',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            TableCalendar<Show>(
              firstDay: widget.firstDay,
              lastDay: widget.lastDay,
              focusedDay: _focusedDay,
              availableGestures: AvailableGestures.horizontalSwipe,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              eventLoader: eventsForDay,
              onPageChanged: (focusedDay) => _focusedDay = focusedDay,
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },
            ),
            const Divider(height: 24),
            if (selectedEvents.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: Text('No events scheduled for this day.')),
              )
            else
              for (final show in selectedEvents) ShowListTile(show: show),
          ],
        ),
      ),
    );
  }
}
