/// The orders of the list of the tracks.
enum TrackSort {
  title('Titre'),
  artist('Artiste'),
  album('Album'),
  recentlyAdded('Ajout récent'),
  mostPlayed('Plus écoutés'),
  frequency('Fréquence');

  const TrackSort(this.label);

  final String label;

  static TrackSort fromName(String? name) {
    return TrackSort.values.firstWhere(
      (sort) => sort.name == name,
      orElse: () => TrackSort.title,
    );
  }
}
