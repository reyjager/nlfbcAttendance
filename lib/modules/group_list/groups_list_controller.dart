import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import '../../models/attendee.dart';
import '../../models/group.dart';
import '../../services/hive_service.dart';
import '../../app/app.locator.dart';

class GroupsListViewModel extends BaseViewModel {
  final DialogService _dialogService = locator<DialogService>();
  final SnackbarService _snackbarService = locator<SnackbarService>();

  List<Group> _groups = [];
  List<Attendee> _attendees = [];

  List<Group> get groups => _groups;
  List<Attendee> get attendees => _attendees;

  Future<void> initialize() async {
    await loadData();
  }

  Future<void> loadData() async {
    setBusy(true);
    try {
      final groupsData = await HiveService.getGroups();
      final attendeesData = await HiveService.getAttendees();
      _groups = groupsData;
      _attendees = attendeesData;
      notifyListeners();
    } catch (e) {
      setError(e);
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
        _snackbarService.showSnackbar(
          message: 'Group leader updated successfully',
        );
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
}
