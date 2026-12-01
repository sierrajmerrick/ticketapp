import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class RoleBasedCalendar extends StatefulWidget {
  final bool isAdmin;

  const RoleBasedCalendar({super.key, required this.isAdmin});

  @override
  State<RoleBasedCalendar> createState() => _RoleBasedCalendarState();
}

class _RoleBasedCalendarState extends State<RoleBasedCalendar> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  final Map<DateTime, List<String>> _events = {
    DateTime.utc(2026, 12, 5): ['Community Meetup', 'Board Review'],
  };

  List<String> _getEventsForDay(DateTime day) {
    return _events[DateTime.utc(day.year, day.month, day.day)] ?? [];
  }

  void _showAddEventDialog() {
    if (!widget.isAdmin) return;
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Event'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Event title'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isEmpty) return;
              final key = DateTime.utc(
                _selectedDay.year,
                _selectedDay.month,
                _selectedDay.day,
              );
              setState(() {
                _events.putIfAbsent(key, () => []).add(controller.text);
              });
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedEvents = _getEventsForDay(_selectedDay);

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Events Calendar',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                // Only admins see the Add Event button
                if (widget.isAdmin)
                  ElevatedButton.icon(
                    onPressed: _showAddEventDialog,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Event'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TableCalendar(
              firstDay: DateTime.utc(2024, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focusedDay,
              // Prevents gesture conflicts inside SingleChildScrollView
              availableGestures: AvailableGestures.horizontalSwipe,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              eventLoader: _getEventsForDay,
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
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: selectedEvents.length,
                itemBuilder: (context, index) {
                  final event = selectedEvents[index];
                  return ListTile(
                    title: Text(event),
                    trailing: widget.isAdmin
                        ? IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              final key = DateTime.utc(
                                _selectedDay.year,
                                _selectedDay.month,
                                _selectedDay.day,
                              );
                              setState(() {
                                _events[key]?.removeAt(index);
                              });
                            },
                          )
                        : null,
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
