import 'package:hive/hive.dart';

part 'person_log.g.dart';

@HiveType(typeId: 2)
class PersonLog {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String attendeeId;

  @HiveField(2)
  final String action;

  @HiveField(3)
  final DateTime timestamp;

  @HiveField(4)
  final String? details;

  PersonLog({
    required this.id,
    required this.attendeeId,
    required this.action,
    required this.timestamp,
    this.details,
  });

  PersonLog copyWith({
    String? id,
    String? attendeeId,
    String? action,
    DateTime? timestamp,
    String? details,
  }) {
    return PersonLog(
      id: id ?? this.id,
      attendeeId: attendeeId ?? this.attendeeId,
      action: action ?? this.action,
      timestamp: timestamp ?? this.timestamp,
      details: details ?? this.details,
    );
  }
}