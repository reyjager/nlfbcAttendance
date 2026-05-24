import 'package:hive/hive.dart';

part 'attendee.g.dart';

@HiveType(typeId: 0)
class Attendee {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final int? numberId;

  @HiveField(3)
  final DateTime? arrivalTime;

  @HiveField(4)
  final bool isPresent;

  @HiveField(5)
  final bool isLeader;

  @HiveField(6)
  final String? groupId;

  @HiveField(7)
  final DateTime? createdAt;

  @HiveField(8)
  final String? gender;

  Attendee({
    required this.id,
    required this.name,
    this.numberId,
    this.arrivalTime,
    this.isPresent = false,
    this.isLeader = false,
    this.groupId,
    DateTime? createdAt,
    this.gender,
  }) : createdAt = createdAt;

  Attendee copyWith({
    String? id,
    String? name,
    int? numberId,
    DateTime? arrivalTime,
    bool? isPresent,
    bool? isLeader,
    String? groupId,
    DateTime? createdAt,
    String? gender,
  }) {
    return Attendee(
      id: id ?? this.id,
      name: name ?? this.name,
      numberId: numberId ?? this.numberId,
      arrivalTime: arrivalTime ?? this.arrivalTime,
      isPresent: isPresent ?? this.isPresent,
      isLeader: isLeader ?? this.isLeader,
      groupId: groupId ?? this.groupId,
      createdAt: createdAt ?? this.createdAt,
      gender: gender ?? this.gender,
    );
  }
}
