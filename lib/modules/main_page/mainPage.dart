import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stacked/stacked.dart';
import 'main_controller.dart';
import '../../theme/app_theme.dart';
import '../attendance/attendance_view.dart';
import '../attendees/attendees_view.dart';
import '../create_group/create_group_view.dart';
import '../group_assignment/assign_group_view.dart';
import '../edit_person/edit_person_view.dart';
import '../attendance_list/attendance_list_view.dart';

class Mainpage extends StatelessWidget {
  const Mainpage({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<MainViewModel>.reactive(
      viewModelBuilder: () => MainViewModel(),
      builder: (context, model, child) {
        final List<Map<String, dynamic>> menuItems = [
          {
            'name': 'Attendance',
            'description': 'Search & mark attendance',
            'onPressed': () => Get.to(() => AttendanceView()),
          },
          {
            'name': 'Attendees',
            'description': 'View all expected attendees',
            'onPressed': () => Get.to(() => AttendeesView()),
          },
          {
            'name': 'Create Group',
            'description': 'Create groups with leaders',
            'onPressed': () => Get.to(() => CreateGroupView()),
          },
          {
            'name': 'Assign Group',
            'description': 'Randomly assign members',
            'onPressed': () => Get.to(() => AssignGroupView()),
          },
          {
            'name': 'Edit Person',
            'description': 'Add, edit & delete people',
            'onPressed': () => Get.to(() => EditPersonView()),
          },
          {
            'name': 'Attendance List',
            'description': 'View present attendees',
            'onPressed': () => Get.to(() => AttendanceListView()),
          },
        ];

        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppTheme.primaryColor,
            title: const Text(
              'NLFBC Attendance',
              style: TextStyle(color: Colors.white),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1,
              children: menuItems
                  .map(
                    (item) => Container(
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ElevatedButton(
                        onPressed: item['onPressed'],
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              item['name'],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item['description'],
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        );
      },
    );
  }
}
