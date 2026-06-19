import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:goodgames/models/review.dart';


class ReviewsService {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  // Funzione statica che può essere chiamata senza istanza
  static Future<List<Review>> getReviews(int gameId) async {
    final User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return [];

    try {
      QuerySnapshot reviewsSnapshot = await FirebaseFirestore.instance
          .collection('reviews')
          .where('gameId', isEqualTo: gameId)
          .get();

      if (reviewsSnapshot.docs.isEmpty) {
        return [];
      }

      List<Review> reviews = [];
      for (var doc in reviewsSnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        
        final review = Review(
          userGmt: data['userGmt'] ?? 'Utente sconosciuto',
          rating: data['rating'] ?? 0.0,
          date: data['date'] ?? 'Data sconosciuta',
          text: data['text'] ?? 'Recensione sconosciuta',
          gameId: data['gameId'] ?? 0,
          userId: data['userId'] ?? '',
        );
        
        reviews.add(review);
      }
      
      return reviews;
    } catch (e) {
      print('Errore nel caricamento delle recensioni: $e');
      return [];
    }
  }


  static Future<void> addReview(Review review) async {
    final User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;
    
    try {
      final newReview = Review(
        userGmt: review.userGmt,
        rating: review.rating,
        date: review.date,
        text: review.text,
        gameId: review.gameId,
        userId: currentUser.uid,
      );

      await FirebaseFirestore.instance
          .collection('reviews')
          .add(newReview.toJson());
    } catch (e) {
      print('Errore nell\'aggiunta della recensione: $e');
    }
  }

  /*static Future<void> removeFavoriteGame(FavoriteGame favoriteGame) async {
    final User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;
          .doc(newFav.id)
          .set(newFav.toJson());
    } catch (e) {
      print('Errore nell\'aggiunta ai preferiti: $e');
    }
  }*/

  /*static Future<void> removeFavoriteGame(FavoriteGame favoriteGame) async {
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
  }*/
}