# flutter_mino_dice

El objetivo es crear una app de flutter que sirva para llevar el control de las partidas del juego de bazas **mino dice**

## reglas del juego

1. Un máximo de 6 y mínimo de 3 jugadores con 8 rondas máximo
   - 3-4 jugadores se juegan 8 rondas
   - 5 jugadores se juegan 7 rondas
   - 6 jugadores se juegan 6 rondas

2. Apuestas
   - El número de ronda define la cantidad de apuestas que cada jugador puede hacer, y la apuesta puede ser de 0 al número de ronda
     - Ejemplo (ronda 4): puede apostar 0, 1, 2, 3 o 4

3. Puntuación
   - si la apuesta fue 0 y cumplió el punteo será 10 puntos por la ronda actual
     - Ejemplo (ronda 5): apuesta 0 y al finalizar el turno fue 0, puntaje: 10x5 = 50 puntos
   - si la apuesta fue 0 y no cumplió el punteo será -10 puntos por la ronda actual
     - Ejemplo (ronda 4): apuesta 0 y al finalzar el turno fue 2, puntaje -10x4 = -40 puntos
   - si la apuesta fue mayor o igual a 1 y si cumplió serán 20 por cada acertada
     - Ejemplo (ronda 2): apuesta 2 y al finalizar el turno fue 2, 20x2 = 40 puntos
   - si la apuesta fue mayor o igual a 1 y no cumplió serán -10 por la diferencia tanto positiva como negativa
     - Ejemplo (ronda 8): apuesta 4 y al finalizar el turno fue 5, -10x(diferencia absoluta en mi apuesta y lo que hice)1 = -10 puntos

4. Bonus por combinación de dados
   - al ingresar los resultados de la ronda se puede sumar un bonus extra por una combinación de dados
   - solo aplica si el jugador apostó más de 0 y cumplió su apuesta
   - la cantidad del bonus es libre y se suma al puntaje de la ronda
     - Ejemplo (ronda 3): apuesta 2, hizo 2 y bonus de 35, puntaje: 40 + 35 = 75 puntos
     - Ejemplo (ronda 3): apuesta 0 y hizo 0, no recibe bonus
     - Ejemplo (ronda 3): apuesta 3 y hizo 2, no recibe bonus

## funcionamiento app

La aplicación que necesito que construyas tendra las siguientes funcionalidades

1. no es necesario un login
2. necesito una pantalla donde se creen las partidas
3. por cada partida se colocará el nombre de los jugadores
4. dependiendo de la cantidad de jugadores el juego determina las rondas y por cada ronda solicita la apuesta de cada jugador
5. luego se solicitará por cada jugador el resultado de su apuesta
6. la app almacenará los punteos y se mostrará el acumulado por ronda y al finalizar el juego
7. necesito una pantalla donde se muestre el historial de partidas y punteos de cada jugador

## stack tech

El proyecto cuenta con una app de flutter vacía, necesito que sigas los siguientes lineamientos

1. a nivel de directorios crea una estructura de feature modules
2. usa la base de datos local drift
3. agrega un botón para limpiar todo el historial de juegos y así evitar que la app consuma mucho almacenamiento
4. implementa datasources y repositorios
5. una interfaz agradable y sencilla
6. utiliza stateless widgets con riverpod

<!-- docs:arquitectura -->

---

# Arquitectura del proyecto

## Stack

- Flutter
- Dart SDK ^3.13.5
- Riverpod 3.5.0
- go_router 18.1.4
- Drift 2.35.4

## Arquitectura

- Feature-first con capas limpias: `lib/features/<feature>/{data,domain,presentation}`.
- Estado/DI con Riverpod 3 y codegen; pantallas sin estado (`ConsumerWidget`).
- Lógica de puntuación y rondas en `features/game/domain/rules/game_rules.dart`.
- Reglas del juego descritas en el README.

### Estructura

| Ruta | Contenido |
|---|---|
| `lib/app/` | App, router (go_router), tema |
| `lib/core/database/` | Base Drift (SQLite) y provider |
| `lib/features/game/` | data / domain / presentation de la partida |
| `lib/features/history/` | Home e historial |
| `test/` | Reglas y repositorio |

## Puesta en marcha

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

## Scripts

| Comando | Uso |
|---|---|
| `flutter pub get` | Instalar dependencias |
| `flutter run` | Ejecutar |
| `flutter analyze` | Lint |
| `dart format .` | Formato |
| `flutter test` | Tests |
| `dart run build_runner build --delete-conflicting-outputs` | Generar código |
| `flutter build apk` | Build Android |

## Notas

- Cambio de esquema Drift: subir `schemaVersion` + migración en `core/database/app_database.dart`.
