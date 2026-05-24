import 'package:hive/hive.dart';

part 'attendance_log.g.dart';

@HiveType(typeId: 2)
class AttendanceLog {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String attendeeId;

  @HiveField(2)
  final bool isPresent;

  @HiveField(3)
  final DateTime timestamp;

  AttendanceLog({
    required this.id,
    required this.attendeeId,
    required this.isPresent,
    required this.timestamp,
  });

  AttendanceLog copyWith({
    String? id,
    String? attendeeId,
    bool? isPresent,
    DateTime? timestamp,
  }) {
    return AttendanceLog(
      id: id ?? this.id,
      attendeeId: attendeeId ?? this.attendeeId,
      isPresent: isPresent ?? this.isPresent,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}