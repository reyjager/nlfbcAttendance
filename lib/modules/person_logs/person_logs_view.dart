import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';
import 'person_logs_controller.dart';
import '../../models/attendee.dart';

class PersonLogsView extends StatelessWidget {
  final Attendee attendee;

  const PersonLogsView({super.key, required this.attendee});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<PersonLogsViewModel>.reactive(
      viewModelBuilder: () => PersonLogsViewModel(attendee),
      onViewModelReady: (model) => model.initialize(),
      builder: (context, model, child) {
        return Scaffold(
          appBar: AppBar(title: Text('${attendee.name} - Logs')),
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
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Name: ${attendee.name}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ID: ${attendee.id}',
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Current Status: ${attendee.isPresent ? "Present" : "Absent"}',
                          style: TextStyle(
                            fontSize: 16,
                            color: attendee.isPresent
                                ? Colors.green
                                : Colors.red,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          attendee.createdAt != null
                              ? 'Created: ${attendee.createdAt!.day}/${attendee.createdAt!.month}/${attendee.createdAt!.year} ${attendee.createdAt!.hour}:${attendee.createdAt!.minute.toString().padLeft(2, '0')}'
                              : 'Created: Not recorded',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'History - Changes, Events & Instance Logs:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.builder(
                      itemCount: model.personLogs.length,
                      itemBuilder: (context, index) {
                        final log = model.personLogs[index];
                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(6),
                            color: log.action.contains('Present')
                                ? Colors.green.shade50
                                : log.action.contains('Absent')
                                ? Colors.red.shade50
                                : Colors.blue.shade50,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    log.action,
                                    style: TextStyle(
                                      color: log.action.contains('Present')
                                          ? Colors.green
                                          : log.action.contains('Absent')
                                          ? Colors.red
                                          : Colors.blue,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    '${log.timestamp.day}/${log.timestamp.month}/${log.timestamp.year} ${log.timestamp.hour}:${log.timestamp.minute.toString().padLeft(2, '0')}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                              if (log.details != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    log.details!,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
