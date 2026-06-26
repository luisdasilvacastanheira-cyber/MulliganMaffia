import '../../../groups/domain/entities/membership.dart';

/// Samengestelde view: membership + bijbehorend gebruikersprofiel.
class Member {
  const Member({
    required this.userId,
    required this.name,
    required this.email,
    required this.role,
    this.handicap,
  });

  final String userId;
  final String name;
  final String email;
  final MemberRole role;
  final double? handicap;
}
