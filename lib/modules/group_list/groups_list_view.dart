import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'groups_list_controller.dart';

class GroupsListView extends StatelessWidget {
  const GroupsListView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<GroupsListViewModel>.reactive(
      viewModelBuilder: () => GroupsListViewModel(),
      onViewModelReady: (model) => model.initialize(),
      builder: (context, model, child) {
    
    return Scaffold(
      appBar: AppBar(title: const Text('Groups List')),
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
        child: ListView.builder(
          itemCount: model.groups.length,
          itemBuilder: (context, index) {
            final group = model.groups[index];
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
                title: Text('Group Name: ${group.name}'),
                subtitle: Text('Leader: ${model.getLeaderName(group.leaderId ?? 'None')}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => _showEditLeaderDialog(context, model, group),
                      icon: const Icon(Icons.edit),
                    ),
                    IconButton(
                      onPressed: () => model.deleteGroup(group.id),
                      icon: const Icon(Icons.delete),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
      },
    );
  }

  void _showEditLeaderDialog(BuildContext context, GroupsListViewModel model, group) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Group Leader'),
        content: DropdownButtonFormField<String>(
          value: group.leaderId,
          decoration: const InputDecoration(labelText: 'Select Leader'),
          items: model.attendees
              .map((attendee) => DropdownMenuItem(
                    value: attendee.id,
                    child: Text(attendee.name),
                  ))
              .toList(),
          onChanged: (value) {
            Navigator.pop(context);
            model.updateGroupLeader(group.id, value);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}