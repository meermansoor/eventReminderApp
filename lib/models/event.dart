class EventModel {
  int? id;
  String title;
  String? description;
  DateTime dateTime;
  bool isCompleted;
  bool isMissed;
  int? notificationId; // id used for scheduled notification

  EventModel({
    this.id,
    required this.title,
    this.description,
    required this.dateTime,
    this.isCompleted = false,
    this.isMissed = false,
    this.notificationId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dateTime': dateTime.toIso8601String(),
      'isCompleted': isCompleted ? 1 : 0,
      'isMissed': isMissed ? 1 : 0,
      'notificationId': notificationId,
    };
  }

  factory EventModel.fromMap(Map<String, dynamic> map) {
    return EventModel(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      dateTime: DateTime.parse(map['dateTime']),
      isCompleted: map['isCompleted'] == 1,
      isMissed: map['isMissed'] == 1,
      notificationId: map['notificationId'],
    );
  }
}
