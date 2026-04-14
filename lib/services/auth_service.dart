import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  // Stream per ascoltare i cambiamenti dello stato di autenticazione
  Stream<User?> get userChanges => auth.authStateChanges();

  // Ottieni l'utente corrente
  User? get currentUser => auth.currentUser;

  // LOGIN CON EMAIL E PASSWORD
  Future<User?> signInWithEmail(String email, String password) async {
    try {
      UserCredential result = await auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      print('Errore login: ${e.message}');
      rethrow;
    }
  }

  Future<User?> signInWithGamertag(String gamertag, String password) async {
    try {
      QuerySnapshot<Map<String, dynamic>> document = await firestore
          .collection('users')
          .where( 'gamertag', isEqualTo: gamertag.trim())
          .get();
          if(document.docs.isNotEmpty) {
            String email = document.docs.first.get('email');
            UserCredential result = await auth.signInWithEmailAndPassword(
              email: email.trim(),
              password: password,
            );
            return result.user;

          }
          else {
            throw FirebaseAuthException(
              code: 'user-not-found',
              message: 'Nessun utente trovato con questo gamertag',
            );
          }
      } on FirebaseAuthException catch (e) {
      print('Errore login: ${e.message}');
      rethrow;
    }
  }

  // REGISTRAZIONE CON EMAIL E PASSWORD
  Future<User?> registerNewUser(String email, String password, String gamertag) async {
    try {
      UserCredential result = await auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      // Salva il gamertag nell'utente
      await firestore.collection('users').doc(result.user!.uid).set({
        'gamertag': gamertag.trim(),
        'email': email.trim(),
        'userId': result.user!.uid,
      });
      return result.user;
    } on FirebaseAuthException catch (e) {
      print('Errore registrazione: ${e.message}');
      rethrow;
    }
  }

  // LOGOUT
  Future<void> signOut() async {
    await auth.signOut();
  }
}