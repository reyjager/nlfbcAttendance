import 'dart:math';

import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import '../../models/attendee.dart';
import '../../services/hive_service.dart';
import '../../app/app.locator.dart';

class AttendeesViewModel extends BaseViewModel {
  // final NavigationService _navigationService = locator<NavigationService>();
  // final DialogService _dialogService = locator<DialogService>();
  final SnackbarService _snackbarService = locator<SnackbarService>();

  List<Attendee> _attendees = [];
  List<Attendee> get attendees => _attendees;

  final TextEditingController nameController = TextEditingController();
  String _selectedGender = 'Male';
  String get selectedGender => _selectedGender;

  void setSelectedGender(String gender) {
    _selectedGender = gender;
    notifyListeners();
  }

  Future<void> initialize() async {
    await loadAttendees();
  }

  Future<void> loadAttendees() async {
    setBusy(true);
    try {
      _attendees = await HiveService.getAttendees();
      notifyListeners();
    } catch (e) {
      setError(e);
    } finally {
      setBusy(false);
    }
  }

  void navigateToPersonLogs(Attendee attendee) {
    // Navigation will be handled by the view
  }

  void prepareAddDialog() {
    nameController.clear();
    _selectedGender = 'Male';
    notifyListeners();
  }

  Future<bool> addAttendee() async {
    if (nameController.text.isEmpty) return false;

    setBusy(true);
    try {
      final newAttendee = Attendee(
        id: (Random().nextInt(89) + 11).toString(),
        name: nameController.text,
        gender: _selectedGender.isEmpty ? null : _selectedGender,
        createdAt: DateTime.now(),
      );

      await HiveService.saveAttendee(newAttendee);
      _attendees.add(newAttendee);
      notifyListeners();

      _snackbarService.showSnackbar(message: 'Person added successfully');
      return true;
    } catch (e) {
      setError(e);
      return false;
    } finally {
      setBusy(false);
    }
  }
}
