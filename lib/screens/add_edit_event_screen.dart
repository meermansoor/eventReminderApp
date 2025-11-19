import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/event.dart';
import '../providers/event_provider.dart';

class AddEditEventScreen extends StatefulWidget {
  final EventModel? event;
  AddEditEventScreen({this.event});

  @override
  _AddEditEventScreenState createState() => _AddEditEventScreenState();
}

class _AddEditEventScreenState extends State<AddEditEventScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  String? _description;
  DateTime _selectedDate = DateTime.now().add(Duration(minutes: 5));
  TimeOfDay _selectedTime = TimeOfDay.now();

  @override
  void initState() {
    super.initState();
    if (widget.event != null) {
      _title = widget.event!.title;
      _description = widget.event!.description;
      _selectedDate = widget.event!.dateTime;
      _selectedTime = TimeOfDay(
        hour: _selectedDate.hour,
        minute: _selectedDate.minute,
      );
    } else {
      _title = '';
      _selectedTime = TimeOfDay.now();
      _selectedDate = DateTime.now().add(Duration(minutes: 5));
    }
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(Duration(days: 365)),
      lastDate: DateTime.now().add(Duration(days: 365 * 5)),
    );
    if (d != null)
      setState(
        () => _selectedDate = DateTime(
          d.year,
          d.month,
          d.day,
          _selectedTime.hour,
          _selectedTime.minute,
        ),
      );
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (t != null)
      setState(() {
        _selectedTime = t;
        _selectedDate = DateTime(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day,
          t.hour,
          t.minute,
        );
      });
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final dateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final event = EventModel(
      id: widget.event?.id,
      title: _title,
      description: _description,
      dateTime: dateTime,
      isCompleted: widget.event?.isCompleted ?? false,
      isMissed: widget.event?.isMissed ?? false,
      notificationId: widget.event?.notificationId,
    );

    final provider = Provider.of<EventProvider>(context, listen: false);
    if (widget.event == null) {
      await provider.addEvent(event);
    } else {
      await provider.updateEvent(event);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final display = DateFormat.yMMMd().add_jm().format(_selectedDate);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.event == null ? 'Add Event' : 'Edit Event'),
      ),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                initialValue: _title,
                decoration: InputDecoration(labelText: 'Title'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Title required' : null,
                onSaved: (v) => _title = v!.trim(),
              ),
              TextFormField(
                initialValue: _description,
                decoration: InputDecoration(
                  labelText: 'Description (optional)',
                ),
                onSaved: (v) => _description = v?.trim(),
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: Text('Selected: $display')),
                  TextButton(onPressed: _pickDate, child: Text('Pick date')),
                  TextButton(onPressed: _pickTime, child: Text('Pick time')),
                ],
              ),
              SizedBox(height: 20),
              ElevatedButton(onPressed: _save, child: Text('Save')),
            ],
          ),
        ),
      ),
    );
  }
}
