// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(gameRepository)
final gameRepositoryProvider = GameRepositoryProvider._();

final class GameRepositoryProvider
    extends $FunctionalProvider<GameRepository, GameRepository, GameRepository>
    with $Provider<GameRepository> {
  GameRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gameRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gameRepositoryHash();

  @$internal
  @override
  $ProviderElement<GameRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GameRepository create(Ref ref) {
    return gameRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GameRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GameRepository>(value),
    );
  }
}

String _$gameRepositoryHash() => r'ee56e6c3700c7e3639627184eac22c4292bdd88d';

@ProviderFor(game)
final gameProvider = GameFamily._();

final class GameProvider
    extends $FunctionalProvider<AsyncValue<Game?>, Game?, Stream<Game?>>
    with $FutureModifier<Game?>, $StreamProvider<Game?> {
  GameProvider._({required GameFamily super.from, required int super.argument})
    : super(
        retry: null,
        name: r'gameProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gameHash();

  @override
  String toString() {
    return r'gameProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Game?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Game?> create(Ref ref) {
    final argument = this.argument as int;
    return game(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GameProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$gameHash() => r'a1036dfded9c7623656429febe01320310403745';

final class GameFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Game?>, int> {
  GameFamily._()
    : super(
        retry: null,
        name: r'gameProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GameProvider call(int id) => GameProvider._(argument: id, from: this);

  @override
  String toString() => r'gameProvider';
}

@ProviderFor(games)
final gamesProvider = GamesProvider._();

final class GamesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Game>>,
          List<Game>,
          Stream<List<Game>>
        >
    with $FutureModifier<List<Game>>, $StreamProvider<List<Game>> {
  GamesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gamesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gamesHash();

  @$internal
  @override
  $StreamProviderElement<List<Game>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Game>> create(Ref ref) {
    return games(ref);
  }
}

String _$gamesHash() => r'277ec4823c9d223eeb697135ba5e300597e81abb';

/// Nombres de jugadores del formulario "nueva partida".

@ProviderFor(NewGameForm)
final newGameFormProvider = NewGameFormProvider._();

/// Nombres de jugadores del formulario "nueva partida".
final class NewGameFormProvider
    extends $NotifierProvider<NewGameForm, List<String>> {
  /// Nombres de jugadores del formulario "nueva partida".
  NewGameFormProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'newGameFormProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$newGameFormHash();

  @$internal
  @override
  NewGameForm create() => NewGameForm();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<String>>(value),
    );
  }
}

String _$newGameFormHash() => r'9f7c694bb5e6e5ab4a3ddf7fd6a077635a5816aa';

/// Nombres de jugadores del formulario "nueva partida".

abstract class _$NewGameForm extends $Notifier<List<String>> {
  List<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<String>, List<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<String>, List<String>>,
              List<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Borrador de apuestas/resultados de la ronda actual (playerId → valor).

@ProviderFor(RoundDraft)
final roundDraftProvider = RoundDraftFamily._();

/// Borrador de apuestas/resultados de la ronda actual (playerId → valor).
final class RoundDraftProvider
    extends $NotifierProvider<RoundDraft, Map<int, int>> {
  /// Borrador de apuestas/resultados de la ronda actual (playerId → valor).
  RoundDraftProvider._({
    required RoundDraftFamily super.from,
    required (int, int, bool) super.argument,
  }) : super(
         retry: null,
         name: r'roundDraftProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$roundDraftHash();

  @override
  String toString() {
    return r'roundDraftProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  RoundDraft create() => RoundDraft();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<int, int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<int, int>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RoundDraftProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$roundDraftHash() => r'06854f16d5955532920bf46c2e4093a5aff351f6';

/// Borrador de apuestas/resultados de la ronda actual (playerId → valor).

final class RoundDraftFamily extends $Family
    with
        $ClassFamilyOverride<
          RoundDraft,
          Map<int, int>,
          Map<int, int>,
          Map<int, int>,
          (int, int, bool)
        > {
  RoundDraftFamily._()
    : super(
        retry: null,
        name: r'roundDraftProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Borrador de apuestas/resultados de la ronda actual (playerId → valor).

  RoundDraftProvider call(int gameId, int round, bool results) =>
      RoundDraftProvider._(argument: (gameId, round, results), from: this);

  @override
  String toString() => r'roundDraftProvider';
}

/// Borrador de apuestas/resultados de la ronda actual (playerId → valor).

abstract class _$RoundDraft extends $Notifier<Map<int, int>> {
  late final _$args = ref.$arg as (int, int, bool);
  int get gameId => _$args.$1;
  int get round => _$args.$2;
  bool get results => _$args.$3;

  Map<int, int> build(int gameId, int round, bool results);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Map<int, int>, Map<int, int>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Map<int, int>, Map<int, int>>,
              Map<int, int>,
              Object?,
              Object?
            >;
    return element.handleCreate(
      ref,
      () => build(_$args.$1, _$args.$2, _$args.$3),
    );
  }
}

/// Borrador de bonus por combinación de dados de la ronda (playerId → puntos).

@ProviderFor(RoundBonus)
final roundBonusProvider = RoundBonusFamily._();

/// Borrador de bonus por combinación de dados de la ronda (playerId → puntos).
final class RoundBonusProvider
    extends $NotifierProvider<RoundBonus, Map<int, int>> {
  /// Borrador de bonus por combinación de dados de la ronda (playerId → puntos).
  RoundBonusProvider._({
    required RoundBonusFamily super.from,
    required (int, int) super.argument,
  }) : super(
         retry: null,
         name: r'roundBonusProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$roundBonusHash();

  @override
  String toString() {
    return r'roundBonusProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  RoundBonus create() => RoundBonus();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<int, int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<int, int>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RoundBonusProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$roundBonusHash() => r'd97ddcac45b734078fcb66bfc42465e588961c51';

/// Borrador de bonus por combinación de dados de la ronda (playerId → puntos).

final class RoundBonusFamily extends $Family
    with
        $ClassFamilyOverride<
          RoundBonus,
          Map<int, int>,
          Map<int, int>,
          Map<int, int>,
          (int, int)
        > {
  RoundBonusFamily._()
    : super(
        retry: null,
        name: r'roundBonusProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Borrador de bonus por combinación de dados de la ronda (playerId → puntos).

  RoundBonusProvider call(int gameId, int round) =>
      RoundBonusProvider._(argument: (gameId, round), from: this);

  @override
  String toString() => r'roundBonusProvider';
}

/// Borrador de bonus por combinación de dados de la ronda (playerId → puntos).

abstract class _$RoundBonus extends $Notifier<Map<int, int>> {
  late final _$args = ref.$arg as (int, int);
  int get gameId => _$args.$1;
  int get round => _$args.$2;

  Map<int, int> build(int gameId, int round);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Map<int, int>, Map<int, int>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Map<int, int>, Map<int, int>>,
              Map<int, int>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
