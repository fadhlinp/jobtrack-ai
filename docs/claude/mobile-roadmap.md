# Mobile Learning Roadmap (Flutter + Dart)

Goal: be able to defend every Flutter/Dart item on my CV in an interview, by building it
in this app (or in `playground/` when it doesn't belong in the app).

Workflow per step (see `CLAUDE.md`): concept + WHY (bridged from RN/TS) → task with
acceptance criteria → I write the code → review → Q&A notes in `docs/learning/`.

## CV skill → phase

| CV item | Phase |
|---|---|
| Dart | 0 |
| Isolates | 0, 7 |
| Flutter | 1 |
| Repository pattern | 1 |
| Animations (Flutter counterpart of Reanimated) | 1 |
| Riverpod | 2 |
| Clean Architecture | 2 |
| Bloc | 3 |
| REST APIs, JWT auth | 4 |
| Testing (Jest/RNTL → flutter_test, Appium → integration_test) | 5 |
| CI (GitLab CI → GitHub Actions, same concepts) | 5 |
| Native modules (Android and iOS), Swift | 6 |
| FCM | 6 |
| Maps and geolocation | 6 |
| Sentry, Firebase (analytics, crashes, performance) | 7 |

Not covered: Amplitude, MoEngage, AppsFlyer (paid/marketing SDKs; same integration
pattern as Firebase Analytics).

---

## Phase 0: Dart (`playground/dart/`)
1. Null safety: `?`, `!`, `late`, `required`, flow analysis (vs TS strictNullChecks).
2. Variables: `var`/`final`/`const`, type inference, `const` canonicalisation.
3. Functions: named + optional params, defaults, arrow functions, closures.
4. Classes: constructors (named, factory, const, initializer lists), getters/setters,
   mixins, abstract classes and interfaces (`implements` on any class).
5. Collections + generics: List/Set/Map, collection-if/for, spread, `where`/`map`/`fold`.
6. Records and pattern matching; sealed classes + exhaustive `switch` (vs TS
   discriminated unions).
7. Extension methods; enums with fields.
8. Async: `Future`, `async`/`await`, error handling, `Stream` + `async*` (vs Promise/Observable).
9. Isolates: event loop vs isolates, `Isolate.run`, `compute`, when it's worth it.

Done when: small exercises for each, with `dart test` tests.

## Phase 1: Flutter basics (`apps/mobile`)
1. `flutter create apps/mobile`; project structure, `pubspec.yaml`, hot reload vs restart.
2. Widgets: Stateless vs Stateful, `build()`, `const` widgets, widget/element/render trees.
3. Layout: constraints down, sizes up; Row/Column/Expanded/Stack (vs flexbox).
4. Applications list screen from a fake repository (data shaped like `openapi.yaml`).
5. Models with freezed + json_serializable (snake_case).
6. Theme: Material 3, `ThemeData`, light/dark.
7. Animations: implicit (`AnimatedContainer`, `Hero`), then explicit (`AnimationController`).

## Phase 2: Architecture + state
1. Feature-first Clean Architecture: `lib/features/<f>/{data,domain,presentation}`, `lib/core/`.
2. Riverpod: Provider, Notifier, AsyncNotifier, `ref.watch` vs `ref.read`, riverpod_generator.
3. go_router: typed routes, nested routes, auth redirect guard.
4. Forms + validation (create/edit application; vs React Hook Form + Zod).

## Phase 3: Bloc (`playground/flutter_bloc/`)
1. Rebuild the applications list + status change with flutter_bloc (Cubit, then Bloc with events).
2. bloc_test.
3. Write a short Riverpod vs Bloc comparison in `docs/learning/`.

Bloc stays in the playground: two state managers in one app is not idiomatic.

## Phase 4: Networking (after the Go API exists)
1. dio client, base options, logging.
2. HTTP repository implementation swapped in for the fake one (only the data layer changes).
3. Auth: login, flutter_secure_storage, interceptor (auth header, 401 → refresh → retry once).
4. RFC 9457 problem+json → sealed `Failure`; user-friendly errors.
5. Pagination, pull-to-refresh, offline/empty/error states.

## Phase 5: Testing + CI
1. Unit tests: repositories, notifiers with `ProviderContainer`, mocktail.
2. Widget tests; golden tests for a key screen.
3. `integration_test` happy path (login → list → detail).
4. GitHub Actions: `flutter analyze`, `flutter test`, build check.

## Phase 6: Native and device
1. Platform channels, then Pigeon: native code in Kotlin (Android) and Swift (iOS), e.g.
   "add interview to the device calendar".
2. Push notifications with FCM (free): interview reminders; foreground/background/terminated
   handling; deep link into the application detail.
3. Local notifications as a fallback before the backend can send pushes.
4. Maps + geolocation: flutter_map + OpenStreetMap (Google Maps needs billing, which conflicts
   with free-tier-only), geolocator, company location marker. `location` is free text today,
   so geocode it (Nominatim, free); lat/lng columns later would be an API change.
5. Permissions (permission_handler), Android back handling, iOS safe areas.

## Phase 7: Performance + monitoring
1. Flutter DevTools: rebuild tracking, frame chart, jank, memory.
2. Sentry Flutter (free tier): crashes, performance traces, TTI, slow/frozen frames.
3. Firebase Analytics + Crashlytics: events, screen tracking.
4. Isolates in the app: move heavy work (e.g. parsing a large response or CV text) off the UI isolate.
5. Release builds: flavors (dev/prod), app size, obfuscation.
