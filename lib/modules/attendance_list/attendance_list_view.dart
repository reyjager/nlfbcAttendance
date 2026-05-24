import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'attendance_list_controller.dart';

class AttendanceListView extends StackedView<AttendanceListViewModel> {
  const AttendanceListView({super.key});

  @override
  Widget builder(BuildContext context, AttendanceListViewModel viewModel, Widget? child) {
    
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance List')),
      body: Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 5,
            ),
          ],
        ),
        child: viewModel.isBusy
            ? Center(child: CircularProgressIndicator())
            : viewModel.presentAttendees.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people_outline, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No present attendees',
                          style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Mark attendance in the Attendance tab',
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
          itemCount: viewModel.presentAttendees.length,
          itemBuilder: (context, index) {
            final attendee = viewModel.presentAttendees[index];
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 3,
                  ),
                ],
                color: Colors.white,
              ),
              child: ListTile(
                leading: const Icon(Icons.check_circle, color: Colors.green),
                title: Text(attendee.name),
                subtitle: Text('ID: ${attendee.id}'),
                trailing: Text(
                  attendee.arrivalTime != null 
                    ? '${attendee.arrivalTime!.hour}:${attendee.arrivalTime!.minute.toString().padLeft(2, '0')}'
                    : 'No time recorded',
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  AttendanceListViewModel viewModelBuilder(BuildContext context) => AttendanceListViewModel();

  @override
  void onViewModelReady(AttendanceListViewModel viewModel) => viewModel.initialize();
}