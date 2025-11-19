import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/event_provider.dart';
import 'screens/home_screen.dart';
import 'screens/add_edit_event_screen.dart';
import 'screens/calendar_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final eventProvider = EventProvider();
  await eventProvider.init();

  runApp(MyApp(eventProvider: eventProvider));
}

class MyApp extends StatelessWidget {
  final EventProvider eventProvider;
  const MyApp({required this.eventProvider, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<EventProvider>.value(
      value: eventProvider,
      child: MaterialApp(
        title: 'Event Reminder',
        theme: ThemeData(primarySwatch: Colors.blue),
        initialRoute: '/',
        routes: {
          '/': (_) => HomeScreen(),
          '/add': (_) => AddEditEventScreen(),
          '/calendar': (_) => CalendarScreen(),
        },
      ),
    );
  }
}
