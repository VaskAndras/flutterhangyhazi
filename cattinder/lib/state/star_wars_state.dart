import 'package:flutter/material.dart';
import '../core/di.dart';
import '../data/star_wars_repository.dart';

// Globális állapotkezelő a karakteradatok menedzselésére
class StarWarsState extends ChangeNotifier {
  final StarWarsRepository _repository = getIt<StarWarsRepository>();

  List<dynamic> characters = [];
  String? _nextUrl = 'https://swapi.py4e.com/api/people/';

  bool isLoading = false;
  bool isFetchingMore = false;

  // Ebből tudja a felület, hogy van-e értelme tovább tölteni
  bool get hasMore => _nextUrl != null;

  StarWarsState() {
    loadInitialCharacters();
  }

  // Az első 10 karakter letöltése
  Future<void> loadInitialCharacters() async {
    if (_nextUrl == null) return;
    isLoading = true;
    notifyListeners();

    try {
      final data = await _repository.getCharactersPage(_nextUrl!);
      if (data != null) {
        characters = data['results'] ?? [];
        _nextUrl = data['next'];
      }
    } catch (e) {
      debugPrint("Hiba az első betöltésnél: $e");
    }

    isLoading = false;
    notifyListeners();
  }

  // A következő adag karakter letöltése a listához
  Future<void> fetchMore() async {
    if (isFetchingMore || _nextUrl == null) return;

    isFetchingMore = true;
    notifyListeners();

    try {
      final data = await _repository.getCharactersPage(_nextUrl!);
      if (data != null) {
        final List<dynamic> newCharacters = data['results'] ?? [];
        characters.addAll(newCharacters);
        _nextUrl = data['next'];
      }
    } catch (e) {
      debugPrint("Hiba a lapozás során: $e");
    }

    isFetchingMore = false;
    notifyListeners();
  }
}
