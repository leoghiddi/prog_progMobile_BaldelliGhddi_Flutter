
class Review {
  final String userGmt;
  final double rating;
  final String date;
  final String text;
  final int gameId;
  final String userId;

  const Review({

    required this.userGmt,
    required this.rating,
    required this.date,
    required this.text,
    required this.gameId,
    required this.userId,
  });

  // Factory per creare un oggetto da JSON (Firestore)
  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      userGmt: json['userGmt'] ?? '',
      rating: json['rating'] ?? 0.0,
      date: json['date'] ?? '',
      text: json['text'] ?? '',
      gameId: json['gameId'] ?? 0,
      userId: json['userId'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userGmt': userGmt,
      'rating': rating,
      'date': date,
      'text': text,
      'gameId': gameId,
      'userId': userId,
    };
  }



  // Rating formattato come stringa
  String get formattedRating => '$rating/5';

  @override
  String toString() {
    return 'Review(userGmt: $userGmt, rating: $rating, date: $date, text: $text, gameId: $gameId, userId: $userId)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Review &&
        other.userGmt == userGmt &&
        other.rating == rating &&
        other.date == date &&
        other.text == text &&
        other.gameId == gameId &&
        other.userId == userId;
  }

  @override
  int get hashCode => Object.hash(userGmt, rating, date, text, gameId, userId);
}