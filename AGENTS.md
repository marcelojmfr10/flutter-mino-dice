# AGENTS.md — flutter_mino_dice

Contador de puntuaciones para el juego de bazas "mino dice".

## Stack

- Flutter
- Dart SDK ^3.13.5
- Riverpod 3.5.0
- go_router 18.1.4
- Drift 2.35.4

## Comandos

| Comando | Uso |
|---|---|
| `flutter pub get` | Instalar dependencias |
| `flutter run` | Ejecutar |
| `flutter analyze` | Lint |
| `dart format .` | Formato |
| `flutter test` | Tests |
| `dart run build_runner build --delete-conflicting-outputs` | Generar código |
| `flutter build apk` | Build Android |

## Estructura

| Ruta | Contenido |
|---|---|
| `lib/app/` | App, router (go_router), tema |
| `lib/core/database/` | Base Drift (SQLite) y provider |
| `lib/features/game/` | data / domain / presentation de la partida |
| `lib/features/history/` | Home e historial |
| `test/` | Reglas y repositorio |

## Arquitectura

- Feature-first con capas limpias: `lib/features/<feature>/{data,domain,presentation}`.
- Estado/DI con Riverpod 3 y codegen; pantallas sin estado (`ConsumerWidget`).
- Lógica de puntuación y rondas en `features/game/domain/rules/game_rules.dart`.
- Reglas del juego descritas en el README.

## Convenciones

- Archivos `*.g.dart` se versionan: regenerar, nunca editar a mano.
- Imports relativos (`../../`), no `package:`.
- Sintaxis Dart 3.7+ (wildcard `_`, formato tall con comas finales): `dart format .`.
- Código, identificadores y commits en inglés; textos de UI en español.
- Conventional commits (`feat:`, `fix:`); ramas por feature y merge vía PR.

## Precauciones

- Cambio de esquema Drift: subir `schemaVersion` + migración en `core/database/app_database.dart`.

Más detalle en [README.md](./README.md).
