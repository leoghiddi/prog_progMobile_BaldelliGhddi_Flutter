import 'package:flutter/material.dart';
import 'package:goodgames/screens/review_screen.dart';
import 'package:goodgames/models/favorite_game.dart';
import 'package:goodgames/services/favorite_services.dart';
import 'package:rawg_dart_wrapper/rawg_dart_wrapper.dart';

class GameCard extends StatelessWidget {
  final Game? game;
  final FavoriteGame? favoriteGame; 

  const GameCard({
    super.key,
    this.game,
    this.favoriteGame,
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
        width: double.infinity,
        child: Column(
          children: [
            // Card interna con i dettagli del gioco
            Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF7A0F0F),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Immagine del gioco
                    Container(
                      width: 60,
                      height: 60,
                      margin: const EdgeInsets.only(right: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFA6A2A2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: buildGameImage(),
                      ),
                    ),
                    
                    // Dettagli del gioco
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            game?.name ?? favoriteGame?.name ?? 'Titolo sconosciuto',
                            style: const TextStyle(
                              color: Color(0xFFFFFAF0),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            game?.released ?? favoriteGame?.released  ?? 'Data di rilascio sconosciuta',
                            style: const TextStyle(
                              color: Color(0xFFFFFAF0),
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    
                    // Rating
                    Column(
                      children: [
                        Text(
                          '${game?.rating.toStringAsFixed(1) ?? favoriteGame?.rating.toStringAsFixed(1)}/5',
                          style: const TextStyle(
                            color: Color(0xFFFFFAF0),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            // Pulsanti
            Container(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
              child: Row(
                children: [ 
                  buildFavbutton(),
                  buildFavText(),
                 
                  const Spacer(),
                  
                  // Pulsante Recensioni
                  InkWell(
                    onTap:(){
                      // Naviga alla schermata delle recensioni
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) =>  ReviewsScreen(
                          gameId: resolveGameId(),
                          gameName: game?.name ?? favoriteGame?.name ?? 'Titolo sconosciuto',
                        )),
                      );
                    },
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Text(
                        'Recensioni',
                        style: const TextStyle(
                          color: Color(0xFF7A0F0F),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  int resolveGameId() {
    final idValue = game?.id ?? favoriteGame?.id;
    if (idValue is int) return idValue;
    if (idValue is String) return int.tryParse(idValue) ?? 0;
    if (idValue is Game) return idValue.id.toInt();
    return 0;
  }

  Widget buildGameImage() {
    if (game?.backgroundImage != null && game!.backgroundImage.isNotEmpty || favoriteGame?.backgroundImage != null && favoriteGame!.backgroundImage!.isNotEmpty) {
      return Image.network(
        game?.backgroundImage ?? favoriteGame?.backgroundImage ?? '',
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(
            Icons.games,
            size: 40,
            color: Colors.white,
          );
        },
      );
    } else {
      // Se non c'è immagine, mostra un placeholder
      return const Icon(
        Icons.games,
        size: 40,
        color: Colors.white,
      );
    }
  }

  Widget buildFavbutton() {
    return InkWell(
      onTap: onFavoritePressed,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(8),
        child: favoriteGame?.isFavorite ?? false
            ? const Icon(
                Icons.favorite,
                color: Color(0xFF7A0F0F),
                size: 24,
              )
            : const Icon(
                Icons.favorite_border,
                color: Color(0xFF7A0F0F),
                size: 24,
              ),
      ),
    );
  }

  Widget buildFavText() {
    return InkWell(
      onTap: onFavoritePressed,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: favoriteGame?.isFavorite ?? false
            ? const Text(
                'Rimuovi dai preferiti',
                style: TextStyle(
                  color: Color(0xFF7A0F0F),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              )
            : const Text(
                'Aggiungi ai preferiti',
                style: TextStyle(
                  color: Color(0xFF7A0F0F),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
      ),
    );
  }

  void onFavoritePressed() async {
    if (game != null) {
      FavoriteService.addFavoriteGame(game!);
    }
    if (favoriteGame != null) {
      FavoriteService.removeFavoriteGame(favoriteGame!);
    }
  }
}