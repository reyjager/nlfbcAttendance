import 'package:stacked/stacked.dart';
import '../../models/attendee.dart';
import '../../services/hive_service.dart';

class AttendanceListViewModel extends BaseViewModel {
  List<Attendee> _presentAttendees = [];
  List<Attendee> get presentAttendees => _presentAttendees;

  Future<void> initialize() async {
    await loadPresentAttendees();
  }

  Future<void> loadPresentAttendees() async {
    setBusy(true);
    try {
      final data = await HiveService.getAttendees();
      print('Total attendees: ${data.length}');
      print('Present attendees: ${data.where((a) => a.isPresent).length}');
      _presentAttendees = data.where((attendee) => attendee.isPresent).toList();
      print('Filtered present attendees: ${_presentAttendees.length}');
      notifyListeners();
    } catch (e) {
      print('Error loading attendees: $e');
      setError(e);
    } finally {
      setBusy(false);
    }
  }

  void navigateToPersonLogs(Attendee attendee) {
    // Navigation will be handled by the view
  }
}
