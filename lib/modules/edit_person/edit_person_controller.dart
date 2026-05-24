import 'dart:math';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import '../../models/attendee.dart';
import '../../services/hive_service.dart';
import '../../app/app.locator.dart';

class EditPersonViewModel extends BaseViewModel {
  final DialogService _dialogService = locator<DialogService>();

  
  List<Attendee> _attendees = [];
  List<Attendee> _filteredAttendees = [];
  String _searchQuery = '';
  
  List<Attendee> get attendees => _filteredAttendees;
  String get searchQuery => _searchQuery;
  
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
      _filteredAttendees = _attendees;
      notifyListeners();
    } catch (e) {
      setError(e);
    } finally {
      setBusy(false);
    }
  }

  void searchPerson(String query) {
    _searchQuery = query;
    if (query.isEmpty) {
      _filteredAttendees = List.from(_attendees);
    } else {
      _filteredAttendees = _attendees
          .where((attendee) => attendee.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }

  void prepareAddDialog() {
    nameController.clear();
    _selectedGender = 'Male';
    notifyListeners();
  }

  void prepareEditDialog(Attendee attendee) {
    nameController.text = attendee.name;
    final validGenders = ['Male', 'Female', 'Other'];
    _selectedGender = validGenders.contains(attendee.gender) ? attendee.gender! : 'Male';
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
      searchPerson(_searchQuery);
      return true;
    } catch (e) {
      setError(e);
      return false;
    } finally {
      setBusy(false);
    }
  }

  Future<bool> updateAttendee(String id) async {
    if (nameController.text.isEmpty) return false;

    setBusy(true);
    try {
      final index = _attendees.indexWhere((a) => a.id == id);
      if (index != -1) {
        final updatedAttendee = _attendees[index].copyWith(
          name: nameController.text,
          gender: _selectedGender.isEmpty ? null : _selectedGender,
        );
        await HiveService.updateAttendee(updatedAttendee);
        _attendees[index] = updatedAttendee;
        searchPerson(_searchQuery);
        return true;
      }
      return false;
    } catch (e) {
      setError(e);
      return false;
    } finally {
      setBusy(false);
    }
  }

  Future<void> deleteAttendee(String id) async {
    final result = await _dialogService.showConfirmationDialog(
      title: 'Delete Person',
      description: 'Are you sure you want to delete this person?',
      confirmationTitle: 'Delete',
      cancelTitle: 'Cancel',
    );
    
    if (result?.confirmed == true) {
      setBusy(true);
      try {
        await HiveService.deleteAttendee(id);
        _attendees.removeWhere((a) => a.id == id);
        searchPerson(_searchQuery);
      } catch (e) {
        setError(e);
      } finally {
        setBusy(false);
      }
    }
  }

  Future<void> showPersonDetails(Attendee attendee) async {
    await _dialogService.showDialog(
      title: attendee.name,
      description: 'ID: ${attendee.id}\n'
          'Status: ${attendee.isPresent ? "Present" : "Absent"}'
          '${attendee.arrivalTime != null ? '\nArrival: ${attendee.arrivalTime}' : ''}',
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }
}
