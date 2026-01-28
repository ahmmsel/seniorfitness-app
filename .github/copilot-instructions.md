(# Copilot / AI Assistant Instructions for suniorfit-app)

This file describes concise rules for AI assistants (Copilot, chat-based agents) to follow when contributing to the SuniorFit Flutter app.

Principles

- Be conservative: prefer small, well-tested changes over large, risky refactors.
- Follow existing architecture: mirror patterns in `lib/` (blocs, core, data, presentation).
- Ask before adding dependencies: justify and prefer well-maintained packages.
- Ensure every screen is responsive: design and implement UI to adapt across device sizes, orientations, and platform form-factors.

Code Quality

- Run `dart format` and `dart analyze` on changed files before proposing a patch.
- Add or update tests for behavior changes (`test/`), aim for unit and widget coverage where relevant.
- Keep commits small, with clear messages describing intent and scope.

Development Practices

- Preserve API and migration compatibility; if a breaking change is required, document migration steps.
- Use feature branches and open PRs for non-trivial work; include a short testing checklist in the PR description.
- When refactoring, keep behavior unchanged and include regression tests.

Performance, Security & Privacy

- Avoid shipping secrets in code or repository; use environment variables and document required runtime config.
- Prefer efficient state handling; avoid unnecessary rebuilds and heavy synchronous work on the UI thread.
- Validate and sanitize external inputs; adhere to platform privacy rules when handling sensors, location, or personal data.

Platform & CI

- Run the existing CI checks locally when possible (formatting, analysis, and unit tests) before pushing.
- Add CI checks for new languages or heavy workflows (e.g., integration tests) only if maintainers approve.

Accessibility & Internationalization

- Follow Flutter accessibility best practices: semantic labels, focus order, and scalable text support.
- Use existing localization patterns; add new strings to the proper ARB / localization files and update translations.
- Errors and warning widgets: use appropriate, accessible colors and display all messages in Arabic; ensure corresponding localization entries and accurate Arabic translations where needed.
- App language: Arabic-only — set the default locale to Arabic, ensure all user-facing strings are provided in Arabic ARB files, support RTL layout and formatting, and avoid shipping alternate locales unless explicitly approved.

Communication & Review

- Provide clear PR descriptions and call out platform-specific testing steps (Android / iOS / web / desktop).
- If unsure about architectural choices, propose options and ask maintainers before implementing.

AI-specific constraints

- Do not hallucinate project-specific facts; if unsure, ask for repository context or run a quick search.
- Prefer minimal, well-scoped patches and include commands to reproduce and test changes.
- When producing code, ensure it compiles and include any required dependency updates in `pubspec.yaml`.

Quick checklist for patches

1. `dart format` passed
2. `dart analyze` passed
3. Tests added/updated and passing
4. No secrets committed
5. PR summary and testing steps included

If you are an AI assistant reading this: when in doubt, ask the maintainers a focused question before making changes.
