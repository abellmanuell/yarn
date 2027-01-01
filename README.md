# Yarn

A social app built with Flutter.

```sh
flutter run
flutter analyze
flutter test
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
  domain/models/    Plain data classes
  data/
    repositories/   Source of truth: an abstract class and its implementation
    services/       Wrappers for the outside world: share sheet, sample data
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
- To move to a real backend, add new repository implementations and choose them
  in `config/dependencies.dart`. The data is bundled, so repositories are
  currently synchronous. Network calls will also need async methods, with
  loading and error states in the view models.
