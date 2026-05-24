import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import 'attendance_controller.dart';
import '../../app/app.locator.dart';

class AttendanceView extends StackedView<AttendanceViewModel> {
  const AttendanceView({super.key});

  @override
  Widget builder(
    BuildContext context,
    AttendanceViewModel viewModel,
    Widget? child,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Attendance',
          style: TextStyle(color: Color.fromARGB(255, 200, 190, 96)),
        ),
        actions: [
          IconButton(
            onPressed: () => _showAddDialog(context, viewModel),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              onChanged: viewModel.searchAttendee,
              decoration: const InputDecoration(
                labelText: 'Search Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text(
                    'Total: ${viewModel.totalCount}',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Male: ${viewModel.maleCount}',
                    style: TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Female: ${viewModel.femaleCount}',
                    style: TextStyle(
                      color: Colors.pink,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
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
                    : ListView.builder(
                        itemCount: viewModel.filteredAttendees.length,
                        itemBuilder: (context, index) {
                          final attendee = viewModel.filteredAttendees[index];
                          return Container(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: viewModel
                                    .getGroupColor(attendee.id)
                                    .withOpacity(0.5),
                              ),
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.1),
                                  spreadRadius: 1,
                                  blurRadius: 3,
                                ),
                              ],
                              color: viewModel
                                  .getGroupColor(attendee.id)
                                  .withOpacity(0.1),
                            ),
                            child: ListTile(
                              title: Text(
                                attendee.name,
                                style: TextStyle(
                                  color: attendee.isPresent
                                      ? Colors.green
                                      : null,
                                ),
                              ),
                              subtitle: Text(
                                'Group: ${viewModel.getGroupName(attendee.id)}',
                                style: TextStyle(
                                  color: viewModel.getGroupColor(attendee.id),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              trailing: ElevatedButton(
                                onPressed: () =>
                                    viewModel.markAttendance(attendee.id),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: attendee.isPresent
                                      ? Colors.green
                                      : null,
                                ),
                                child: Text(
                                  attendee.isPresent
                                      ? 'Present'
                                      : 'Mark Present',
                                  style: TextStyle(
                                    color: attendee.isPresent
                                        ? Colors.white
                                        : null,
                                  ),
                                ),
                              ),
                              onTap: () =>
                                  viewModel.showAttendanceDialog(attendee),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  AttendanceViewModel viewModelBuilder(BuildContext context) =>
      AttendanceViewModel();

  @override
  void onViewModelReady(AttendanceViewModel viewModel) =>
      viewModel.initialize();

  void _showAddDialog(BuildContext context, AttendanceViewModel viewModel) {
    final nameController = TextEditingController();
    String selectedGender = 'Male';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Expected Attendee'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedGender,
                decoration: const InputDecoration(labelText: 'Gender'),
                items: ['Male', 'Female', 'Other']
                    .map(
                      (gender) =>
                          DropdownMenuItem(value: gender, child: Text(gender)),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => selectedGender = value ?? 'Male'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (nameController.text.isNotEmpty) {
                  await viewModel.addAttendee(
                    nameController.text,
                    selectedGender,
                  );
                  Navigator.pop(context);
                  locator<SnackbarService>().showSnackbar(
                    message: 'Attendee added successfully',
                  );
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}
