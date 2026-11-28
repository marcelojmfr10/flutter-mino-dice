# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Flutter app: score tracker for the game "mino dice". Game rules live only in `README.md` (Spanish).

## Commands

- Codegen (required after editing a drift table or a `@riverpod` provider): `dart run build_runner build --delete-conflicting-outputs`
- Lint: `flutter analyze`
- Test: `flutter test`

## Architecture

- Feature-first, clean layers: `lib/features/<feature>/{data,domain,presentation}`. Shared infra in `lib/core`, app shell in `lib/app`.
- State/DI: Riverpod 3 with codegen (`@riverpod`), providers wired in `presentation/providers/`. Screens are stateless (`ConsumerWidget`).
- Persistence: drift (SQLite). Schema change => bump schema version + migration in `core/database/app_database.dart`.
- Scoring/round logic: `features/game/domain/rules/game_rules.dart`.
- Routing: go_router in `lib/app/router.dart`.

## Conventions

- Generated `*.g.dart` files are committed; regenerate, never hand-edit.
- Relative imports (`../../`), not `package:` imports.
- Dart 3.7+ syntax (wildcard `_` params, tall-style formatting with trailing commas): `dart format .`
- Code/identifiers/commits in English; UI strings in Spanish.
- Conventional commits (`feat:`, `fix:`, ...). Work on feature branches, merge via PR.
