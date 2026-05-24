import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import 'edit_person_controller.dart';
import '../../app/app.locator.dart';

class EditPersonView extends StatelessWidget {
  const EditPersonView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<EditPersonViewModel>.reactive(
      viewModelBuilder: () => EditPersonViewModel(),
      onViewModelReady: (model) => model.initialize(),
      builder: (context, model, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Edit Person'),
            actions: [
              IconButton(
                onPressed: () => _showAddDialog(context, model),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  onChanged: model.searchPerson,
                  decoration: const InputDecoration(
                    labelText: 'Search Person',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.search),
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
                    child: ListView.builder(
                      itemCount: model.attendees.length,
                      itemBuilder: (context, index) {
                        final attendee = model.attendees[index];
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
                            subtitle: Text('ID: ${attendee.id}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: () =>
                                      _showEditDialog(context, model, attendee),
                                  icon: const Icon(Icons.edit),
                                ),
                                IconButton(
                                  onPressed: () async {
                                    await model.deleteAttendee(attendee.id);
                                    locator<SnackbarService>().showCustomSnackBar(
                                      message: 'Person deleted successfully',
                                      variant: 'theme',
                                    );
                                  },
                                  icon: const Icon(Icons.delete),
                                ),
                              ],
                            ),
                            onTap: () => model.showPersonDetails(attendee),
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
      },
    );
  }

  void _showAddDialog(BuildContext context, EditPersonViewModel model) {
    model.prepareAddDialog();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Person'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: model.nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: model.selectedGender,
              decoration: const InputDecoration(labelText: 'Gender'),
              items: ['Male', 'Female', 'Other']
                  .map(
                    (gender) =>
                        DropdownMenuItem(value: gender, child: Text(gender)),
                  )
                  .toList(),
              onChanged: (value) => model.setSelectedGender(value ?? 'Male'),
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
              if (await model.addAttendee()) {
                Navigator.pop(context);
                locator<SnackbarService>().showCustomSnackBar(
                  message: 'Person added successfully',
                  variant: 'theme',
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(
    BuildContext context,
    EditPersonViewModel model,
    attendee,
  ) {
    model.prepareEditDialog(attendee);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Person'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: model.nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: model.selectedGender,
              decoration: const InputDecoration(labelText: 'Gender'),
              items: ['Male', 'Female', 'Other']
                  .map(
                    (gender) =>
                        DropdownMenuItem(value: gender, child: Text(gender)),
                  )
                  .toList(),
              onChanged: (value) => model.setSelectedGender(value ?? 'Male'),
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
              if (await model.updateAttendee(attendee.id)) {
                Navigator.pop(context);
                locator<SnackbarService>().showCustomSnackBar(
                  message: 'Person updated successfully',
                  variant: 'theme',
                );
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }
}
