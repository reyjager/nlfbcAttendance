import 'dart:math' show Random;

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:stacked/stacked.dart';
import '../../models/attendee.dart';
import '../../models/group.dart';
import '../../services/hive_service.dart';

class AssignGroupViewModel extends BaseViewModel {
  final groupBox = Hive.box<Group>('groups');
  final attendeeBox = Hive.box<Attendee>('attendees');

  final Map<String, Map<String, int>> groupGenderCount = {};

  List<Attendee> _attendees = [];
  List<Group> _groups = [];
  bool _isBlinking = false;

  List<Attendee> get attendees => _attendees;
  List<Group> get groups => _groups;
  bool get isBlinking => _isBlinking;

  Future<void> initialize() async {
    await loadData();
  }

  Future<void> loadData() async {
    setBusy(true);
    try {
      _attendees = await HiveService.getAttendees();
      _groups = await HiveService.getGroups();
      notifyListeners();
    } catch (e) {
      setError(e);
    } finally {
      setBusy(false);
    }
  }

  List<Attendee> getUnassignedAttendees() {
    final assignedIds = _groups.expand((group) => group.memberIds).toSet();
    return _attendees
        .where((attendee) => !assignedIds.contains(attendee.id))
        .toList();
  }

  String getLeaderName(String? leaderId) {
    if (leaderId == null) return 'None';
    try {
      final leader = _attendees.firstWhere((a) => a.id == leaderId);
      return leader.name;
    } catch (e) {
      return 'Unknown';
    }
  }

  Map<String, int> getGroupGenderCount(Group group) {
    int maleCount = 0;
    int femaleCount = 0;

    for (final memberId in group.memberIds) {
      try {
        final member = _attendees.firstWhere((a) => a.id == memberId);
        final gender = member.gender?.toLowerCase();
        if (gender == 'male' || gender == 'm') {
          maleCount++;
        } else if (gender == 'female' || gender == 'f') {
          femaleCount++;
        }
      } catch (e) {
        // Member not found, skip
      }
    }

    return {'male': maleCount, 'female': femaleCount};
  }

  Color getGroupColorByIndex(int index) {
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
    return colors[index % colors.length];
  }

  Future<void> assignUnassignedAttendees() async {
    setBusy(true);
    try {
      if (_groups.length < 2) {
        setError(
          'At least 2 groups are required for assignment. Please create more groups first.',
        );
        return;
      }

      final random = Random();
      final unassignedAttendees = getUnassignedAttendees();

      if (unassignedAttendees.isEmpty) {
        return;
      }
      final groupGenderCounts = _calculateGroupGenderCounts();

      for (final attendee in unassignedAttendees) {
        final gender = attendee.gender?.toLowerCase();
        String? selectedGroupId;

        if (gender == 'male' || gender == 'm') {
          print("hallo");
          selectedGroupId = _findGroupWithLeastGender(
            groupGenderCounts,
            'male',
            random,
          );
        } else if (gender == 'female' || gender == 'f') {
          selectedGroupId = _findGroupWithLeastGender(
            groupGenderCounts,
            'female',
            random,
          );
        } else {
          selectedGroupId = _groups[random.nextInt(_groups.length)].id;
        }

        if (selectedGroupId != null) {
          // Add attendee to group's memberIds
          final groupIndex = _groups.indexWhere((g) => g.id == selectedGroupId);
          if (groupIndex != -1) {
            final updatedGroup = _groups[groupIndex].copyWith(
              memberIds: [..._groups[groupIndex].memberIds, attendee.id],
            );
            await HiveService.updateGroup(updatedGroup);
            _groups[groupIndex] = updatedGroup;

            // Update local counts
            if (gender == 'male' || gender == 'm') {
              groupGenderCounts[selectedGroupId]!['male'] =
                  groupGenderCounts[selectedGroupId]!['male']! + 1;
            } else if (gender == 'female' || gender == 'f') {
              groupGenderCounts[selectedGroupId]!['female'] =
                  groupGenderCounts[selectedGroupId]!['female']! + 1;
            }
          }
        }
      }

      notifyListeners();
    } catch (e) {
      setError(e);
    } finally {
      setBusy(false);
    }
  }

  Map<String, Map<String, int>> _calculateGroupGenderCounts() {
    final counts = <String, Map<String, int>>{};

    // Initialize counts
    for (final group in _groups) {
      counts[group.id] = {'male': 0, 'female': 0};

      // Count genders for assigned members
      for (final memberId in group.memberIds) {
        final attendee = _attendees.firstWhere(
          (a) => a.id == memberId,
          orElse: () => _attendees.first,
        );
        if (attendee.id == memberId) {
          final gender = attendee.gender?.toLowerCase();
          if (gender == 'male' || gender == 'm') {
            counts[group.id]!['male'] = counts[group.id]!['male']! + 1;
          } else if (gender == 'female' || gender == 'f') {
            counts[group.id]!['female'] = counts[group.id]!['female']! + 1;
          }
        }
      }
    }

    return counts;
  }

  String? _findGroupWithLeastGender(
    Map<String, Map<String, int>> counts,
    String gender,
    Random random,
  ) {
    // Find minimum count for the specified gender
    final minCount = counts.values
        .map((c) => c[gender]!)
        .reduce((a, b) => a < b ? a : b);
    // Get groups with minimum count
    final candidateGroups = counts.entries
        .where((entry) => entry.value[gender] == minCount)
        .map((entry) => entry.key)
        .toList();

    print('object');
    if (candidateGroups.isEmpty) return null;

    // Randomly select from candidate groups
    return candidateGroups[random.nextInt(candidateGroups.length)];
  }
}
