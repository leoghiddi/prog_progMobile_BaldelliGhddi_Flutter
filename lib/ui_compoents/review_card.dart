import 'package:flutter/material.dart';

class ReviewCard extends StatelessWidget {
  final String author;
  final String recensione;
  final String rating;
  final String data;

  const ReviewCard({
    super.key,
    required this.author,
    required this.recensione,
    required this.rating,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: SizedBox(
        height: 80,
        width: double.infinity,
        child: Stack(
          children: [
            // Autore
            Positioned(
              left: 5,
              top: 5,
              child: Text(
                author,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            
            // Testo della recensione
            Positioned(
              left: 5,
              top: 30,
              child: Text(
                recensione,
                style: const TextStyle(
                  fontSize: 18,
                ),
              ),
            ),
            
            // Rating
            Positioned(
              right: 5,
              top: 30,
              child: Text(
                rating,
                style: const TextStyle(
                  fontSize: 18,
                ),
              ),
            ),
            
            // Data
            Positioned(
              left: 5,
              bottom: 5,
              child: Text(
                data,
                style: const TextStyle(
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}