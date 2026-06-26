# GolfGroep

Productieklare MVP voor het beheren van golfgroepen: **agenda, aanwezigheidsregistratie, polls en pushmeldingen**. Android + iOS, Flutter + Firebase.

## Tech stack

- **Flutter** (null safety, Material 3)
- **Firebase**: Authentication (email/password), Cloud Firestore, Cloud Messaging
- **Riverpod** (state management)
- **GoRouter** (routing met auth-redirect en bottom-navigation shell)
- **Clean Architecture** + Repository Pattern, feature-first

## Architectuur

Feature-first, met per feature drie lagen:

```
lib/
  core/         # routing, theme, errors (Failure/Result), l10n, utils, DI
  services/     # AuthService, FirestoreService, MessagingService (Firebase-abstracties)
  shared/       # gedeelde widgets (loading/error/empty)
  features/<feature>/
    domain/       # entities, repository-interfaces, use cases
    data/         # repository-implementaties (Firestore)
    presentation/ # Riverpod providers, screens, widgets
```

Features: `auth`, `groups`, `dashboard`, `events`, `polls`, `members`, `notifications`.

### Ontwerpkeuzes
- **Result/Either**: schrijfacties geven een `Result<T>` terug (`Success` / `ResultFailure`) zodat Firebase-excepties niet naar de UI lekken. Zie `core/errors/`.
- **Streams voor leesacties**: lijsten (events, polls, leden, meldingen) komen via `StreamProvider` live uit Firestore. Entiteiten bevatten hun eigen `fromMap`/`toMap`; de map-logica zit in de data-laag (repository-implementaties), de interfaces in de domain-laag.
- **Pure use cases** (`CalculatePollResults`, `SummarizeAttendance`, `SignInUseCase`) zijn los van Firebase en daardoor direct unit-testbaar.
- **Geen hardcoded strings**: alle UI-tekst staat in `core/l10n/app_strings.dart` (klaar om later te vervangen door Flutter gen-l10n `.arb`).

## Setup

1. **Dependencies**
   ```bash
   flutter pub get
   ```

2. **Firebase koppelen** (vervangt de placeholder `lib/firebase_options.dart`)
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   Plaats daarna `google-services.json` (Android, in `android/app/`) en
   `GoogleService-Info.plist` (iOS, in `ios/Runner/`). Zet in de Firebase-console
   **Authentication → Sign-in method → Email/Password** aan.

3. **Firestore rules deployen**
   ```bash
   firebase deploy --only firestore:rules,firestore:indexes
   ```

4. **(Optioneel) Push-notificaties** — de client subscribet op het topic
   `group_{groupId}`. Het versturen van de push gebeurt server-side. Een
   kant-en-klare starter staat in `functions/`:
   ```bash
   cd functions && npm install && firebase deploy --only functions
   ```

5. **Run**
   ```bash
   flutter run
   ```

## Datamodel (Firestore)

`users`, `groups`, `memberships`, `events`, `attendance`, `polls`, `votes`, `notifications`.

Conventies voor samengestelde document-id's (afgedwongen door de rules):
- `memberships`: `"{groupId}_{userId}"`
- `attendance`: `"{eventId}_{userId}"`
- `votes`: `"{pollId}_{userId}"`

## Security rules

`firestore.rules` met group-based permissions via helpers `isMember(groupId)` en
`isAdmin(groupId)`:
- Alleen leden lezen groepsdata.
- Alleen admins maken/wijzigen events, polls, memberships en versturen meldingen.
- Leden wijzigen uitsluitend hun **eigen** stem (`votes`) en aanwezigheid (`attendance`).

## Tests

```bash
flutter test
```
- Unit: `test/usecases/` (sign-in validatie, poll-resultaten, aanwezigheidstelling)
- Widget: `test/widgets/` (LoginScreen, EventCard)

## Eerste gebruik / seed

De rules staan toe dat een gebruiker zichzelf als **admin** aan een nieuwe groep
toevoegt (oprichter). Maak een eerste groep + membership aan vanuit de
Firebase-console of een seed-script, log daarna in met dat account.

## Niet in de MVP
Scorekaarten, handicapberekeningen, betalingen, WhatsApp-integratie.

## Bekende TODO's (in code gemarkeerd)
- `lib/firebase_options.dart` — vervangen via `flutterfire configure`.
- Admin-flows voor het **aanmaken** van events/polls (repositories + rules zijn
  aanwezig; UI-formulieren kun je analoog aan "Lid toevoegen" toevoegen).
- Gebruikersnamen in de deelnemerslijst van een event worden nu als userId
  getoond; cache desgewenst profielen voor weergavenamen.
