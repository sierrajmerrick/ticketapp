import 'package:flutter/material.dart';

import '../models/show.dart';
import 'show_modal.dart';

class ShowListTile extends StatelessWidget {
  const ShowListTile({super.key, required this.show});

  final Show show;

  @override
  Widget build(BuildContext context) {
    final details = [
      MaterialLocalizations.of(context).formatMediumDate(show.date),
      show.time,
      show.venue,
      show.city,
    ].where((part) => part.isNotEmpty).join(' · ');

    return ListTile(
      title: Text(show.title),
      subtitle: Text(details),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => showDialog<void>(
        context: context,
        builder: (context) => ShowModal(show: show),
      ),
    );
  }
}
