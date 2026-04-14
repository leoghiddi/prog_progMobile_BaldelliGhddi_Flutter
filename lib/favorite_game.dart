class FavoriteGame {
  final String id;
  final String name;
  final String? backgroundImage;
  final bool isFavorite;
  final double rating;
  final String? released;

  const FavoriteGame({
    required this.id,
    required this.name,
    this.backgroundImage,
    required this.isFavorite,
    required this.rating,
    this.released,
  });


  // Converte l'oggetto in JSON (per salvare su Firestore)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'backgroundImage': backgroundImage,
      'isFavorite': isFavorite,
      'rating': rating,
      'released': released,
    };
  }

 
  // Crea un oggetto FavoriteGame da un Game di RAWG
  factory FavoriteGame.fromRawgGame(dynamic rawgGame, {bool isFavorite = true}) {
    return FavoriteGame(
      id: rawgGame.id.toString(),
      name: rawgGame.name,
      backgroundImage: rawgGame.backgroundImage,
      isFavorite: isFavorite,
      rating: rawgGame.rating,
      released: rawgGame.released,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FavoriteGame && other.id == id;
  }

}