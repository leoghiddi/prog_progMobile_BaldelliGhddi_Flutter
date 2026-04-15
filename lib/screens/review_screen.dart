import 'package:flutter/material.dart';
import 'package:goodgames/ui_compoents/review_card.dart';
import 'package:goodgames/models/review.dart';

class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key});

  @override
  State<ReviewsScreen> createState() => ReviewsScreenState();
}

class ReviewsScreenState extends State<ReviewsScreen> {
  List<Review> reviews = [];

  @override
  void initState() {
    super.initState();
    loadReviews();
  }

  void loadReviews() {
    reviews = createSampleReviews();
    setState(() {});
  }

  void refreshReviews() {
    // Simula un aggiornamento
    loadReviews();
  }

  List<Review> createSampleReviews() {
    return [
      Review(
        author: "Marco Rossi",
        rating: 4,
        date: "15/03/2023",
        text: "Gioco fantastico! Grafica incredibile.",
      ),
      Review(
        author: "Laura Bianchi",
        rating: 5,
        date: "10/02/2023",
        text: "Capolavoro assoluto! Consigliato.",
      ),
      Review(
        author: "Alessandro Verdi",
        rating: 2,
        date: "28/01/2023",
        text: "Gioco deludente con molti bug.",
      ),
    ];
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
          const SizedBox(
            height: 32,
            child: Padding(
              padding: EdgeInsets.only(left: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Recensioni',
                  style: TextStyle(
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
              padding: const EdgeInsets.only(top: 115, right: 4),
              child: RefreshIndicator(
                onRefresh: () async {
                  refreshReviews();
                },
                child: ListView.builder(
                  itemCount: reviews.length,
                  itemBuilder: (context, index) {
                    final review = reviews[index];
                    return ReviewCard(
                      autore: review.author,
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
    );
  }
}