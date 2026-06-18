/// 30 rotating motivational quotes for the home screen "Quote of the Day".
///
/// The quote shown is selected deterministically by the current day of the
/// year, so every user sees the same quote on a given day and it changes
/// automatically at midnight.
class Quotes {
  Quotes._();

  static const List<String> all = [
    "The only bad workout is the one that didn't happen.",
    "Push yourself, because no one else is going to do it for you.",
    "Success starts with self-discipline.",
    "Sweat is just fat crying.",
    "Your body can stand almost anything. It's your mind you have to convince.",
    "Discipline is choosing between what you want now and what you want most.",
    "The pain you feel today will be the strength you feel tomorrow.",
    "Don't limit your challenges, challenge your limits.",
    "Strive for progress, not perfection.",
    "A one-hour workout is 4% of your day. No excuses.",
    "Take care of your body. It's the only place you have to live.",
    "The hardest lift of all is lifting your butt off the couch.",
    "Wake up with determination, go to bed with satisfaction.",
    "It's going to be a journey. It's not a sprint to get in shape.",
    "Believe in yourself and all that you are.",
    "Fall in love with the process and the results will come.",
    "Motivation is what gets you started. Habit is what keeps you going.",
    "Small progress is still progress.",
    "You don't have to be extreme, just consistent.",
    "The only way to define your limits is by going beyond them.",
    "Excuses don't burn calories.",
    "Train like a beast, look like a beauty.",
    "What seems impossible today will one day become your warm-up.",
    "Every workout counts, no matter how small.",
    "Strength does not come from winning. Your struggles develop your strengths.",
    "Today's actions are tomorrow's results.",
    "You are one workout away from a good mood.",
    "Energy and persistence conquer all things.",
    "Make yourself proud.",
    "Consistency is what transforms average into excellence.",
  ];

  /// Returns a quote chosen by the day of the year, rotating through all 30
  /// quotes (wraps around for any day count beyond the list length).
  static String quoteOfTheDay([DateTime? date]) {
    final now = date ?? DateTime.now();
    final startOfYear = DateTime(now.year, 1, 1);
    final dayOfYear = now.difference(startOfYear).inDays;
    return all[dayOfYear % all.length];
  }
}
