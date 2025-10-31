class AutocompleteSuggestion {
  final String title;
  final String city;
  final String state;
  final String country;
  final String searchType;
  final List<String> searchQuery;

  const AutocompleteSuggestion({
    required this.title,
    required this.city,
    required this.state,
    required this.country,
    required this.searchType,
    required this.searchQuery,
  });
}


