import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/event_provider.dart';
import '../widgets/event_tile.dart';
import '../models/event.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<EventProvider>(context);
    final events = provider.events;

    return Scaffold(
      appBar: AppBar(
        title: Text('Event Reminder'),
        actions: [
          IconButton(
            icon: Icon(Icons.calendar_today),
            onPressed: () => Navigator.pushNamed(context, '/calendar'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await provider.loadEvents();
        },
        child: events.isEmpty
            ? ListView(
                children: [
                  SizedBox(height: 80),
                  Center(child: Text('No events. Tap + to add one.')),
                ],
              )
            : ListView.builder(
                itemCount: events.length,
                itemBuilder: (context, i) {
                  final e = events[i];
                  return EventTile(event: e);
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/add'),
        child: Icon(Icons.add),
      ),
    );
  }
}
