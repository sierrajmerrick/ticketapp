class Show {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final String time;
  final double price;
  final String imagePath;
  final String stripeLink;
  final String city;
  final String venue;
  final String artist;
  final String postalCode;

  const Show({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.time,
    required this.price,
    required this.imagePath,
    required this.stripeLink,
    this.city = '',
    this.venue = '',
    this.artist = '',
    this.postalCode = '',
  });

  bool matchesSearch({
    required String query,
    required String location,
    DateTime? onDate,
  }) {
    final searchText = query.trim().toLowerCase();
    final searchLocation = location.trim().toLowerCase();
    return (onDate == null ||
            (onDate.year == date.year &&
                onDate.month == date.month &&
                onDate.day == date.day)) &&
        [
          city,
          postalCode,
        ].any((value) => value.toLowerCase().contains(searchLocation)) &&
        [
          title,
          artist,
          venue,
        ].any((value) => value.toLowerCase().contains(searchText));
  }
}
