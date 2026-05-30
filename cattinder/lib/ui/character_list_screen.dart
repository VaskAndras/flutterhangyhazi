import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/star_wars_state.dart';
import 'character_detail_screen.dart';

class CharacterListScreen extends StatelessWidget {
  const CharacterListScreen({super.key});

  // Segédfüggvény a képek azonosítójának kinyeréséhez
  String _extractId(String? url) {
    if (url == null) return "1";
    final segments = url.split('/').where((s) => s.isNotEmpty).toList();
    if (segments.isEmpty) return "1";
    return segments.last;
  }

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<StarWarsState>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: Column(
        children: [
          // Sötétzöld színátmenetes fejléc
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 80, bottom: 40),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF1B4332), Color(0xFF121212)],
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: Colors.black26,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.flash_on,
                    color: Colors.redAccent,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Characters',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // Karakterek listája képernyőfüggetlen dinamikus bővüléssel
          Expanded(
            child: state.isLoading && state.characters.isEmpty
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.green),
                  )
                : ListView.builder(
                    padding: EdgeInsets.zero,
                    // Ha van még adat a szerveren, hozzáadunk +1 helyet a töltőikonnak
                    itemCount:
                        state.characters.length + (state.hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      // Amikor a lista eléri a végét, automatikusan betöltjük a következő adagot
                      if (index == state.characters.length - 1) {
                        if (!state.isFetchingMore && state.hasMore) {
                          Future.microtask(() {
                            Provider.of<StarWarsState>(
                              context,
                              listen: false,
                            ).fetchMore();
                          });
                        }
                      }

                      // A legutolsó index maga a zöld töltőkarika
                      if (index == state.characters.length) {
                        return const Padding(
                          padding: EdgeInsets.all(24.0),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: Colors.greenAccent,
                            ),
                          ),
                        );
                      }

                      final character = state.characters[index];
                      final charId = _extractId(character['url']);
                      final charImageUrl =
                          'https://images.weserv.nl/?url=https://starwars-visualguide.com/assets/img/characters/$charId.jpg';

                      return Container(
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Colors.white12, width: 1),
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 8,
                          ),
                          leading: ClipOval(
                            child: Image.network(
                              charImageUrl,
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                              errorBuilder: (ctx, err, st) => Container(
                                width: 40,
                                height: 40,
                                color: Colors.white12,
                                child: Center(
                                  child: Text(
                                    (character['name'] ?? '?')
                                        .substring(0, 1)
                                        .toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white54,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            character['name'] ?? 'Ismeretlen',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          trailing: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Colors.white54,
                                size: 20,
                              ),
                              SizedBox(width: 16),
                              Icon(
                                Icons.chevron_right,
                                color: Colors.white,
                                size: 24,
                              ),
                            ],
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
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
