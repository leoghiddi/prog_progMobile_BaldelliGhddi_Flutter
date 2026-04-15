import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:goodgames/ui_compoents/favorite_game.dart';
import 'package:rawg_dart_wrapper/models/game.dart';

class FavoriteService {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  // Funzione statica che può essere chiamata senza istanza
  static Future<List<FavoriteGame>> getFavoriteGames() async {
    final User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return [];

    try {
      QuerySnapshot favoritesSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .collection('favorites')
          .get();

      if (favoritesSnapshot.docs.isEmpty) {
        return [];
      }

      List<FavoriteGame> games = [];
      for (var doc in favoritesSnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        
        final favoriteGame = FavoriteGame(
          id: data['id']?.toString() ?? doc.id,
          name: data['name'] ?? 'Titolo sconosciuto',
          backgroundImage: data['backgroundImage'],
          isFavorite: data['isFavorite'] ?? true,
          rating: (data['rating'] ?? 0.0).toDouble(),
          released: data['released'],
        );
        
        games.add(favoriteGame);
      }
      
      return games;
    } catch (e) {
      print('Errore nel caricamento dei preferiti: $e');
      return [];
    }
  }

  static Future<void> addFavoriteGame(Game game) async {
    final User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;
    
    try {
      final newFav = FavoriteGame.fromRawgGame(game);

      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .collection('favorites')
          .doc(newFav.id)
          .set(newFav.toJson());
    } catch (e) {
      print('Errore nell\'aggiunta ai preferiti: $e');
    }
  }

  static Future<void> removeFavoriteGame(FavoriteGame favoriteGame) async {
    final User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .collection('favorites')
          .doc(favoriteGame.id)
          .delete();
    } catch (e) {
      print('Errore nella rimozione dai preferiti: $e');
    }
  }
}