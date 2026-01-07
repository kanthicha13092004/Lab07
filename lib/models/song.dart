class Song {
  final String title;
  final String artist;
  final String image;
  bool isFavorite;
  int rank;

  Song({
    required this.title,
    required this.artist,
    required this.image,
    this.isFavorite = false,
    this.rank = 0,
  });
}
