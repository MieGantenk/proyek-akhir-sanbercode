import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:projek_akhir/app/modules/register/controllers/register_controller.dart';
import 'package:projek_akhir/app/core/services/auth_service.dart';
import 'package:projek_akhir/app/modules/theme/controllers/theme_controller.dart';
import 'package:projek_akhir/app/core/theme/app_theme.dart';
import 'package:projek_akhir/app/data/local/game_cache.dart';
import 'package:projek_akhir/app/data/local/hive_game_cache.dart';
import 'package:projek_akhir/app/data/models/game.dart';
import 'package:projek_akhir/app/core/network/dio_client.dart';
import 'package:projek_akhir/app/data/remote/game_remote_data_source.dart';
import 'package:projek_akhir/app/data/repository/game_repository.dart';
import 'package:projek_akhir/app/data/repository/watchlist_repository.dart';
import 'package:projek_akhir/app/routes/app_pages.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('login and register screens navigate between each other', (
    tester,
  ) async {
    await _resetGetWithTheme();
    Get.put<AuthService>(_FakeAuthService());
    await tester.pumpWidget(
      GetMaterialApp(initialRoute: Routes.LOGIN, getPages: AppPages.routes),
    );
    Get.put<WatchlistRepository>(_FakeWatchlistRepository());

    expect(find.text('Welcome back, player'), findsOneWidget);
    await tester.tap(find.text('Create Account').last);
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);

    final signInLink = find.text('Sign In').last;
    await tester.ensureVisible(signInLink);
    await tester.tap(signInLink);
    await tester.pumpAndSettle();
    expect(find.text('Welcome back, player'), findsOneWidget);
  });

  testWidgets('registration validates required fields', (tester) async {
    await _resetGetWithTheme();
    Get.put<AuthService>(_FakeAuthService());
    await tester.pumpWidget(
      GetMaterialApp(initialRoute: Routes.REGISTER, getPages: AppPages.routes),
    );

    final createAccountButton = find.widgetWithText(
      FilledButton,
      'Create Account',
    );
    await tester.ensureVisible(createAccountButton);
    await tester.tap(createAccountButton);
    await tester.pumpAndSettle();

    expect(find.text('Masukkan email'), findsOneWidget);
    expect(find.text('Masukkan kata sandi'), findsOneWidget);
    expect(find.text('Konfirmasi kata sandi'), findsOneWidget);
  });

  testWidgets('login shows loading and a friendly invalid-credential error', (
    tester,
  ) async {
    await _resetGetWithTheme();
    final signInCompleter = Completer<void>();
    Get.put<AuthService>(
      _FakeAuthService(
        signInCompleter: signInCompleter,
        signInError: FirebaseAuthException(code: 'invalid-credential'),
      ),
    );
    await tester.pumpWidget(
      GetMaterialApp(initialRoute: Routes.LOGIN, getPages: AppPages.routes),
    );

    await _enterField(tester, 'login-email', 'player@example.com');
    await _enterField(tester, 'login-password', 'secret123');
    final signInButton = find.widgetWithText(FilledButton, 'Sign In');
    await tester.ensureVisible(signInButton);
    await tester.tap(signInButton);
    await tester.pump();

    expect(find.text('Memproses...'), findsOneWidget);
    signInCompleter.complete();
    await tester.pumpAndSettle();
    expect(find.text('Email atau kata sandi salah.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('registration explains when an email is already in use', (
    tester,
  ) async {
    await _resetGetWithTheme();
    Get.put<AuthService>(
      _FakeAuthService(
        registerError: FirebaseAuthException(code: 'email-already-in-use'),
      ),
    );
    await tester.pumpWidget(
      GetMaterialApp(initialRoute: Routes.REGISTER, getPages: AppPages.routes),
    );

    await _enterField(tester, 'register-email', 'player@example.com');
    await _enterField(tester, 'register-password', 'secret123');
    await _enterField(tester, 'register-confirm-password', 'secret123');
    final createAccountButton = find.widgetWithText(
      FilledButton,
      'Create Account',
    );
    await tester.ensureVisible(createAccountButton);
    await tester.tap(createAccountButton);
    await tester.pumpAndSettle();

    expect(find.text('Pendaftaran gagal'), findsOneWidget);
    expect(find.textContaining('Email ini sudah terdaftar'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('theme switch applies globally and restores from preferences', (
    tester,
  ) async {
    Get.reset();
    SharedPreferences.setMockInitialValues({'theme_mode': 'dark'});
    final preferences = await SharedPreferences.getInstance();
    final controller = ThemeController(preferences: preferences);
    Get.put<ThemeController>(controller, permanent: true);
    Get.put<AuthService>(_FakeAuthService());
    Get.put<GameRepository>(
      _FakeGameRepository(games: [_game(15, 'Theme Test Game')], errors: []),
    );
    Get.put<WatchlistRepository>(_FakeWatchlistRepository());

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: controller.themeMode.value,
        initialRoute: Routes.HOME,
        getPages: AppPages.routes,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor,
      AppTheme.dark.scaffoldBackgroundColor,
    );
    expect(
      Theme.of(tester.element(find.text('Theme Test Game'))).brightness,
      Brightness.dark,
    );

    await tester.tap(find.byTooltip('Ganti ke tema terang'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor,
      AppTheme.light.scaffoldBackgroundColor,
    );
    expect(
      Theme.of(tester.element(find.text('Theme Test Game'))).brightness,
      Brightness.light,
    );
    expect(find.text('Theme Test Game'), findsOneWidget);
    expect(preferences.getString(ThemeController.preferenceKey), 'light');
    expect(
      ThemeController(preferences: preferences).themeMode.value,
      ThemeMode.light,
    );
  });

  test('registration validates email, password length, and confirmation', () {
    final controller = RegisterController(authService: AuthService());
    addTearDown(controller.onClose);

    expect(controller.validateEmail('not-an-email'), isNotNull);
    expect(controller.validateEmail('player@example.com'), isNull);
    expect(controller.validatePassword('12345'), isNotNull);
    expect(controller.validatePassword('123456'), isNull);

    controller.passwordController.text = '123456';
    expect(controller.validateConfirmPassword('654321'), isNotNull);
    expect(controller.validateConfirmPassword('123456'), isNull);
  });

  test('game response maps API fields and rejects malformed records', () {
    final game = Game.fromJson({
      'id': 42,
      'title': 'Skyline Circuit',
      'thumbnail': 'https://example.com/skyline.jpg',
      'short_description': 'A fast-paced racing game.',
      'genre': 'Racing',
      'platform': 'PC (Windows)',
      'publisher': 'Studio',
      'developer': 'Studio',
      'release_date': '2024-06-01',
    });

    expect(game.id, 42);
    expect(game.releaseYear, '2024');
    expect(() => Game.fromJson({'id': '42'}), throwsA(isA<FormatException>()));
  });

  testWidgets('home retries API errors, searches results, and opens Saved', (
    tester,
  ) async {
    await _resetGetWithTheme();
    final games = [_game(1, 'Star Pilot'), _game(2, 'Forest Quest')];
    final repository = _FakeGameRepository(
      games: games,
      errors: [
        DioException(
          requestOptions: RequestOptions(path: '/games'),
          type: DioExceptionType.connectionError,
        ),
        null,
      ],
    );
    Get.put<AuthService>(_FakeAuthService());
    Get.put<GameRepository>(repository);
    final watchlist = _FakeWatchlistRepository();
    Get.put<WatchlistRepository>(watchlist);

    await tester.pumpWidget(
      GetMaterialApp(initialRoute: AppPages.INITIAL, getPages: AppPages.routes),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Tidak dapat terhubung ke katalog game. Periksa koneksi internet.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Star Pilot'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('game-search')), 'no match');
    await tester.pumpAndSettle();
    expect(find.text('No games found for "no match".'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('game-search')), '');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Lihat detail dan simpan ke akun').first);
    await tester.pumpAndSettle();
    expect(find.text('Star Pilot'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Save to Account').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('personal-radar-note')),
      'Play with friends',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save to Account').last);
    await tester.pumpAndSettle();
    expect(watchlist.games.single.personalNote, 'Play with friends');

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    Get.back();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tersimpan dan akun'));
    await tester.pumpAndSettle();
    expect(find.text('Saved Radar'), findsOneWidget);
    expect(find.text('Star Pilot'), findsOneWidget);
    expect(find.text('Play with friends'), findsOneWidget);
  });

  testWidgets('home category chips combine with the live search query', (
    tester,
  ) async {
    await _resetGetWithTheme();
    final repository = _FakeGameRepository(
      games: [
        _game(
          1,
          'Star Fighter',
          genre: 'Shooter',
          description: 'Explore space',
        ),
        _game(2, 'Tactical Ops', genre: 'Shooter', description: 'Team combat'),
        _game(3, 'Drift City', genre: 'Racing', description: 'Urban racing'),
      ],
      errors: const [],
    );
    Get.put<AuthService>(_FakeAuthService());
    Get.put<GameRepository>(repository);
    Get.put<WatchlistRepository>(_FakeWatchlistRepository());

    await tester.pumpWidget(
      GetMaterialApp(initialRoute: AppPages.INITIAL, getPages: AppPages.routes),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Shooter'));
    await tester.pumpAndSettle();
    expect(repository.requestedCategories.last, 'shooter');
    expect(find.text('2 Titles'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('game-search')), 'space');
    await tester.pumpAndSettle();
    expect(find.text('Star Fighter'), findsOneWidget);
    expect(find.text('Tactical Ops'), findsNothing);
    expect(find.text('1 Titles'), findsOneWidget);
  });

  testWidgets('saved route redirects to login and resumes after sign in', (
    tester,
  ) async {
    await _resetGetWithTheme();
    final authService = _FakeAuthService(authenticated: false);
    Get.put<AuthService>(authService);
    Get.put<GameRepository>(
      _FakeGameRepository(games: [_game(1, 'Star Pilot')], errors: const []),
    );
    Get.put<WatchlistRepository>(_FakeWatchlistRepository());

    await tester.pumpWidget(
      GetMaterialApp(initialRoute: Routes.HOME, getPages: AppPages.routes),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tersimpan dan akun'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back, player'), findsOneWidget);
    await _enterField(tester, 'login-email', 'player@example.com');
    await _enterField(tester, 'login-password', 'secret123');
    final signInButton = find.widgetWithText(FilledButton, 'Sign In');
    await tester.ensureVisible(signInButton);
    await tester.tap(signInButton);
    await tester.pumpAndSettle();

    expect(authService.isAuthenticated, isTrue);
    expect(find.text('Saved & Account'), findsOneWidget);
  });

  testWidgets('saved account streams, deletes, and logs out', (tester) async {
    await _resetGetWithTheme();
    final authService = _FakeAuthService();
    final watchlist = _FakeWatchlistRepository();
    Get.put<AuthService>(authService);
    Get.put<WatchlistRepository>(watchlist);

    await tester.pumpWidget(
      GetMaterialApp(initialRoute: Routes.SAVED, getPages: AppPages.routes),
    );
    await tester.pumpAndSettle();
    expect(find.text('player@example.com'), findsOneWidget);

    watchlist.publish([_game(8, 'Live Update Game')]);
    await tester.pumpAndSettle();
    expect(find.text('Live Update Game'), findsOneWidget);

    await tester.tap(find.byTooltip('Hapus dari tersimpan'));
    await tester.pumpAndSettle();
    expect(find.text('Live Update Game'), findsNothing);
    expect(watchlist.games, isEmpty);

    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    expect(authService.logoutCalls, 1);
    expect(authService.isAuthenticated, isFalse);
    expect(authService.currentUser, isNull);
    expect(find.text('Welcome back, player'), findsOneWidget);
  });

  testWidgets('save action redirects to login and returns to game detail', (
    tester,
  ) async {
    await _resetGetWithTheme();
    final authService = _FakeAuthService(authenticated: false);
    Get.put<AuthService>(authService);
    Get.put<GameRepository>(
      _FakeGameRepository(games: [_game(7, 'Star Pilot')], errors: const []),
    );
    Get.put<WatchlistRepository>(_FakeWatchlistRepository());

    await tester.pumpWidget(
      GetMaterialApp(initialRoute: Routes.HOME, getPages: AppPages.routes),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Lihat detail dan simpan ke akun').first);
    await tester.pumpAndSettle();
    expect(find.text('Star Pilot'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Save to Account').last);
    await tester.pumpAndSettle();
    expect(find.text('Welcome back, player'), findsOneWidget);

    await _enterField(tester, 'login-email', 'player@example.com');
    await _enterField(tester, 'login-password', 'secret123');
    final signInButton = find.widgetWithText(FilledButton, 'Sign In');
    await tester.ensureVisible(signInButton);
    await tester.tap(signInButton);
    await tester.pumpAndSettle();

    expect(authService.isAuthenticated, isTrue);
    expect(find.text('Star Pilot'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'Save to Account'),
      findsOneWidget,
    );
  });

  testWidgets('home shows a loading indicator until the API responds', (
    tester,
  ) async {
    await _resetGetWithTheme();
    final response = Completer<List<Game>>();
    Get.put<AuthService>(_FakeAuthService());
    Get.put<GameRepository>(
      _FakeGameRepository(
        games: const [],
        errors: const [],
        response: response,
      ),
    );
    Get.put<WatchlistRepository>(_FakeWatchlistRepository());

    await tester.pumpWidget(
      GetMaterialApp(initialRoute: Routes.HOME, getPages: AppPages.routes),
    );
    await tester.pump();
    expect(find.text('Loading the game catalog...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    response.complete([_game(3, 'Cloud Harbor')]);
    await tester.pumpAndSettle();
    expect(find.text('Cloud Harbor'), findsOneWidget);
  });

  testWidgets('home displays the persisted cache when the network is offline', (
    tester,
  ) async {
    await _resetGetWithTheme();
    late Directory directory;
    late Box<Game> box;
    await tester.runAsync(() async {
      directory = await Directory.systemTemp.createTemp('gameradar-hive-');
      Hive.init(directory.path);
      if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(GameAdapter());

      box = await Hive.openBox<Game>(HiveGameCache.boxName);
      await HiveGameCache(box).writeGames(GameCache.allGamesKey, [
        _game(9, 'Cached Shooter', genre: 'Shooter'),
        _game(10, 'Cached Racing', genre: 'Racing'),
      ]);
      await box.close();
      box = await Hive.openBox<Game>(HiveGameCache.boxName);
    });
    Get.put<AuthService>(_FakeAuthService());
    Get.put<GameRepository>(
      GameRepository(_OfflineGameRemoteDataSource(), cache: HiveGameCache(box)),
    );
    Get.put<WatchlistRepository>(_FakeWatchlistRepository());

    await tester.pumpWidget(
      GetMaterialApp(initialRoute: Routes.HOME, getPages: AppPages.routes),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cached Shooter'), findsOneWidget);
    expect(find.text('Cached Racing'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Shooter'));
    await tester.pumpAndSettle();
    expect(find.text('Cached Shooter'), findsOneWidget);
    expect(find.text('Cached Racing'), findsNothing);
    expect(find.text('1 Titles'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    Get.reset();
    await tester.runAsync(() async {
      await box.close();
      await directory.delete(recursive: true);
    });
  });
}

Future<void> _enterField(WidgetTester tester, String key, String value) async {
  final field = find.descendant(
    of: find.byKey(Key(key)),
    matching: find.byType(TextFormField),
  );
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
}

Future<void> _resetGetWithTheme() async {
  Get.reset();
  SharedPreferences.setMockInitialValues({});
  final preferences = await SharedPreferences.getInstance();
  Get.put<ThemeController>(
    ThemeController(preferences: preferences),
    permanent: true,
  );
}

class _FakeAuthService extends AuthService {
  _FakeAuthService({
    this.signInCompleter,
    this.signInError,
    this.registerError,
    this.authenticated = true,
  });

  final Completer<void>? signInCompleter;
  final FirebaseAuthException? signInError;
  final FirebaseAuthException? registerError;
  bool authenticated;
  int logoutCalls = 0;

  @override
  User? get currentUser => authenticated ? _FakeUser() : null;

  @override
  bool get isAuthenticated => authenticated;

  @override
  Future<void> signIn({required String email, required String password}) async {
    if (signInCompleter != null) await signInCompleter!.future;
    if (signInError != null) throw signInError!;
    authenticated = true;
  }

  @override
  Future<void> register({
    required String email,
    required String password,
    String? displayName,
  }) async {
    if (registerError != null) throw registerError!;
  }

  @override
  Future<void> signOut() async {
    logoutCalls++;
    authenticated = false;
  }
}

class _FakeUser implements User {
  @override
  String? get email => 'player@example.com';

  @override
  String? get displayName => 'Player';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeGameRepository implements GameRepository {
  _FakeGameRepository({
    required this.games,
    required this.errors,
    this.response,
  });

  final List<Game> games;
  final List<Object?> errors;
  final Completer<List<Game>>? response;
  final requestedCategories = <String?>[];

  @override
  GameCache? get cache => null;

  @override
  Future<List<Game>> getGames({String? category}) async {
    requestedCategories.add(category);
    if (response != null) return response!.future;
    if (errors.isNotEmpty) {
      final error = errors.removeAt(0);
      if (error != null) throw error;
    }
    if (category == null) return games;
    return games
        .where(
          (game) => game.genre.toLowerCase().replaceAll(' ', '-') == category,
        )
        .toList(growable: false);
  }

  @override
  Future<Game> getGameDetail(int id) async {
    return games.firstWhere((game) => game.id == id);
  }
}

class _OfflineGameRemoteDataSource extends GameRemoteDataSource {
  _OfflineGameRemoteDataSource() : super(DioClient());

  @override
  Future<List<Game>> getGames({String? category}) async {
    throw DioException(
      requestOptions: RequestOptions(path: '/games'),
      type: DioExceptionType.connectionError,
    );
  }
}

class _FakeWatchlistRepository implements WatchlistRepository {
  final games = <Game>[];
  late final StreamController<List<Game>> _updates =
      StreamController<List<Game>>.broadcast(
        sync: true,
        onListen: () => _updates.add(List.of(games)),
      );

  @override
  Stream<List<Game>> watchSavedGames() => _updates.stream;

  void publish(List<Game> updatedGames) {
    games
      ..clear()
      ..addAll(updatedGames);
    _updates.add(List.of(games));
  }

  @override
  Future<void> saveGame(Game game, String note) async {
    games.removeWhere((savedGame) => savedGame.id == game.id);
    games.insert(0, game.withPersonalNote(note));
    _updates.add(List.of(games));
  }

  @override
  Future<void> removeGame(int gameId) async {
    games.removeWhere((game) => game.id == gameId);
    _updates.add(List.of(games));
  }
}

Game _game(
  int id,
  String title, {
  String genre = 'Adventure',
  String? description,
}) => Game(
  id: id,
  title: title,
  thumbnail: 'https://example.com/$id.jpg',
  shortDescription: description ?? '$title description',
  genre: genre,
  platform: 'PC',
  publisher: 'Game Studio',
  developer: 'Game Studio',
  releaseDate: '2024-01-01',
);
