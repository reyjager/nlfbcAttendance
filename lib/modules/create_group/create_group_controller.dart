import 'dart:math';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import '../../models/attendee.dart';
import '../../models/group.dart';
import '../../services/hive_service.dart';
import '../../app/app.locator.dart';

class CreateGroupViewModel extends BaseViewModel {
  final DialogService _dialogService = locator<DialogService>();
  final SnackbarService _snackbarService = locator<SnackbarService>();
  
  final TextEditingController groupNameController = TextEditingController();
  String _selectedLeaderId = '';
  List<Attendee> _attendees = [];
  List<Group> _groups = [];
  
  String get selectedLeaderId => _selectedLeaderId;
  List<Attendee> get attendees => _attendees;
  
  List<Attendee> get availableLeaders {
    final assignedLeaderIds = _groups.map((g) => g.leaderId).where((id) => id != null).toSet();
    return _attendees.where((attendee) => !assignedLeaderIds.contains(attendee.id)).toList();
  }
  List<Group> get groups => _groups;
  
  void setSelectedLeaderId(String id) {
    _selectedLeaderId = id;
    notifyListeners();
  }

  Future<void> initialize() async {
    await loadAttendees();
  }

  Future<void> loadAttendees() async {
    setBusy(true);
    try {
      final attendeesData = await HiveService.getAttendees();
      final groupsData = await HiveService.getGroups();
      _attendees = attendeesData;
      _groups = groupsData;
      notifyListeners();
    } catch (e) {
      setError(e);
    } finally {
      setBusy(false);
    }
  }

  Future<bool> createGroup() async {
    if (groupNameController.text.isEmpty || _selectedLeaderId.isEmpty) {
      _snackbarService.showSnackbar(message: 'Please fill all fields');
      return false;
    }
    
    // Check if leader is already assigned
    final isLeaderAlreadyAssigned = _groups.any((g) => g.leaderId == _selectedLeaderId);
    if (isLeaderAlreadyAssigned) {
      _snackbarService.showSnackbar(message: 'This person is already a leader of another group');
      return false;
    }

    setBusy(true);
    try {
      final newGroup = Group(
        id: (Random().nextInt(89) + 11).toString(),
        name: groupNameController.text,
        leaderId: _selectedLeaderId,
      );

      await HiveService.saveGroup(newGroup);
      _groups.add(newGroup);
      _snackbarService.showSnackbar(message: 'Group created successfully');
      groupNameController.clear();
      _selectedLeaderId = '';
      notifyListeners();
      return true;
    } catch (e) {
      setError(e);
      return false;
    } finally {
      setBusy(false);
    }
  }

  Future<void> showEditLeaderDialog(Group group) async {
    // This will be handled by the view
  }

  Future<void> updateGroupLeader(String groupId, String? newLeaderId) async {
    setBusy(true);
    try {
      final index = _groups.indexWhere((g) => g.id == groupId);
      if (index != -1) {
        final updatedGroup = _groups[index].copyWith(leaderId: newLeaderId);
        await HiveService.updateGroup(updatedGroup);
        _groups[index] = updatedGroup;
        _snackbarService.showSnackbar(message: 'Group leader updated successfully');
        notifyListeners();
      }
    } catch (e) {
      setError(e);
    } finally {
      setBusy(false);
    }
  }

  Future<void> deleteGroup(String groupId) async {
    final result = await _dialogService.showConfirmationDialog(
      title: 'Delete Group',
      description: 'Are you sure you want to delete this group?',
      confirmationTitle: 'Delete',
      cancelTitle: 'Cancel',
    );
    
    if (result?.confirmed == true) {
      setBusy(true);
      try {
        await HiveService.deleteGroup(groupId);
        _groups.removeWhere((g) => g.id == groupId);
        _snackbarService.showSnackbar(message: 'Group deleted successfully');
        notifyListeners();
      } catch (e) {
        setError(e);
      } finally {
        setBusy(false);
      }
    }
  }

  String getLeaderName(String leaderId) {
    if (leaderId.isEmpty) return 'No leader assigned';
    try {
      return _attendees.firstWhere((a) => a.id == leaderId).name;
    } catch (e) {
      return 'Unknown';
    }
  }

  @override
  void dispose() {
    groupNameController.dispose();
    super.dispose();
  }
}
