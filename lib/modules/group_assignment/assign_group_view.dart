import 'package:flutter/material.dart';
import 'package:get/get.dart';
// import 'package:get/get_utils/src/extensions/export.dart';
import 'package:stacked/stacked.dart';
import 'assign_group_controller.dart';
import '../group_members/group_members_view.dart';

class AssignGroupView extends StatelessWidget {
  const AssignGroupView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<AssignGroupViewModel>.reactive(
      viewModelBuilder: () => AssignGroupViewModel(),
      onViewModelReady: (model) => model.initialize(),
      builder: (context, model, child) {
        return Scaffold(
          appBar: AppBar(title: const Text('Assign Groups')),
          body: model.isBusy
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      ElevatedButton(
                        onPressed: (model.isBusy || model.groups.length < 2)
                            ? null
                            : () => model.assignUnassignedAttendees(),
                        child: const Text('Assign Unassigned Members Randomly'),
                      ),
                      if (model.groups.length < 2)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'At least 2 groups required for assignment',
                            style: TextStyle(
                              color: Colors.red.shade700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      if (model.getUnassignedAttendees().isNotEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.shade300),
                          ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.warning,
                                  color: Colors.red.shade700,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Unassigned Attendees (${model.getUnassignedAttendees().length})',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.red.shade800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (model.getUnassignedAttendees().isEmpty)
                              Text(
                                'All attendees are assigned to groups',
                                style: TextStyle(color: Colors.green.shade700),
                              )
                            else
                              ...model.getUnassignedAttendees().map(
                                (attendee) => Container(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 3,
                                  ),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: Colors.red.shade200,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        attendee.isPresent
                                            ? Icons.person
                                            : Icons.person_outline,
                                        color: attendee.isPresent
                                            ? Colors.green
                                            : Colors.grey,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          attendee.name,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w500,
                                            color: attendee.isPresent
                                                ? Colors.black
                                                : Colors.grey.shade600,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        attendee.isPresent
                                            ? 'Present'
                                            : 'Absent',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: attendee.isPresent
                                              ? Colors.green
                                              : Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                        ),
                      const SizedBox(height: 16),
                      if (model.groups.isNotEmpty)
                        Column(
                          children: model.groups.asMap().entries.map((entry) {
                            final index = entry.key;
                            final group = entry.value;
                            final genderCount = model.getGroupGenderCount(
                              group,
                            );
                            final groupColor = model.getGroupColorByIndex(
                              index,
                            );

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: groupColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: groupColor.withOpacity(0.3),
                                ),
                              ),
                              child: InkWell(
                                onTap: () {
                                  print(
                                    'Group ID: ${group.id}, Leader ID: ${group.leaderId}, Member IDs: ${group.memberIds}',
                                  );
                                  Get.to(() => GroupMembersView(group: group));
                                },
                                borderRadius: BorderRadius.circular(8),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.group,
                                            color: groupColor,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              group.name,
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: groupColor,
                                              ),
                                            ),
                                          ),
                                          Icon(
                                            Icons.arrow_forward_ios,
                                            color: groupColor,
                                            size: 16,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'ID: ${group.id}',
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                      Text(
                                        'Leader: ${model.getLeaderName(group.leaderId)}',
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.male,
                                            color: Colors.blue,
                                            size: 16,
                                          ),
                                          Text(
                                            ' ${genderCount['male']}',
                                            style: const TextStyle(
                                              color: Colors.blue,
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          Icon(
                                            Icons.female,
                                            color: Colors.pink,
                                            size: 16,
                                          ),
                                          Text(
                                            ' ${genderCount['female']}',
                                            style: const TextStyle(
                                              color: Colors.pink,
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          Text(
                                            'Total: ${group.memberIds.length}',
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(
                                context,
                              ).primaryColor.withValues(alpha: 0.2),
                              spreadRadius: 2,
                              blurRadius: 5,
                            ),
                          ],
                        ),
                        // child: Column(
                        //   children: model.groups.map((group) {
                        //     return AnimatedContainer(
                        //       duration: Duration(milliseconds: 300),
                        //       decoration: BoxDecoration(
                        //         color: model.isBlinking
                        //             ? Colors.green.withValues(alpha: 0.3)
                        //             : Colors.transparent,
                        //         borderRadius: BorderRadius.circular(8),
                        //       ),
                        //       child: Card(
                        //         color: Theme.of(context).primaryColor,
                        //         child: ExpansionTile(
                        //           iconColor: Colors.white,
                        //           collapsedIconColor: Colors.white,
                        //           title: Text(
                        //             'Group Name: ${group.name}',
                        //             style: TextStyle(color: Colors.white),
                        //           ),
                        //           subtitle: Column(
                        //             crossAxisAlignment: CrossAxisAlignment.start,
                        //             children: [
                        //               Text(
                        //                 'Leader: ${model.getLeaderName(group.leaderId ?? 'None')}',
                        //                 style: TextStyle(color: Colors.white70),
                        //               ),
                        //               // Text(
                        //               //   model.getGenderCount(group),
                        //               //   style: TextStyle(
                        //               //     color: Colors.white60,
                        //               //     fontSize: 12,
                        //               //   ),
                        //               // ),
                        //             ],
                        //           ),
                        //           children: [
                        //             ...group.memberIds
                        //                 .map(
                        //                   (memberId) => Container(
                        //                     margin: EdgeInsets.symmetric(
                        //                       horizontal: 8,
                        //                       vertical: 2,
                        //                     ),
                        //                     decoration: BoxDecoration(
                        //                       border: Border.all(
                        //                         color: Colors.grey.shade300,
                        //                       ),
                        //                       borderRadius: BorderRadius.circular(4),
                        //                       color: Colors.grey.shade50,
                        //                     ),
                        //                     child: ListTile(
                        //                       title: Text(
                        //                         model.getMemberName(memberId),
                        //                       ),
                        //                       dense: true,
                        //                     ),
                        //                   ),
                        //                 )
                        //                 .toList(),
                        //           ],
                        //         ),
                        //       ),
                        //     );
                        //   }).toList(),
                        // ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
