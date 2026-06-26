/// Centrale routepaden.
abstract final class AppRoutes {
  static const login = '/login';
  static const groupSelection = '/groups';
  static const dashboard = '/dashboard';
  static const agenda = '/agenda';
  static const eventDetail = '/agenda/:eventId'; // pad
  static const polls = '/polls';
  static const pollDetail = '/polls/:pollId'; // pad
  static const members = '/members';
  static const notifications = '/notifications';

  static String eventDetailPath(String id) => '/agenda/$id';
  static String pollDetailPath(String id) => '/polls/$id';
}
