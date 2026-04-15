// lib/models/review.dart
class Review {
  final String author;
  final int rating;
  final String date;
  final String text;

  const Review({
    required this.author,
    required this.rating,
    required this.date,
    required this.text,
  });

  // Factory per creare un oggetto da JSON (Firestore)
  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      author: json['author'] ?? '',
      rating: json['rating'] ?? 0,
      date: json['date'] ?? '',
      text: json['text'] ?? '',
    );
  }


  // Rating formattato come stringa
  String get formattedRating => '$rating/5';

  @override
  String toString() {
    return 'Review(author: $author, rating: $rating, date: $date, text: $text)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Review &&
        other.author == author &&
        other.rating == rating &&
        other.date == date &&
        other.text == text;
  }

  @override
  int get hashCode => Object.hash(author, rating, date, text);
}