import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/event.dart';
import '../providers/event_provider.dart';
import 'package:intl/intl.dart';

class EventTile extends StatelessWidget {
  final EventModel event;
  const EventTile({required this.event});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<EventProvider>(context, listen: false);
    final timeStr = DateFormat.yMMMd().add_jm().format(event.dateTime);

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        title: Text(
          event.title,
          style: TextStyle(
            decoration: event.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text('$timeStr\n${event.description ?? ''}'),
        isThreeLine: event.description != null && event.description!.isNotEmpty,
        trailing: PopupMenuButton<String>(
          onSelected: (v) async {
            if (v == 'complete') await provider.markCompleted(event);
            if (v == 'missed') await provider.markMissed(event);
            if (v == 'edit') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => Scaffold(
                    body: Center(
                      child: Text(
                        'Use route /add and pass event to edit (or implement editing screen route).',
                      ),
                    ),
                  ),
                ),
              );
            }
            if (v == 'delete') await provider.deleteEvent(event);
          },
          itemBuilder: (_) => [
            PopupMenuItem(value: 'complete', child: Text('Mark Completed')),
            PopupMenuItem(value: 'missed', child: Text('Mark Missed')),
            PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
        leading: Icon(
          event.isCompleted
              ? Icons.check_circle
              : (event.isMissed ? Icons.error_outline : Icons.event_note),
          color: event.isCompleted
              ? Colors.green
              : (event.isMissed ? Colors.red : Colors.grey),
        ),
      ),
    );
  }
}
