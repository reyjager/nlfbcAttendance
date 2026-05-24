import 'package:hive/hive.dart';

part 'group.g.dart';

@HiveType(typeId: 1)
class Group {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String? leaderId;

  @HiveField(3)
  final List<String> memberIds;

  @HiveField(4)
  final DateTime createdAt;

  Group({
    required this.id,
    required this.name,
    this.leaderId,
    List<String>? memberIds,
    DateTime? createdAt,
  }) : memberIds = memberIds ?? [],
       createdAt = createdAt ?? DateTime.now();

  Group copyWith({
    String? id,
    String? name,
    String? leaderId,
    List<String>? memberIds,
    DateTime? createdAt,
  }) {
    return Group(
      id: id ?? this.id,
      name: name ?? this.name,
      leaderId: leaderId ?? this.leaderId,
      memberIds: memberIds ?? this.memberIds,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
