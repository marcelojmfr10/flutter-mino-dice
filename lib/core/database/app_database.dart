import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

@DataClassName('GameRow')
class Games extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime().nullable()();
  IntColumn get totalRounds => integer()();
  IntColumn get currentRound => integer().withDefault(const Constant(1))();
  // 0 = inProgress, 1 = finished
  IntColumn get status => integer().withDefault(const Constant(0))();
}

@DataClassName('PlayerRow')
class PlayersTable extends Table {
  @override
  String get tableName => 'players';
  IntColumn get id => integer().autoIncrement()();
  IntColumn get gameId =>
      integer().references(Games, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  IntColumn get seat => integer()();
}

@DataClassName('RoundEntryRow')
class RoundEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get gameId =>
      integer().references(Games, #id, onDelete: KeyAction.cascade)();
  IntColumn get playerId =>
      integer().references(PlayersTable, #id, onDelete: KeyAction.cascade)();
  IntColumn get round => integer()();
  IntColumn get bet => integer()();
  IntColumn get result => integer().nullable()();
  IntColumn get score => integer().nullable()();
  // Puntos extra por combinación de dados (ya sumados en [score]).
  IntColumn get bonus => integer().withDefault(const Constant(0))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {gameId, playerId, round},
  ];
}

@DriftDatabase(tables: [Games, PlayersTable, RoundEntries])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'mino_dice'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.addColumn(roundEntries, roundEntries.bonus);
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Borra todo el historial y compacta el archivo.
  Future<void> clearAll() async {
    await transaction(() async {
      await delete(roundEntries).go();
      await delete(playersTable).go();
      await delete(games).go();
    });
    await customStatement('VACUUM');
  }
}
