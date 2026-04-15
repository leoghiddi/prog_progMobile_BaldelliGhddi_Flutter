import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:goodgames/ui_compoents/favorite_game.dart';
import 'package:goodgames/screens/search_screen.dart';
import 'package:goodgames/services/auth_service.dart';
import 'package:goodgames/services/favorite_services.dart';
import 'package:goodgames/ui_compoents/game_card.dart';



class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}
class HomeScreenState extends State<HomeScreen> {
    final AuthService auth = AuthService();
    final FirebaseFirestore firestore = FirebaseFirestore.instance;

    String gamertag = 'Utente';
    String email = 'Non disponibile';
    bool hasFavoriteGames = false;
    List<String> gameNames = [];
    List<FavoriteGame> favoriteGames = []; 

  @override
    void initState() {
    super.initState();
    getUserData();
    loadFavoriteGames();
   }

  
  Future<void> getUserData() async {
    final User? currentUser = auth.currentUser;
    
    if (currentUser == null) {
      setState(() {
        gamertag = 'Non autenticato';
        email = '';
      });
      return;
    }
    setState(() {
      email = currentUser.email ?? 'Email non disponibile';
    });

    try {
      // Recupera il documento dell'utente (come nel tuo codice Kotlin)
      DocumentSnapshot document = await firestore
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (mounted) {
        setState(() {
          if (document.exists) {
            // Prende il campo "gamertag" dal documento
            gamertag = document.get('gamertag') ?? 
                  currentUser.displayName ?? 
                  currentUser.email?.split('@').first ?? 
                  'Giocatore';
          }
        });
      }
    } catch (e) {
      print('Errore nel recupero dati: $e');
      if (mounted) {
        setState(() {
          gamertag = 'Errore caricamento';
        });
      }
    }
  }

  Future<void> loadFavoriteGames() async {

    final games = await FavoriteService.getFavoriteGames();
    setState(() {
      favoriteGames = games;
      hasFavoriteGames = games.isNotEmpty;
    });
  }
  


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Column(
            children: [
              const SizedBox(height: 25),

              // Card rossa
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                width: 329,
                height: 110,
                
                decoration: BoxDecoration(
                  color: const Color(0xFFBD1212),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      blurRadius: 4,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.only(left: 4, top: 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Benvenuto!',
                        style: TextStyle(
                          color: Color(0xFFFFFAF0),
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.start,
                      ),
                      const SizedBox(height: 1),
                      Text(
                        gamertag,
                        style: const TextStyle(
                          color: Color(0xFFFFFAF0),
                          fontSize: 27,
                        ),
                        textAlign: TextAlign.start,
                      ),
                      const SizedBox(height: 6),
                    ],
                  ),
                ),
              ),             
              
              const SizedBox(height: 20),

              buildConditionalContent(),
            ],
          ),
        ),
      )
    );
  }

  
  Widget buildConditionalContent() {

    // Condizione: se ci sono giochi preferiti
    if (favoriteGames.isNotEmpty) {
      return buildFavoritesLayout();
    } 
    // Condizione: se NON ci sono giochi preferiti
    else {
      return buildEmptyFavoritesLayout();
    }
  }

  // Layout quando CI SONO giochi preferiti
  Widget buildFavoritesLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Titolo
        const Padding(
          padding: EdgeInsets.only(left: 16, top: 10, bottom: 16),
          child: Text(
            'I tuoi giochi preferiti:',
            style: TextStyle(
              color: Color(0xFF650B0101),
              fontSize: 15,
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
        
        // Lista dei giochi preferiti
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: favoriteGames.length,
          itemBuilder: (context, index) {
            final game = favoriteGames[index];
            return GameCard(// Dovrai adattare GameCard per accettare FavoriteGame
              favoriteGame: game,
            );
          },
        ),
      ],
    );
  }

  // Layout quando NON CI SONO giochi preferiti (layout benvenuto)
  Widget buildEmptyFavoritesLayout() {
    return Container(
      margin: const EdgeInsets.only(top: 100),
      child: Column(
        children: [
          const SizedBox(
            width: 239,
            height: 75,
            child: Center(
              child: Text(
                'Per incominciare scegli i tuoi giochi preferiti!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22),
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) {
                  return const SearchScreen();
                }),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFBD1212),
              minimumSize: const Size(182, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              '+ Aggiungi giochi',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}