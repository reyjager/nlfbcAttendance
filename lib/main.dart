import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:nlfbcattendance/app.dart';
import 'package:path_provider/path_provider.dart';
import 'models/attendee.dart';
import 'models/group.dart';
import 'models/person_log.dart';
import 'app/app.locator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final appDocumentDirectory = await getApplicationDocumentsDirectory();
  Hive.init(appDocumentDirectory.path);

  Hive.registerAdapter(AttendeeAdapter());
  Hive.registerAdapter(GroupAdapter());
  Hive.registerAdapter(PersonLogAdapter());

  // Open boxes
  await Hive.openBox<Attendee>('attendees');
  await Hive.openBox<Group>('groups');
  await Hive.openBox<PersonLog>('person_logs');

  await setupLocator();

  runApp(const NLFBCAttendanceApp());
}
