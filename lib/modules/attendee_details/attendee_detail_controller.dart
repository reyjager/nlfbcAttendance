import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import '../../models/attendee.dart';
import '../../services/hive_service.dart';
import '../../app/app.locator.dart';

class AttendeeDetailViewModel extends BaseViewModel {
  final SnackbarService _snackbarService = locator<SnackbarService>();
  
  Attendee _currentAttendee;
  Attendee get currentAttendee => _currentAttendee;
  
  AttendeeDetailViewModel(this._currentAttendee);

  Future<void> toggleAttendance() async {
    setBusy(true);
    try {
      final updatedAttendee = _currentAttendee.copyWith(
        isPresent: !_currentAttendee.isPresent,
        arrivalTime: !_currentAttendee.isPresent ? DateTime.now() : null,
      );
      
      await HiveService.updateAttendee(updatedAttendee);
      _currentAttendee = updatedAttendee;
      
      _snackbarService.showSnackbar(message: 'Attendance updated successfully');
      notifyListeners();
    } catch (e) {
      setError(e);
    } finally {
      setBusy(false);
    }
  }
}