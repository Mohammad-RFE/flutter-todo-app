import 'dart:convert';

class Task {
  String id;
  String title;
  String description;
  bool isDone;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.isDone = false,
  });

  // Convert Task object to Map for local storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isDone': isDone,
    };
  }

  // Create Task object from Map retrieved from storage
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'] ?? '',
      isDone: map['isDone'] ?? false,
    );
  }

  String toJson() => json.encode(toMap());

  factory Task.fromJson(String source) => Task.fromMap(json.decode(source));
}