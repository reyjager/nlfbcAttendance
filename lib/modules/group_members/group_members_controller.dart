import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import '../../models/attendee.dart';
import '../../models/group.dart';
import '../../services/hive_service.dart';

class GroupMembersViewModel extends BaseViewModel {
  final Group group;
  
  List<Attendee> _members = [];
  List<Attendee> get members => _members;
  
  GroupMembersViewModel(this.group);

  Future<void> initialize() async {
    await loadMembers();
  }

  Future<void> loadMembers() async {
    setBusy(true);
    try {
      final allAttendees = await HiveService.getAttendees();
      _members = allAttendees.where((attendee) => group.memberIds.contains(attendee.id)).toList();
      notifyListeners();
    } catch (e) {
      setError(e);
    } finally {
      setBusy(false);
    }
  }

  String getLeaderName() {
    if (group.leaderId == null) return 'None';
    try {
      final leader = _members.firstWhere((m) => m.id == group.leaderId);
      return leader.name;
    } catch (e) {
      return 'Unknown';
    }
  }

  int get maleCount => _members.where((m) => m.gender?.toLowerCase() == 'male').length;
  int get femaleCount => _members.where((m) => m.gender?.toLowerCase() == 'female').length;

  Color getGroupColor() {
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
    return colors[group.id.hashCode % colors.length];
  }
}