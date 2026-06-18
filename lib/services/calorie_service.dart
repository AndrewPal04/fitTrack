/// MET (Metabolic Equivalent of Task) values per workout category.
/// Calories = MET × weightKg × durationHours
class CalorieService {
  static const Map<String, double> _metValues = {
    'strength': 5.0,
    'cardio': 8.0,
    'hiit': 10.0,
    'yoga': 3.0,
    'flexibility': 2.5,
  };

  /// Returns estimated calories burned. Falls back to MET 5.0 for unknown categories.
  double estimateCalories(String category, int durationMinutes, double weightKg) {
    final met = _metValues[category.toLowerCase()] ?? 5.0;
    final hours = durationMinutes / 60.0;
    return met * weightKg * hours;
  }
}
