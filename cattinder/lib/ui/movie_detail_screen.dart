import 'package:flutter/material.dart';
import '../core/di.dart';
import '../data/star_wars_repository.dart';
import 'character_detail_screen.dart';

// Film adatlap: Részletes információk, nyitószöveg és a filmben szereplő karakterek
class MovieDetailScreen extends StatefulWidget {
  final Map<String, dynamic> movie;

  const MovieDetailScreen({super.key, required this.movie});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  final _repository = getIt<StarWarsRepository>();
  late Future<List<Map<String, dynamic>?>> _charactersFuture;

  @override
  void initState() {
    super.initState();
    final List<dynamic> charUrls = widget.movie['characters'] ?? [];

    // Az összes filmkarakter lekérése párhuzamosan
    _charactersFuture = Future.wait(
      charUrls.map((url) => _repository.getCharacterData(url as String)),
    );
  }

  // Azonosító kinyerése a kép URL összeállításához
  String _extractId(String? url) {
    if (url == null) return "1";
    final segments = url.split('/').where((s) => s.isNotEmpty).toList();
    if (segments.isEmpty) return "1";
    return segments.last;
  }

  // Tartalék UI elem képhiány esetére
  Widget _buildFallbackImage(
    String name,
    double width,
    double height, {
    bool isCircle = false,
  }) {
    final initial = name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '?';
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white12,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
      ),
      child: Center(
        child: Text(
          initial,
          style: TextStyle(
            fontSize: width * 0.4,
            color: Colors.white54,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final movie = widget.movie;
    final movieId = _extractId(movie['url']);
    final imageUrl =
        'https://images.weserv.nl/?url=https://starwars-visualguide.com/assets/img/films/$movieId.jpg';

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      extendBodyBehindAppBar: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Fejléc a film plakátjával és alapadataival
          Container(
            padding: const EdgeInsets.only(
              top: 100,
              bottom: 30,
              left: 24,
              right: 24,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF1B4332), Color(0xFF121212)],
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    imageUrl,
                    width: 120,
                    height: 160,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, st) =>
                        _buildFallbackImage(movie['title'] ?? '', 120, 160),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        movie['title'] ?? '',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Epizód: ${movie['episode_id'] ?? '?'}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Rendező: ${movie['director'] ?? '?'}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Producer: ${movie['producer'] ?? '?'}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Kiadva: ${movie['release_date'] ?? '?'}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Az ikonikus Star Wars nyitószöveg megjelenítése
          if (movie['opening_crawl'] != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 10.0,
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amber.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.movie_creation_outlined,
                      color: Colors.amber,
                      size: 24,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      movie['opening_crawl'].replaceAll('\r\n', ' '),
                      style: const TextStyle(
                        color: Colors.amber,
                        fontStyle: FontStyle.italic,
                        height: 1.5,
                        letterSpacing: 1.1,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Text(
              'Szereplők',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),

          // Filmkarakterek listája
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>?>>(
              future: _charactersFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.green),
                  );
                }

                final characters =
                    snapshot.data?.where((c) => c != null).toList() ?? [];

                if (characters.isEmpty) {
                  return const Center(
                    child: Text(
                      'Nincs adat.',
                      style: TextStyle(color: Colors.white54),
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: characters.length,
                  itemBuilder: (context, index) {
                    final character = characters[index]!;
                    final charId = _extractId(character['url']);
                    final charImageUrl =
                        'https://images.weserv.nl/?url=https://starwars-visualguide.com/assets/img/characters/$charId.jpg';

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 4,
                      ),
                      leading: ClipOval(
                        child: Image.network(
                          charImageUrl,
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, st) => _buildFallbackImage(
                            character['name'] ?? '',
                            40,
                            40,
                            isCircle: true,
                          ),
                        ),
                      ),
                      title: Text(
                        character['name'] ?? '',
                        style: const TextStyle(color: Colors.white),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: Colors.white,
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                CharacterDetailScreen(character: character),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
