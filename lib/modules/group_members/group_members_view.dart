import 'package:flutter/material.dart';
import 'package:nlfbcattendance/theme/app_theme.dart';
import 'package:stacked/stacked.dart';
import '../../models/group.dart';
import 'group_members_controller.dart';

class GroupMembersView extends StatelessWidget {
  final Group group;

  const GroupMembersView({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<GroupMembersViewModel>.reactive(
      viewModelBuilder: () => GroupMembersViewModel(group),
      onViewModelReady: (model) => model.initialize(),
      builder: (context, model, child) {
        final groupColor = model.getGroupColor();

        return Scaffold(
          appBar: AppBar(
            title: Text(group.name),
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.white,
          ),
          body: model.isBusy
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: groupColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: groupColor.withOpacity(0.3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Group ID: ${group.id}',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            Text(
                              'Leader: ${model.getLeaderName()}',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(Icons.male, color: Colors.blue, size: 16),
                                Text(
                                  ' ${model.maleCount}',
                                  style: const TextStyle(color: Colors.blue),
                                ),
                                const SizedBox(width: 16),
                                Icon(
                                  Icons.female,
                                  color: Colors.pink,
                                  size: 16,
                                ),
                                Text(
                                  ' ${model.femaleCount}',
                                  style: const TextStyle(color: Colors.pink),
                                ),
                                const SizedBox(width: 16),
                                Text(
                                  'Total: ${model.members.length}',
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Members',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryColor,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: model.members.isEmpty
                            ? Center(
                                child: Text(
                                  'No members in this group',
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              )
                            : ListView.builder(
                                itemCount: model.members.length,
                                itemBuilder: (context, index) {
                                  final member = model.members[index];
                                  final isLeader = member.id == group.leaderId;

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: groupColor.withOpacity(0.3),
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.grey.withOpacity(0.1),
                                          spreadRadius: 1,
                                          blurRadius: 3,
                                        ),
                                      ],
                                    ),
                                    child: ListTile(
                                      leading: CircleAvatar(
                                        backgroundColor: groupColor.withOpacity(
                                          0.2,
                                        ),
                                        child: Icon(
                                          member.gender?.toLowerCase() == 'male'
                                              ? Icons.male
                                              : Icons.female,
                                          color: groupColor,
                                        ),
                                      ),
                                      title: Row(
                                        children: [
                                          Expanded(child: Text(member.name)),
                                          if (isLeader)
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Colors.amber,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: const Text(
                                                'Leader',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      subtitle: Text('ID: ${member.id}'),
                                      trailing: Icon(
                                        member.isPresent
                                            ? Icons.check_circle
                                            : Icons.cancel,
                                        color: member.isPresent
                                            ? Colors.green
                                            : Colors.red,
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
