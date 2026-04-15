import 'package:flutter/material.dart';
import 'package:goodgames/ui_compoents/favorite_game.dart';
import 'package:goodgames/services/favorite_services.dart';
import 'package:rawg_dart_wrapper/rawg_dart_wrapper.dart';
import 'package:goodgames/ui_compoents/game_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => SearchScreenState();
}

class SearchScreenState extends State<SearchScreen> {
  final TextEditingController searchController = TextEditingController();
  final FocusNode focusNode = FocusNode();
  
  List<Game> popularGames = [];
  List<Game> searchedGames = [];
  String errorMessage = '';
  bool hasError = false;
  List<FavoriteGame> favoriteGames = []; 

  @override
  void initState() {
    super.initState();
    
    Rawg(apiKey: 'ab6ae113b9154233bf6a668eece1507d');
    
    loadPopularGames();
    loadFavoriteGames();
    
    searchController.addListener(onSearchChanged);
  }

  @override
  void dispose() {
    searchController.removeListener(onSearchChanged);
    searchController.dispose();
    focusNode.dispose();
    super.dispose();
  }

  void onSearchChanged() {
    final query = searchController.text;
    if (query.isEmpty) {
      setState(() {
        searchedGames = [];
        hasError = false;
        errorMessage = '';
      });
    } else {
      searchedGames = []; 
      searchGames(query);
    }
  }

  void loadPopularGames() async {
    int currentPage = 1;
      try {
        while(currentPage <= 2){
          final response = await Rawg.getGames(order: Ordering.rating , page: currentPage);
          setState(() {
            popularGames += response;
            hasError = false;
            errorMessage = '';
          });
          currentPage++;
        }
      } catch (e) {
        setState(() {
          hasError = true;
          errorMessage = 'Errore nel caricamento dei giochi popolari. $e';
        });
      }

  }

  void searchGames(String query) async {
    int currentPage = 1;
    if (query.trim().isEmpty) {searchedGames = []; return;}
    try {
      while(currentPage <= 2){
        final response = await Rawg.getGames(query: query, order: Ordering.rating, page: currentPage);
        setState(() {
          searchedGames += response;
          
          
          if (response.isEmpty) {
            hasError = true;
            errorMessage = 'Nessun gioco trovato per "$query"';
          } else {
            hasError = false;
            errorMessage = '';
          }
        });
        currentPage++;
      }
    } catch (e) {
      setState(() {
        hasError = true;
        errorMessage = 'Errore durante la ricerca: $e';
      });
    }
  }

  void clearSearch() {
    searchController.clear();
    focusNode.unfocus();
    setState(() {
      searchedGames = [];
      hasError = false;
      errorMessage = '';
    });
  }

   Future<void> loadFavoriteGames() async {

    final games = await FavoriteService.getFavoriteGames();
    setState(() {
      favoriteGames = games;
  
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(  
        children: [
          // MaterialCardView per il SearchView
          Positioned(
            top: -10,
            left: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SizedBox(
                  height: 48,
                  child: Row(
                    children: [
                      const SizedBox(width: 8),
                      const Icon(Icons.search, color: Colors.grey),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: searchController,
                          focusNode: focusNode,
                          decoration: const InputDecoration(
                            hintText: 'Cerca un gioco...',
                            border: InputBorder.none,
                            hintStyle: TextStyle(color: Colors.grey),
                          ),
                          style: const TextStyle(fontSize: 16),
                          onSubmitted: (value) => searchGames(value),
                        ),
                      ),
                      if (searchController.text.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.clear, size: 20),
                          onPressed: clearSearch,
                        ),
                      const SizedBox(width: 8),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Contenuto principale
          Positioned(
            top: 20,
            left: 0,
            right: 0,
            bottom: 0,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: buildMainContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMainContent() {
    // Mostra messaggio di errore
    if (hasError && errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              errorMessage,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    // Mostra i risultati della ricerca o i giochi popolari
    final displayGames = searchController.text.isNotEmpty ? searchedGames : popularGames;
    
    if (displayGames.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: 16),
            Text(
              'Caricamento giochi...',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    // Lista dei giochi
    return ListView.builder(
      itemCount: displayGames.length,
      itemBuilder: (context, index) {
        for(var fav in favoriteGames){
          if(displayGames[index].id.toString() == fav.id){
            return GameCard(favoriteGame: fav);
          }
        }
        return GameCard(game: displayGames[index]);
      },
    );
  }
}
