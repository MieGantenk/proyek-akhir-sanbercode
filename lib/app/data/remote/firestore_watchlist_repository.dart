import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/services/auth_service.dart';
import '../models/game.dart';
import '../repository/watchlist_repository.dart';

class FirestoreWatchlistRepository implements WatchlistRepository {
  FirestoreWatchlistRepository({
    required AuthService authService,
    FirebaseFirestore? firestore,
  }) : _authService = authService,
       _firestore = firestore ?? FirebaseFirestore.instance;

  final AuthService _authService;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection {
    final userId = _authService.currentUser?.uid;
    if (userId == null) {
      throw StateError('A signed-in user is required for the watchlist.');
    }
    return _firestore.collection('users').doc(userId).collection('watchlist');
  }

  @override
  Stream<List<Game>> watchSavedGames() => _collection.snapshots().map(
    (snapshot) => snapshot.docs
        .map(
          (document) =>
              Game.fromJson({...document.data(), 'id': int.parse(document.id)}),
        )
        .toList(growable: false),
  );

  @override
  Future<void> saveGame(Game game, String note) {
    return _collection.doc(game.id.toString()).set({
      'id': game.id,
      'title': game.title,
      'thumbnail': game.thumbnail,
      'short_description': game.shortDescription,
      'genre': game.genre,
      'platform': game.platform,
      'publisher': game.publisher,
      'developer': game.developer,
      'release_date': game.releaseDate,
      'personalNote': note.trim(),
      'savedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> removeGame(int gameId) {
    return _collection.doc(gameId.toString()).delete();
  }
}
