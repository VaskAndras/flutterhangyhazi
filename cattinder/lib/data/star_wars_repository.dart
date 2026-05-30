import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';

// Az API kommunikációért és az adatok letöltéséért felelős osztály
@lazySingleton
class StarWarsRepository {
  // Segédfüggvény az elavult API címek automatikus átirányítására a stabil tükörszerverre
  String _fixUrl(String url) {
    if (url.contains('swapi.dev')) {
      return url.replaceAll('swapi.dev', 'swapi.py4e.com');
    }
    return url;
  }

  // Karakterlista lekérése oldalak szerint
  Future<Map<String, dynamic>?> getCharactersPage(String url) async {
    try {
      final fixedUrl = _fixUrl(url);
      final response = await http.get(Uri.parse(fixedUrl));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
    } catch (e) {
      print("Hálózati hiba a lista lekérésekor: $e");
    }
    return null;
  }

  // Egy adott film adatainak lekérése
  Future<Map<String, dynamic>?> getMovieData(String url) async {
    try {
      final fixedUrl = _fixUrl(url);
      final response = await http.get(Uri.parse(fixedUrl));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
    } catch (e) {
      print("Hiba a film adatainak lekérésekor: $e");
    }
    return null;
  }

  // Egy adott karakter részletes adatainak lekérése időtúllépés elleni védelemmel
  Future<Map<String, dynamic>?> getCharacterData(String url) async {
    try {
      final fixedUrl = _fixUrl(url);
      final response = await http
          .get(Uri.parse(fixedUrl))
          .timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
    } catch (e) {
      print("Hiba a karakter adatainak lekérésekor: $e");
    }
    return null;
  }
}
