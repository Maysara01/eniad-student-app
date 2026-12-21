# ENIAD Student App

A Flutter mobile application built step by step during the ENIAD mobile development practical work (TP01–TP07). The app combines a student profile screen with a modules catalog that supports favorites and local CRUD operations.

## Features

- **Student profile (Home)**
  - Editable profile form (full name, field of study, academic email)
  - Form validation and confirmation before saving
  - Profile preview card with favorite toggle and visibility switches
  - Responsive layout (single-column on small screens, two-column on wide screens)

- **Modules catalog**
  - Loads the teaching modules list from a remote JSON endpoint
  - Loading, error (with retry), and empty states
  - Pull-to-refresh
  - Module details screen (code, field, hours, description)
  - Favorite/unfavorite modules (shared state across screens)

- **Favorites**
  - Dedicated favorites view with live count
  - Favorites stay in sync with the catalog

- **Local module management (TP07)**
  - Add a module (form with validation, unique code, `Mxx` code format)
  - Edit a module (code locked)
  - Delete a module with confirmation
  - Changes are applied locally in the app state

## Tech Stack

- **Flutter** (Material 3 widgets)
- **Dart** (`sdk: ^3.13.7`)
- **provider** — shared app state (`ChangeNotifier`)
- **http** — remote catalog fetch

## Project Structure

```text
lib/
  main.dart                     # App entry point + Provider setup
  models/
    teaching_module.dart        # TeachingModule model (+ fromJson)
  providers/
    modules_provider.dart       # Shared catalog/favorites state + local CRUD
  services/
    module_service.dart         # Remote catalog fetch (HTTP + JSON)
  screens/
    main_screen.dart            # Main navigation (Profil / Modules / Favoris)
    home_screen.dart            # Student profile screen
    modules_screen.dart         # Modules catalog / favorites list
    module_detail_screen.dart   # Module details + favorite action
    module_form_screen.dart     # Add/edit module form
test/
  widget_test.dart              # App smoke test
  tp04_test.dart                # TP04 navigation/favorites scenarios
  tp07_test.dart                # TP07 CRUD/form scenarios
docs/
  tp/                           # Course practical work PDFs (TP01–TP07)
  images/                       # Reference UI image
```

## Data Source

The modules catalog is fetched from:

`https://pr-boudchiche.net/api/flutter/modules.json`

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) installed
- A device/emulator (Chrome, Android, iOS, Windows, etc.)

### Run locally

```bash
flutter pub get
flutter run
```

### Run tests

```bash
flutter test
```

### Analyze

```bash
flutter analyze
```

## Notes

- Module add/edit/delete operations are **local to the current app session** (the remote JSON catalog is read-only).
- The `docs/tp/` folder contains the TP instructions used to build the project incrementally.

## Author

ENIAD student project (Mobile Development / Flutter).
