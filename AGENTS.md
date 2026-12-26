<!-- flutter_code_agent:rules -->
Before changing code, read the rules in `docs/rules/` that apply to the task. They are this project's conventions:

- `docs/rules/analytics.md` — Analytics: the packages/analytics workspace package, one class per event with typed parameters, IAnalyticsReporter behind Firebase Analytics or the log, the 'Analytics' startup step, where events are sent from, Firebase limits, consent, several services, and testing with a recording fake.
- `docs/rules/architecture.md` — Project layout and layers, and the shape of list, creation, deletion and by-id features, with example files.
- `docs/rules/bloc.md` — Blocs with package:bloc: one file per bloc, one sealed event and one on<> with a switch, the global sequential queue, the four states that all carry data, errors through addError and BlocObserver, config widgets, coordination in widgets, and testing states.
- `docs/rules/configuration.md` — Build-time configuration with --dart-define, no .env assets, what assets and fonts ship, generated icon fonts and asset paths, and the app icon.
- `docs/rules/dart.md` — Dart language: errors and exceptions, waiting for several futures, class modifiers, patterns for switch, if-case, destructuring and JSON, records, collections, text length; cached futures, debug-only code and sorting.
- `docs/rules/dependencies.md` — Pure DI: the graph is built by hand at startup, dependencies come through constructors and context; no service locator.
- `docs/rules/documentation.md` — What goes into docs/*.md and READMEs, docs updated with the code, agent instructions with a table of docs, checkable acceptance criteria, and plans in self-contained steps.
- `docs/rules/generated-files.md` — Never edit generated files; run build_runner after touching annotations; build.yaml decides where each generator runs.
- `docs/rules/isolates.md` — Isolates: Isolate.run for one CPU-heavy job or native call, a stream of results from one job, splitting work by a time budget where no isolate is available, a typed worker for a long-lived one, what can be sent (errors included), stopping an isolate, plugins in an isolate, and Android background work and foreground services.
- `docs/rules/localization.md` — All visible text is localized; add every key to every .arb file; one function turns any error into a localized message; styled parts of a sentence are tags in one message.
- `docs/rules/navigation.md` — Declarative navigation in one widget: the screen stack is a list of typed pages, changed by push, pop and guards; no routing package.
- `docs/rules/package-freshness.md` — Check a package's latest version and status on pub.dev before adding or upgrading it.
- `docs/rules/repositories.md` — Stateless repositories: interface plus Impl, no StreamController fields, Stream-returning methods that always close, decoding response bodies as UTF-8, and safe Drift schema changes.
- `docs/rules/security.md` — Client-side security: nothing in the app stays secret, obfuscation, token storage, refresh and sign-out, JWT and what the server checks, OAuth sign-in with PKCE, biometrics, logs, and the supply chain (pubspec.lock).
- `docs/rules/testing.md` — Tests: mocks of interfaces with mocktail, fakes, data providers (HTTP client, drift, shared_preferences), widget tests, sharding, and time-dependent code with fakeAsync.
- `docs/rules/tooling.md` — Dart scripts in tool/ (arguments, subcommands, processes, exit codes), shipping a CLI, pub workspaces and Melos, and CI: caching, format, analyze, sharded tests, a coverage floor, the build.
- `docs/rules/web.md` — Flutter web: canvas renderers, the semantics tree, search engines and what belongs in plain HTML, and driving the app from Playwright or Puppeteer.
- `docs/rules/widgets.md` — Widget conventions: ListenableBuilder, super.key, what goes in a screen's file, UI state in data controllers.
<!-- /flutter_code_agent:rules -->

How the app itself works. Read the one that fits before changing that part, and change it with the code:

| Topic | File |
|---|---|
| Reading aloud: narrator, audio output, player page, sleep timer, download of the voices | `docs/listening.md` |
| Book files: what each format gives, limits, what the listener sees when a file cannot be read | `docs/book-reading.md` |
| Speed of the voices, traps of the engine and the audio player, all measured | `docs/voice-test.md` |
| What the first version should do, and why | `docs/superpowers/specs/2026-12-24-audiobook-v1-design.md` |
| How the project is run: the Notion boards, sprints and their meetings, the roles, the path of a task, releases (in Russian). Change it when the setup in Notion changes | `docs/project-process.md` |

The Scrum team is in `.claude/agents/`: `product-owner`, `designer`, `developer`, `code-reviewer`, `tester`.
Avaz is the Scrum Master and leads the meetings; the main session prepares them, passes the subagents what they
need from Notion, and writes the results down. Mockups of screens are in `docs/design/`.
