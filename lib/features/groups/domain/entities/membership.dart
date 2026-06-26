enum MemberRole {
  admin,
  member;

  static MemberRole fromString(String? value) =>
      value == 'admin' ? MemberRole.admin : MemberRole.member;

  String get asString => name;
  bool get isAdmin => this == MemberRole.admin;
}

class Membership {
  const Membership({
    required this.id,
    required this.groupId,
    required this.userId,
    required this.role,
  });

  final String id;
  final String groupId;
  final String userId;
  final MemberRole role;

  factory Membership.fromMap(String id, Map<String, dynamic> map) => Membership(
        id: id,
        groupId: (map['groupId'] ?? '') as String,
        userId: (map['userId'] ?? '') as String,
        role: MemberRole.fromString(map['role'] as String?),
      );

  Map<String, dynamic> toMap() => {
        'groupId': groupId,
        'userId': userId,
        'role': role.asString,
      };
}
