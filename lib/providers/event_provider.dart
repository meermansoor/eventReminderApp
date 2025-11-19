import 'package:flutter/material.dart';
import '../models/event.dart';
import '../services/db_helper.dart';
import '../services/notification_service.dart';

class EventProvider with ChangeNotifier {
  final DBHelper _db = DBHelper();
  final NotificationService _notifier = NotificationService();

  List<EventModel> _events = [];
  List<EventModel> get events => _events;

  Future<void> init() async {
    await _notifier.init();
    await _notifier.requestPermissions();
    await loadEvents();
    checkAndMarkMissedEvents();
  }

  Future<void> loadEvents() async {
    _events = await _db.getAllEvents();
    notifyListeners();
  }

  Future<void> addEvent(EventModel event) async {
    // schedule notification and save notificationId
    final notificationId = await _notifier.scheduleNotification(
      title: event.title,
      body: event.description ?? '',
      scheduledDate: event.dateTime,
    );
    event.notificationId = notificationId;

    final id = await _db.insertEvent(event);
    event.id = id;
    _events.add(event);
    _events.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    notifyListeners();
  }

  Future<void> updateEvent(EventModel event) async {
    // update notification: cancel old and schedule new if dateTime changed
    if (event.notificationId != null) {
      await _notifier.cancelNotification(event.notificationId!);
    }
    final newNotificationId = await _notifier.scheduleNotification(
      title: event.title,
      body: event.description ?? '',
      scheduledDate: event.dateTime,
    );
    event.notificationId = newNotificationId;

    await _db.updateEvent(event);
    final idx = _events.indexWhere((e) => e.id == event.id);
    if (idx != -1) _events[idx] = event;
    _events.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    notifyListeners();
  }

  Future<void> deleteEvent(EventModel event) async {
    if (event.notificationId != null) {
      await _notifier.cancelNotification(event.notificationId!);
    }
    if (event.id != null) await _db.deleteEvent(event.id!);
    _events.removeWhere((e) => e.id == event.id);
    notifyListeners();
  }

  Future<void> markCompleted(EventModel event) async {
    event.isCompleted = true;
    if (event.notificationId != null) {
      await _notifier.cancelNotification(event.notificationId!);
    }
    await _db.updateEvent(event);
    notifyListeners();
  }

  Future<void> markMissed(EventModel event) async {
    event.isMissed = true;
    if (event.notificationId != null) {
      await _notifier.cancelNotification(event.notificationId!);
    }
    await _db.updateEvent(event);
    notifyListeners();
  }

  void checkAndMarkMissedEvents() async {
    final now = DateTime.now();
    bool changed = false;
    for (var e in _events) {
      if (!e.isCompleted && !e.isMissed && e.dateTime.isBefore(now)) {
        e.isMissed = true;
        if (e.notificationId != null) {
          await _notifier.cancelNotification(e.notificationId!);
        }
        await _db.updateEvent(e);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  List<EventModel> eventsForDay(DateTime day) {
    final start = DateTime(day.year, day.month, day.day);
    final end = start.add(Duration(days: 1));
    return _events
        .where((e) => e.dateTime.isAfter(start) && e.dateTime.isBefore(end))
        .toList();
  }
}
