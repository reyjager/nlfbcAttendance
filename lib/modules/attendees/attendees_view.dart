import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'attendees_controller.dart';
import '../person_logs/person_logs_view.dart';

class AttendeesView extends StackedView<AttendeesViewModel> {
  const AttendeesView({super.key});

  @override
  Widget builder(
    BuildContext context,
    AttendeesViewModel viewModel,
    Widget? child,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Attendees'),
        actions: [
          IconButton(
            onPressed: () => _showAddDialog(context, viewModel),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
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
            : ListView.builder(
                itemCount: viewModel.attendees.length,
                itemBuilder: (context, index) {
                  final attendee = viewModel.attendees[index];
                  return Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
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
                      title: Text(
                        attendee.name,
                        style: TextStyle(
                          color: attendee.isPresent ? Colors.green : null,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ID: ${attendee.id}'),
                          if (attendee.gender != null)
                            Text('Gender: ${attendee.gender}'),
                        ],
                      ),
                      trailing: Icon(
                        attendee.isPresent
                            ? Icons.check_circle
                            : Icons.circle_outlined,
                        color: attendee.isPresent ? Colors.green : Colors.grey,
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              PersonLogsView(attendee: attendee),
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  void _showAddDialog(BuildContext context, AttendeesViewModel viewModel) {
    viewModel.prepareAddDialog();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Person'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: viewModel.nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: viewModel.selectedGender,
              decoration: const InputDecoration(labelText: 'Gender'),
              items: const [
                DropdownMenuItem(value: 'Male', child: Text('Male')),
                DropdownMenuItem(value: 'Female', child: Text('Female')),
                DropdownMenuItem(value: 'Other', child: Text('Other')),
              ],
              onChanged: (value) =>
                  viewModel.setSelectedGender(value ?? 'Male'),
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
              final success = await viewModel.addAttendee();
              if (success) Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  AttendeesViewModel viewModelBuilder(BuildContext context) =>
      AttendeesViewModel();

  @override
  void onViewModelReady(AttendeesViewModel viewModel) => viewModel.initialize();
}
