/// Centrale plek voor alle UI-teksten. Geen hardcoded strings in widgets.
/// Voor echte meertaligheid kan dit later vervangen worden door Flutter's
/// gen-l10n (.arb-bestanden); de API blijft dan vergelijkbaar.
abstract final class AppStrings {
  static const appName = 'GolfGroep';

  // Auth
  static const login = 'Inloggen';
  static const email = 'E-mail';
  static const password = 'Wachtwoord';
  static const forgotPassword = 'Wachtwoord vergeten';
  static const resetEmailSent = 'Reset-link verzonden naar je e-mail.';
  static const loginFailed = 'Inloggen mislukt. Controleer je gegevens.';
  static const enterEmail = 'Vul een e-mailadres in';
  static const enterPassword = 'Vul een wachtwoord in';
  static const invalidEmail = 'Ongeldig e-mailadres';
  static const logout = 'Uitloggen';

  // Groups
  static const selectGroup = 'Kies een groep';
  static const myGroups = 'Mijn groepen';
  static const switchGroup = 'Wissel van groep';
  static const noGroups = 'Je bent nog geen lid van een groep.';
  static String memberCount(int n) => '$n leden';

  // Dashboard
  static const dashboard = 'Dashboard';
  static const nextPlayDay = 'Volgende speeldag';
  static const noUpcomingEvent = 'Geen geplande speeldag';
  static const openPolls = 'Openstaande polls';
  static const latestMessage = 'Laatste bericht';
  static const noMessages = 'Nog geen berichten';
  static String attendingCount(int present, int total) => '$present van $total aanwezig';

  // Agenda / events
  static const agenda = 'Agenda';
  static const noEvents = 'Geen komende evenementen';
  static const eventDetails = 'Speeldag';
  static const course = 'Golfbaan';
  static const date = 'Datum';
  static const teeTime = 'Starttijd';
  static const notes = 'Opmerkingen';
  static const present = 'Aanwezig';
  static const maybe = 'Misschien';
  static const absent = 'Afwezig';
  static const notResponded = 'Nog niet gereageerd';
  static const newEvent = 'Nieuwe speeldag';

  // Polls
  static const polls = 'Polls';
  static const noPolls = 'Geen actieve polls';
  static const pollDetails = 'Poll';
  static const closesOn = 'Sluit op';
  static const closed = 'Gesloten';
  static const vote = 'Stem';
  static const results = 'Resultaten';
  static String votesCount(int n) => n == 1 ? '1 stem' : '$n stemmen';
  static const newPoll = 'Nieuwe poll';

  // Members
  static const members = 'Leden';
  static const handicap = 'Handicap';
  static const addMember = 'Lid toevoegen';
  static const role = 'Rol';
  static const admin = 'Admin';
  static const member = 'Lid';

  // Notifications
  static const notifications = 'Meldingen';
  static const noNotifications = 'Geen meldingen';

  // Generic
  static const retry = 'Opnieuw proberen';
  static const cancel = 'Annuleren';
  static const save = 'Opslaan';
  static const somethingWentWrong = 'Er ging iets mis';
}
