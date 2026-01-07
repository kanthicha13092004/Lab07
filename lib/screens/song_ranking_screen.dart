import 'package:flutter/material.dart';
import '../data/song_data.dart';
import '../models/song.dart';
import '../widgets/song_list_item.dart';

class SongRankingScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onThemeToggle;

  const SongRankingScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeToggle,
  });

  @override
  State<SongRankingScreen> createState() => _SongRankingScreenState();
}

class _SongRankingScreenState extends State<SongRankingScreen> {
  late List<Song> songs;
  List<Song> favoritesSongs = [];

  @override
  void initState() {
    super.initState();
    songs = List.from(initialSongs);
    _updateRanks();
  }

  void _updateRanks() {
    for (int i = 0; i < songs.length; i++) {
      songs[i].rank = i + 1;
    }
  }

  void _updateFavorites() {
    favoritesSongs = songs.where((song) => song.isFavorite).toList();
  }

  @override
  Widget build(BuildContext context) {
    _updateFavorites();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '🎵 Music Ranking',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        elevation: 4,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: IconButton(
              icon: Icon(
                widget.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                size: 24,
              ),
              onPressed: widget.onThemeToggle,
              tooltip: 'Toggle Theme',
            ),
          ),
        ],
      ),
      body: songs.isEmpty
          ? _buildEmptyState()
          : Column(
              children: [
                // Header Stats
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  color: isDark
                      ? const Color(0xFF1E2547)
                      : Colors.deepPurple.shade100,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatCard(
                        'Total Songs',
                        songs.length.toString(),
                        Icons.music_note,
                        isDark,
                      ),
                      _buildStatCard(
                        'Favorites',
                        favoritesSongs.length.toString(),
                        Icons.favorite,
                        isDark,
                      ),
                    ],
                  ),
                ),
                // List
                Expanded(
                  child: ReorderableListView.builder(
                    buildDefaultDragHandles: false,
                    itemCount: songs.length,
                    onReorder: (oldIndex, newIndex) {
                      setState(() {
                        if (newIndex > oldIndex) newIndex--;
                        final song = songs.removeAt(oldIndex);
                        songs.insert(newIndex, song);
                        _updateRanks();
                      });
                    },
                    itemBuilder: (context, index) {
                      return SongListItem(
                        key: ValueKey(songs[index].title),
                        song: songs[index],
                        index: index,
                        onDismissed: () {
                          final removedSong = songs[index];
                          final removedIndex = index;

                          setState(() {
                            songs.removeAt(index);
                            _updateRanks();
                          });

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'ลบ "${removedSong.title}" แล้ว',
                              ),
                              duration: const Duration(seconds: 5),
                              action: SnackBarAction(
                                label: 'UNDO',
                                onPressed: () {
                                  setState(() {
                                    songs.insert(removedIndex, removedSong);
                                    _updateRanks();
                                  });
                                },
                              ),
                            ),
                          );
                        },
                        onFavoriteToggle: () {
                          setState(() {
                            songs[index].isFavorite =
                                !songs[index].isFavorite;
                            _updateFavorites();
                          });
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    bool isDark,
  ) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0A0E27) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.deepPurple.withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.deepPurple, size: 20),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.music_off,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No Songs Yet',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.grey.shade600,
                ),
          ),
        ],
      ),
    );
  }
}
