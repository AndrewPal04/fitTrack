import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../constants/quotes.dart';
import '../../models/user_model.dart';
import '../../models/workout_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../widgets/shimmer_box.dart';
import '../history/workout_history_screen.dart';
import '../library/exercise_library_screen.dart';
import '../log_workout/log_workout_screen.dart';
import '../profile/profile_screen.dart';
import '../progress/progress_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  int _selectedTabIndex = 0;

  UserModel? _user;
  double _caloriesToday = 0;
  int _minutesToday = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHomeData();
  }

  Future<void> _loadHomeData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    final currentUser = _authService.getCurrentUser();
    if (currentUser == null) {
      setState(() => _isLoading = false);
      return;
    }

    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final endOfToday = startOfToday
        .add(const Duration(days: 1))
        .subtract(const Duration(milliseconds: 1));

    final user = await _firestoreService.getUserProfile(currentUser.uid);

    List<WorkoutModel> todaysWorkouts = [];
    try {
      todaysWorkouts = await _firestoreService.getWorkoutsByDateRange(
        currentUser.uid,
        startOfToday,
        endOfToday,
      );
    } catch (_) {}

    final totalCalories = todaysWorkouts.fold<double>(
      0,
      (sum, w) => sum + w.caloriesBurned,
    );
    final totalMinutes = todaysWorkouts.fold<int>(
      0,
      (sum, w) => sum + w.durationMinutes,
    );

    if (!mounted) return;
    setState(() {
      _user = user;
      _caloriesToday = totalCalories;
      _minutesToday = totalMinutes;
      _isLoading = false;
    });
  }

  void _onTabTapped(int index) {
    HapticFeedback.lightImpact();
    setState(() => _selectedTabIndex = index);
  }

  void _openLogWorkout() {
    HapticFeedback.lightImpact();
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const LogWorkoutScreen()))
        .then((_) => _loadHomeData());
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      _buildHomeTab(context),
      const LogWorkoutScreen(),
      const ExerciseLibraryScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _selectedTabIndex,
          children: tabs,
        ),
      ),
      floatingActionButton: _selectedTabIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _openLogWorkout,
              icon: const Icon(Icons.add),
              label: const Text('Quick Log'),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedTabIndex,
        onTap: _onTabTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            activeIcon: Icon(Icons.add_circle),
            label: 'Log',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center_outlined),
            activeIcon: Icon(Icons.fitness_center),
            label: 'Library',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab(BuildContext context) {
    if (_isLoading) {
      return _buildShimmer(context);
    }

    return RefreshIndicator(
      onRefresh: _loadHomeData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildGreeting(context),
          const SizedBox(height: 20),
          _buildStreakCard(context),
          const SizedBox(height: 16),
          _buildTodaysSummaryCard(context),
          const SizedBox(height: 16),
          _buildQuoteCard(context),
          const SizedBox(height: 24),
          Text(
            'Quick Access',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 12),
          _buildShortcutRow(context),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildShimmer(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const ShimmerBox(height: 32, width: 200),
        const SizedBox(height: 20),
        const ShimmerBox(height: 84, borderRadius: 12),
        const SizedBox(height: 16),
        const ShimmerBox(height: 100, borderRadius: 12),
        const SizedBox(height: 16),
        const ShimmerBox(height: 72, borderRadius: 12),
        const SizedBox(height: 24),
        const ShimmerBox(height: 20, width: 120),
        const SizedBox(height: 12),
        Row(
          children: const [
            Expanded(child: ShimmerBox(height: 110, borderRadius: 12)),
            SizedBox(width: 12),
            Expanded(child: ShimmerBox(height: 110, borderRadius: 12)),
            SizedBox(width: 12),
            Expanded(child: ShimmerBox(height: 110, borderRadius: 12)),
          ],
        ),
      ],
    );
  }

  Widget _buildGreeting(BuildContext context) {
    final name = _user?.name.isNotEmpty == true ? _user!.name : 'there';
    return Text(
      '${_greetingForTimeOfDay()}, $name!',
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
    );
  }

  String _greetingForTimeOfDay() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Widget _buildStreakCard(BuildContext context) {
    final streak = _user?.streakCount ?? 0;
    final lastWorkout = _user?.lastWorkoutDate;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.local_fire_department, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$streak day${streak == 1 ? '' : 's'} streak',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    lastWorkout != null
                        ? 'Last workout: ${_formatDate(lastWorkout)}'
                        : 'No workouts logged yet',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodaysSummaryCard(BuildContext context) {
    final hasWorkout = _caloriesToday > 0 || _minutesToday > 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Today's Summary",
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 16),
            if (!hasWorkout)
              _buildNoWorkoutEmptyState(context)
            else
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryStat(
                      context,
                      icon: Icons.local_fire_department_outlined,
                      value: '${_caloriesToday.round()}',
                      label: 'Calories',
                    ),
                  ),
                  Expanded(
                    child: _buildSummaryStat(
                      context,
                      icon: Icons.timer_outlined,
                      value: '$_minutesToday min',
                      label: 'Workout Time',
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoWorkoutEmptyState(BuildContext context) {
    return Column(
      children: [
        Icon(
          Icons.directions_run_outlined,
          size: 48,
          color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
        ),
        const SizedBox(height: 8),
        Text(
          'No workouts logged today',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 12),
        FilledButton.tonal(
          onPressed: _openLogWorkout,
          child: const Text('Log a Workout'),
        ),
      ],
    );
  }

  Widget _buildSummaryStat(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _buildQuoteCard(BuildContext context) {
    final quote = Quotes.quoteOfTheDay();
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.format_quote),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                quote,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShortcutRow(BuildContext context) {
    return SizedBox(
      height: 110,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildShortcutCard(
            context,
            icon: Icons.fitness_center,
            label: 'Exercise\nLibrary',
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const ExerciseLibraryScreen()),
              );
            },
          ),
          const SizedBox(width: 12),
          _buildShortcutCard(
            context,
            icon: Icons.bar_chart,
            label: 'Progress',
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProgressScreen()),
              );
            },
          ),
          const SizedBox(width: 12),
          _buildShortcutCard(
            context,
            icon: Icons.history,
            label: 'History',
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const WorkoutHistoryScreen()),
              );
            },
          ),
          const SizedBox(width: 12),
          _buildShortcutCard(
            context,
            icon: Icons.person,
            label: 'Profile',
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildShortcutCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 100,
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon,
                    size: 28,
                    color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
