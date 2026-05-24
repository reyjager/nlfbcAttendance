import 'package:stacked/stacked.dart';
import '../../models/attendee.dart';
import '../../models/person_log.dart';
import '../../services/hive_service.dart';

class PersonLogsViewModel extends BaseViewModel {
  final Attendee attendee;

  List<PersonLog> _personLogs = [];
  List<PersonLog> get personLogs => _personLogs;

  PersonLogsViewModel(this.attendee);

  Future<void> initialize() async {
    await loadPersonLogs();
  }

  Future<void> loadPersonLogs() async {
    setBusy(true);
    try {
      _personLogs = await HiveService.getPersonLogs(attendee.id);
      notifyListeners();
    } catch (e) {
      setError(e);
    } finally {
      setBusy(false);
    }
  }
}
