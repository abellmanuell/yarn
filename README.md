# Yarn

A social app built with Flutter.

```sh
flutter run
flutter analyze
flutter test
```

The app needs the [Yarn server](https://github.com/abellmanuell/yarn-s1) running.
It looks for it at `http://localhost:4000`, which suits the iOS simulator. For
anything else, say where it is:

```sh
flutter run --dart-define=API_URL=https://api.example.com
```

- **Android emulator or a phone over USB:** run `adb reverse tcp:4000 tcp:4000`
  and keep the default.
- **iPhone:** use your computer's address, such as `http://192.168.1.20:4000`, and
  set the server's `PUBLIC_URL` to the same, since links to photos start with it.
- **Released apps** need an `https://` address.

`integration_test/` runs the whole app against a running server, and creates a
new account each time:

```sh
flutter test integration_test --dart-define=API_URL=http://localhost:4000
```

## Architecture

Yarn follows Flutter's
[recommended architecture](https://docs.flutter.dev/app-architecture/guide):
MVVM for the UI, over a data layer of repositories and services.

```
lib/
  main.dart         App entry point
  config/           Dependency injection (provider)
  routing/          Every screen, paired with its view model
  domain/           Plain data classes, and the error shown to users
  data/
    repositories/   Source of truth: an abstract class and its implementation
    services/       Wrappers for the outside world: API, keychain, pickers
  ui/
    core/           Theme, formatting and widgets shared between features
    <feature>/
      view_models/  State and actions for a screen
      widgets/      The screen and its parts
```

Dependencies point one way: widgets → view models → repositories → services.

- Widgets hold layout and short-lived view state (focus, scroll position,
  current photo). They never touch a repository or service.
- View models depend on the abstract repositories, so they can be tested
  without a UI.
- Repositories throw an `AppException` with a message fit to show. View models
  keep it as state when loading fails; `attempt` shows it for a failed action.
- `PostRepository` holds the newest version of every post, so a reaction in one
  place shows everywhere. Reactions and saves show at once, and are undone if the
  server refuses them.
- `ApiClient` renews expired access tokens by itself. If the session has ended,
  the app returns to the sign-in screen.
- Repositories are made afresh for each signed-in user, in
  `config/dependencies.dart`.
- The server can't push yet, so `PollWhileVisible` asks for new messages while
  a screen that shows them is open.
- Stories are still sample data. The server doesn't have them yet.
