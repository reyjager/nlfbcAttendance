import 'package:hive/hive.dart';
import '../models/attendee.dart';
import '../models/group.dart';
import '../models/person_log.dart';
import 'dart:math';

class HiveService {
  static const String attendeesBox = 'attendees';
  static const String groupsBox = 'groups';
  static const String personLogsBox = 'person_logs';

  static Future<Box<Attendee>> get _attendeesBox async =>
      await Hive.openBox<Attendee>(attendeesBox);

  static Future<Box<Group>> get _groupsBox async =>
      await Hive.openBox<Group>(groupsBox);

  static Future<Box<PersonLog>> get _personLogsBox async =>
      await Hive.openBox<PersonLog>(personLogsBox);

  // Attendee operations
  static Future<List<Attendee>> getAttendees() async {
    final box = await _attendeesBox;
    return box.values.toList();
  }

  static Future<void> saveAttendee(Attendee attendee) async {
    final box = await _attendeesBox;
    await box.put(attendee.id, attendee);
    await _logPersonActivity(attendee.id, 'Created', 'Person added to system');
  }

  static Future<void> deleteAttendee(String id) async {
    final box = await _attendeesBox;
    await box.delete(id);
    await _logPersonActivity(id, 'Deleted', 'Person removed from system');
  }

  static Future<void> updateAttendee(Attendee attendee) async {
    final box = await _attendeesBox;
    await box.put(attendee.id, attendee);
    await _logPersonActivity(attendee.id, 'Updated', 'Person information updated');
  }

  // Group operations
  static Future<List<Group>> getGroups() async {
    final box = await _groupsBox;
    return box.values.toList();
  }

  static Future<void> saveGroup(Group group) async {
    final box = await _groupsBox;
    await box.put(group.id, group);
  }

  static Future<void> deleteGroup(String id) async {
    final box = await _groupsBox;
    await box.delete(id);
  }

  static Future<void> updateGroup(Group group) async {
    final box = await _groupsBox;
    await box.put(group.id, group);
  }

  // Person Log operations
  static Future<List<PersonLog>> getPersonLogs(String attendeeId) async {
    final box = await _personLogsBox;
    return box.values.where((log) => log.attendeeId == attendeeId).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  static Future<void> logAttendanceChange(String attendeeId, bool isPresent) async {
    final action = isPresent ? 'Marked Present' : 'Marked Absent';
    final details = isPresent ? 'Arrival time: ${DateTime.now()}' : 'Marked as absent';
    await _logPersonActivity(attendeeId, action, details);
  }

  static Future<void> _logPersonActivity(String attendeeId, String action, String details) async {
    final box = await _personLogsBox;
    final log = PersonLog(
      id: (Random().nextInt(89) + 11).toString() + DateTime.now().millisecondsSinceEpoch.toString(),
      attendeeId: attendeeId,
      action: action,
      timestamp: DateTime.now(),
      details: details,
    );
    await box.put(log.id, log);
  }
}