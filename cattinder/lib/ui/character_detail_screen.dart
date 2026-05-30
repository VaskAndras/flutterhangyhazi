import 'package:flutter/material.dart';
import '../core/di.dart';
import '../data/star_wars_repository.dart';
import 'movie_detail_screen.dart';

// Karakter részletező képernyő: Bővített adatokkal és filmekkel
class CharacterDetailScreen extends StatefulWidget {
  final Map<String, dynamic> character;

  const CharacterDetailScreen({super.key, required this.character});

  @override
  State<CharacterDetailScreen> createState() => _CharacterDetailScreenState();
}

class _CharacterDetailScreenState extends State<CharacterDetailScreen> {
  final _repository = getIt<StarWarsRepository>();
  late Future<List<Map<String, dynamic>?>> _moviesFuture;

  @override
  void initState() {
    super.initState();
    final List<dynamic> filmUrls = widget.character['films'] ?? [];

    // A karakterhez tartozó filmek aszinkron, párhuzamos lekérése
    _moviesFuture = Future.wait(
      filmUrls.map((url) => _repository.getMovieData(url as String)),
    );
  }

  // Azonosító kinyerése a kép URL összeállításához
  String _extractId(String? url) {
    if (url == null) return "1";
    final segments = url.split('/').where((s) => s.isNotEmpty).toList();
    if (segments.isEmpty) return "1";
    return segments.last;
  }

  // Tartalék UI elem, ha nincs kép a szerveren
  Widget _buildFallbackImage(String name, double width, double height) {
    final initial = name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '?';
    return Container(
      width: width,
      height: height,
      color: Colors.white12,
      child: Center(
        child: Text(
          initial,
          style: const TextStyle(
            fontSize: 40,
            color: Colors.white54,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // Segédfüggvény a bővített adatok (kis kártyák) megjelenítéséhez
  Widget _buildInfoItem(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(color: Colors.white54, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final character = widget.character;
    final charId = _extractId(character['url']);
    final imageUrl =
        'https://images.weserv.nl/?url=https://starwars-visualguide.com/assets/img/characters/$charId.jpg';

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
          // Fejléc az alapvető információkkal és a képpel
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
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    imageUrl,
                    width: 120,
                    height: 160,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, st) =>
                        _buildFallbackImage(character['name'] ?? '', 120, 160),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        character['name'] ?? 'Ismeretlen',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Született: ${character['birth_year'] ?? '?'}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Nem: ${character['gender'] ?? '?'}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Bővített fizikai jellemzők rácsos elrendezésben
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Fizikai jellemzők',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildInfoItem(
                      'Magasság',
                      '${character['height'] ?? '?'} cm',
                    ),
                    _buildInfoItem('Súly', '${character['mass'] ?? '?'} kg'),
                    _buildInfoItem('Hajszín', character['hair_color'] ?? '?'),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildInfoItem('Szemszín', character['eye_color'] ?? '?'),
                    _buildInfoItem('Bőrszín', character['skin_color'] ?? '?'),
                    // Üres helykitöltő a szimmetria kedvéért
                    const SizedBox(width: 50),
                  ],
                ),
                const SizedBox(height: 24),
                const Divider(color: Colors.white24, thickness: 1),
              ],
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Text(
              'Filmek',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),

          // A karakterhez tartozó filmek listája
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>?>>(
              future: _moviesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.green),
                  );
                }

                final movies =
                    snapshot.data?.where((m) => m != null).toList() ?? [];

                if (movies.isEmpty) {
                  return const Center(
                    child: Text(
                      'Nincs adat.',
                      style: TextStyle(color: Colors.white54),
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: movies.length,
                  itemBuilder: (context, index) {
                    final movie = movies[index]!;
                    final movieId = _extractId(movie['url']);
                    final movieImageUrl =
                        'https://images.weserv.nl/?url=https://starwars-visualguide.com/assets/img/films/$movieId.jpg';

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 4,
                      ),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Image.network(
                          movieImageUrl,
                          width: 40,
                          height: 50,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, st) =>
                              _buildFallbackImage(movie['title'] ?? '', 40, 50),
                        ),
                      ),
                      title: Text(
                        movie['title'] ?? '',
                        style: const TextStyle(color: Colors.white),
                      ),
                      subtitle: Text(
                        'Epizód: ${movie['episode_id'] ?? '?'}',
                        style: const TextStyle(color: Colors.white54),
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
                                MovieDetailScreen(movie: movie),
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
