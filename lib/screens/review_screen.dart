import 'package:flutter/material.dart';
import 'package:goodgames/ui_compoents/review_card.dart';
import 'package:goodgames/models/review.dart';
import 'package:goodgames/services/reviews_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ReviewsScreen extends StatefulWidget {
  final int gameId;
  final String gameName;

  const ReviewsScreen({
    super.key,
    required this.gameId,
    required this.gameName,
  });

  @override
  State<ReviewsScreen> createState() => ReviewsScreenState();
}

class ReviewsScreenState extends State<ReviewsScreen> {
  List<Review> localReviews = [];
  List<Review> firebaseReviews = [];
  late List<Review> allReviews = [];
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;
  String gamertag = 'Utente';


  final TextEditingController voteController = TextEditingController();
  final TextEditingController reviewTextController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadReviews();
    getUserData();
  }

  Future<void> loadReviews() async {
    localReviews = createSampleReviews();
    firebaseReviews = await ReviewsService.getReviews(widget.gameId);
    setState(() {
      if (firebaseReviews.isEmpty) {
        allReviews = localReviews;
      } else {
        allReviews = [...localReviews, ...firebaseReviews];
      }
    });
  }

  void refreshReviews() {
    loadReviews();
  }

  List<Review> createSampleReviews() {
    return [
      Review(
        userGmt: "Marco Rossi",
        rating: 4,
        date: "15/03/2023",
        text: "Gioco fantastico! Grafica incredibile.",
        gameId: 0,
        userId: "0",
      ),
      Review(
        userGmt: "Laura Bianchi",
        rating: 5,
        date: "10/02/2023",
        text: "Capolavoro assoluto! Consigliato.",
        gameId: 0,
        userId: "0",
      ),
      Review(
        userGmt: "Alessandro Verdi",
        rating: 2,
        date: "28/01/2023",
        text: "Gioco deludente con molti bug.",
        gameId: 0,
        userId: "0",
      ),
    ];
  }
  String formatDateString(String dateStr) {
  try {
    DateTime dateTime = DateTime.parse(dateStr);
    return DateFormat('dd/MM/yyyy').format(dateTime);
  } catch (e) {

    return dateStr; 
  }
}

  Future<void> getUserData() async {
    final User? currentUser = auth.currentUser;
    
    if (currentUser == null) {
      setState(() {
        gamertag = 'Non autenticato';
      });
      return;
    }

    try {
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


  void showAddReviewDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          contentPadding: const EdgeInsets.all(20),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Titolo "Nuova recensione" in rosso
              Text(
                'Nuova recensione',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFBD1212),
                ),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  // Campo per il voto
                  SizedBox(
                    width: 127,
                    height: 48,
                    child: TextField(
                      controller: voteController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: 'Voto',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 1),
                  const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Text(
                      '/5',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Campo per il testo della recensione
              TextField(
                controller: reviewTextController,
                maxLines: null,
                minLines: 1,
                decoration: const InputDecoration(
                  hintText: 'Scrivi quello che pensi di questo gioco!',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),

              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop(); 
                    },
                    child: const Text(
                      'Annulla',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      // Azione per salvare la recensione
                      String vote = voteController.text;
                      String reviewText = reviewTextController.text;
                      
                      if (vote.isNotEmpty && reviewText.isNotEmpty) {
                        ReviewsService.addReview(
                          Review(                            
                            userGmt: gamertag,
                            rating: double.tryParse(vote) ?? 0.0,
                            date: formatDateString(DateTime.now().toString()), 
                            text: reviewText,
                            gameId: widget.gameId,
                            userId: auth.currentUser?.uid ?? '', 
                          ),
                        );

                        voteController.clear();
                        reviewTextController.clear();
                        
                        Navigator.of(context).pop();

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Recensione aggiunta con successo!'),
                            backgroundColor: Colors.green,
                          ),
                        );

                        refreshReviews();
                      } else {

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Per favore, compila tutti i campi'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFBD1212),
                    ),
                    child: const Text(
                      'Salva',
                      style: TextStyle(color: Color(0xFFFFFAF0)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Toolbar principale
          Container(
            height: kToolbarHeight,
            color: const Color(0xFFBD1212),
            child: const Padding(
              padding: EdgeInsets.only(left: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Goodgames',
                  style: TextStyle(
                    color: Color(0xFFFFFAF0),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),

          // Toolbar del titolo "Recensioni"
          SizedBox(
            height: 32,
            child: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Recensioni per ${widget.gameName}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),

          // RecyclerView con RefreshIndicator
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 5, right: 4),
              child: RefreshIndicator(
                onRefresh: () async {
                  refreshReviews();
                },
                child: ListView.builder(
                  itemCount: allReviews.length,
                  itemBuilder: (context, index) {
                    final review = allReviews[index];
                    return ReviewCard(
                      author: review.userGmt,
                      recensione: review.text,
                      rating: '${review.rating}/5',
                      data: review.date,
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
      // Bottone flottante
      floatingActionButton: FloatingActionButton(
        onPressed: showAddReviewDialog,
        backgroundColor: const Color(0xFFBD1212),
        shape: const CircleBorder(),
        elevation: 6,
        child: const Icon(
          Icons.add,
          color: Color(0xFFFFFAF0),
          size: 30,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  @override
  void dispose() {
    voteController.dispose();
    reviewTextController.dispose();
    super.dispose();
  }
}