import 'dart:math';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import '../../models/group.dart';
import '../../models/attendee.dart';
import '../../services/hive_service.dart';
import '../../app/app.locator.dart';

class AttendanceViewModel extends BaseViewModel {
  final DialogService _dialogService = locator<DialogService>();

  List<Attendee> _attendees = [];
  List<Attendee> _filteredAttendees = [];
  String _searchQuery = '';

  List<Attendee> get attendees => _attendees;
  List<Attendee> get filteredAttendees => _filteredAttendees;
  String get searchQuery => _searchQuery;

  int get totalCount => _attendees.length;
  int get maleCount =>
      _attendees.where((a) => a.gender?.toLowerCase() == 'male').length;
  int get femaleCount =>
      _attendees.where((a) => a.gender?.toLowerCase() == 'female').length;

  List<Group> _groups = [];
  List<Group> get groups => _groups;

  String getGroupName(String attendeeId) {
    try {
      final group = _groups.firstWhere((g) => g.memberIds.contains(attendeeId));
      return '${group.name} (ID: ${group.id})';
    } catch (e) {
      return 'Not Assigned';
    }
  }

  Color getGroupColor(String attendeeId) {
    try {
      final group = _groups.firstWhere((g) => g.memberIds.contains(attendeeId));
      final groupIndex = _groups.indexOf(group);
      final colors = [
        Colors.blue,
        Colors.green,
        Colors.orange,
        Colors.purple,
        Colors.red,
        Colors.teal,
        Colors.indigo,
        Colors.pink,
        Colors.cyan,
        Colors.amber,
        Colors.deepOrange,
        Colors.lime,
      ];
      return colors[groupIndex % colors.length];
    } catch (e) {
      return Colors.grey;
    }
  }

  Future<void> initialize() async {
    await loadAttendees();
  }

  Future<void> loadAttendees() async {
    setBusy(true);
    try {
      final data = await HiveService.getAttendees();
      final groupsData = await HiveService.getGroups();
      _attendees = data;
      _groups = groupsData;
      _filteredAttendees = data;
      notifyListeners();
    } catch (e) {
      setError(e);
    } finally {
      setBusy(false);
    }
  }

  void searchAttendee(String query) {
    _searchQuery = query;
    if (query.isEmpty) {
      _filteredAttendees = List.from(_attendees);
    } else {
      _filteredAttendees = _attendees
          .where(
            (attendee) =>
                attendee.name.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    }
    notifyListeners();
  }

  Future<void> markAttendance(String id) async {
    final index = _attendees.indexWhere((attendee) => attendee.id == id);
    if (index != -1) {
      final updatedAttendee = _attendees[index].copyWith(
        isPresent: true,
        arrivalTime: DateTime.now(),
      );
      await HiveService.updateAttendee(updatedAttendee);
      await HiveService.logAttendanceChange(id, true);
      _attendees[index] = updatedAttendee;
      searchAttendee(_searchQuery);
    }
  }

  Future<void> showAttendanceDialog(Attendee attendee) async {
    final result = await _dialogService.showConfirmationDialog(
      title: attendee.name,
      description:
          'Current Status: ${attendee.isPresent ? "Present" : "Absent"}\n'
          'Do you want to change the attendance status?',
      confirmationTitle: attendee.isPresent ? 'Mark Absent' : 'Mark Present',
      cancelTitle: 'Cancel',
    );

    if (result?.confirmed == true) {
      await toggleAttendance(attendee.id);
    }
  }

  Future<void> toggleAttendance(String id) async {
    final index = _attendees.indexWhere((attendee) => attendee.id == id);
    if (index != -1) {
      final newStatus = !_attendees[index].isPresent;
      final updatedAttendee = _attendees[index].copyWith(
        isPresent: newStatus,
        arrivalTime: newStatus ? DateTime.now() : null,
      );
      await HiveService.updateAttendee(updatedAttendee);
      await HiveService.logAttendanceChange(id, newStatus);
      _attendees[index] = updatedAttendee;
      searchAttendee(_searchQuery);
    }
  }

  Future<void> addAttendee(String name, String gender) async {
    setBusy(true);
    try {
      final newAttendee = Attendee(
        id: (Random().nextInt(89) + 11).toString(),
        name: name,
        gender: gender,
        createdAt: DateTime.now(),
      );

      await HiveService.saveAttendee(newAttendee);
      _attendees.add(newAttendee);
      searchAttendee(_searchQuery);
    } catch (e) {
      setError(e);
    } finally {
      setBusy(false);
    }
  }
}
