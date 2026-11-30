import 'package:flutter/material.dart';

class TimelineEntry {
  const TimelineEntry({required this.title, required this.timestamp});

  final String title;
  final String timestamp;
}

class EventTimeline extends StatelessWidget {
  const EventTimeline({required this.entries, super.key});

  final List<TimelineEntry> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const Text('No events yet.');
    }
    return Column(
      children: [
        for (final entry in entries)
          ListTile(title: Text(entry.title), subtitle: Text(entry.timestamp)),
      ],
    );
  }
}
