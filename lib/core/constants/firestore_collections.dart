/// Centrale namen voor Firestore-collecties (geen hardcoded strings verspreid).
abstract final class Fs {
  static const users = 'users';
  static const groups = 'groups';
  static const memberships = 'memberships';
  static const events = 'events';
  static const attendance = 'attendance';
  static const polls = 'polls';
  static const votes = 'votes';
  static const notifications = 'notifications';

  /// Document-id conventies voor "samengestelde sleutels".
  static String membershipId(String groupId, String userId) => '${groupId}_$userId';
  static String attendanceId(String eventId, String userId) => '${eventId}_$userId';
  static String voteId(String pollId, String userId) => '${pollId}_$userId';

  /// FCM-topic per groep.
  static String groupTopic(String groupId) => 'group_$groupId';
}
