# Architecture

Dozunda uses a small layered architecture designed for a portfolio-sized Flutter project.

## Layers

### Presentation

Screens and widgets render controller state. The layout switches between a bottom navigation bar and a navigation rail according to available width.

### Logic

`MedicationController` owns loading, scheduling, adherence calculations, mutation state, and user-facing operation messages. It depends on abstractions rather than platform plugins directly.

### Data

`MedicationRepository` maps domain objects to SQL rows and performs transactional updates. `AppDatabase` owns SQLCipher initialization, schema migration, integrity checks, and database configuration.

### Services

- `NotificationService`: permission handling and reminder scheduling
- `AuthService`: biometric/device authentication
- `SecurityService`: encrypted database key storage
- `PredictionService`: schedule suggestions based on recorded behavior

## Design choices

- Offline-first: no external account or backend is required.
- Fail-closed authentication: authentication failures do not unlock the app.
- Versioned schedules: editing a plan does not rewrite historical adherence.
- Soft deletion: user-facing deletion archives medication records.
- Explicit permanent deletion: all health records require typed confirmation.
