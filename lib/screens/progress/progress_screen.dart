import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../models/workout_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../widgets/shimmer_box.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  final _auth = AuthService();
  final _firestore = FirestoreService();

  bool _isLoading = true;
  List<WorkoutModel> _allWorkouts = [];

  // Weekly chart: index 0 = 6 days ago, index 6 = today
  List<double> _weeklyCalories = List.filled(7, 0);

  // Monthly heatmap: day-of-month -> total calories
  Map<int, double> _monthlyCalories = {};
  int _prDay = -1;

  // All-time stats
  int _totalWorkouts = 0;
  int _currentStreak = 0;
  int _longestStreak = 0;
  double _totalCalories = 0;
  String _mostTrainedMuscle = '—';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    final currentUser = _auth.getCurrentUser();
    if (currentUser == null) {
      setState(() => _isLoading = false);
      return;
    }

    final results = await Future.wait([
      _firestore.getWorkoutHistory(currentUser.uid),
      _firestore.getUserProfile(currentUser.uid),
    ]);

    final workouts = results[0] as List<WorkoutModel>;
    final user = results[1] as UserModel?;

    _computeStats(workouts, user);

    if (mounted) {
      setState(() {
        _allWorkouts = workouts;
        _isLoading = false;
      });
    }
  }

  void _computeStats(List<WorkoutModel> workouts, UserModel? user) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Weekly calories (past 7 days)
    final weekly = List.filled(7, 0.0);
    for (final w in workouts) {
      final d = DateTime(w.date.year, w.date.month, w.date.day);
      final diff = today.difference(d).inDays;
      if (diff >= 0 && diff < 7) {
        weekly[6 - diff] += w.caloriesBurned;
      }
    }
    _weeklyCalories = weekly;

    // Monthly heatmap (current month)
    final monthly = <int, double>{};
    for (final w in workouts) {
      if (w.date.year == now.year && w.date.month == now.month) {
        monthly[w.date.day] = (monthly[w.date.day] ?? 0) + w.caloriesBurned;
      }
    }
    _monthlyCalories = monthly;
    _prDay = monthly.isEmpty
        ? -1
        : monthly.entries.reduce((a, b) => a.value >= b.value ? a : b).key;

    // All-time stats
    _totalWorkouts = workouts.length;
    _currentStreak = user?.streakCount ?? 0;
    _totalCalories = workouts.fold(0, (s, w) => s + w.caloriesBurned);
    _longestStreak = _computeLongestStreak(workouts);

    // Most trained muscle group
    final muscleCount = <String, int>{};
    for (final w in workouts) {
      for (final e in w.exercises) {
        for (final m in e.muscleGroups) {
          muscleCount[m] = (muscleCount[m] ?? 0) + 1;
        }
      }
    }
    _mostTrainedMuscle = muscleCount.isEmpty
        ? '—'
        : muscleCount.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  int _computeLongestStreak(List<WorkoutModel> workouts) {
    if (workouts.isEmpty) return 0;
    final days = workouts
        .map((w) => DateTime(w.date.year, w.date.month, w.date.day))
        .toSet()
        .toList()
      ..sort();
    int longest = 1, current = 1;
    for (int i = 1; i < days.length; i++) {
      if (days[i].difference(days[i - 1]).inDays == 1) {
        current++;
        if (current > longest) longest = current;
      } else {
        current = 1;
      }
    }
    return longest;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Progress'), centerTitle: false),
      body: _isLoading
          ? _buildShimmer()
          : _allWorkouts.isEmpty
              ? _buildEmptyState(context)
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    children: [
                      _buildWeeklyChart(context),
                      const SizedBox(height: 20),
                      _buildMonthlyHeatmap(context),
                      const SizedBox(height: 20),
                      _buildStatCards(context),
                      const SizedBox(height: 20),
                      _buildRecentWorkouts(context),
                    ],
                  ),
                ),
    );
  }

  // ── Shimmer Skeleton ────────────────────────────────────────────────────────

  Widget _buildShimmer() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        const ShimmerBox(height: 240, borderRadius: 12),
        const SizedBox(height: 20),
        const ShimmerBox(height: 220, borderRadius: 12),
        const SizedBox(height: 20),
        const ShimmerBox(height: 24, width: 120),
        const SizedBox(height: 12),
        Row(
          children: const [
            Expanded(child: ShimmerBox(height: 100, borderRadius: 12)),
            SizedBox(width: 8),
            Expanded(child: ShimmerBox(height: 100, borderRadius: 12)),
            SizedBox(width: 8),
            Expanded(child: ShimmerBox(height: 100, borderRadius: 12)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: const [
            Expanded(child: ShimmerBox(height: 100, borderRadius: 12)),
            SizedBox(width: 8),
            Expanded(child: ShimmerBox(height: 100, borderRadius: 12)),
            SizedBox(width: 8),
            Expanded(child: SizedBox()),
          ],
        ),
        const SizedBox(height: 20),
        const ShimmerBox(height: 24, width: 140),
        const SizedBox(height: 12),
        const ShimmerBox(height: 72, borderRadius: 12),
        const SizedBox(height: 8),
        const ShimmerBox(height: 72, borderRadius: 12),
        const SizedBox(height: 8),
        const ShimmerBox(height: 72, borderRadius: 12),
      ],
    );
  }

  // ── Empty State ─────────────────────────────────────────────────────────────

  Widget _buildEmptyState(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.7,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.bar_chart_rounded,
                      size: 80,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurfaceVariant
                          .withValues(alpha: 0.35),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'No Progress Data Yet',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Log your first workout to start seeing your progress charts and stats here.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 28),
                    FilledButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.add),
                      label: const Text('Log a Workout'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Weekly Bar Chart ────────────────────────────────────────────────────────

  Widget _buildWeeklyChart(BuildContext context) {
    final now = DateTime.now();
    const dayAbbr = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final labels = List.generate(
      7,
      (i) => dayAbbr[now.subtract(Duration(days: 6 - i)).weekday - 1],
    );

    final rawMax = _weeklyCalories.reduce((a, b) => a > b ? a : b);
    final chartMax = rawMax < 100 ? 100.0 : rawMax * 1.25;
    final interval = (chartMax / 4).ceilToDouble();
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 12),
              child: Text(
                'Calories Burned — Past 7 Days',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  maxY: chartMax,
                  barGroups: List.generate(7, (i) {
                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: _weeklyCalories[i],
                          color: primaryColor,
                          width: 18,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                          backDrawRodData: BackgroundBarChartRodData(
                            show: true,
                            toY: chartMax,
                            color: primaryColor.withValues(alpha: 0.08),
                          ),
                        ),
                      ],
                    );
                  }),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 42,
                        interval: interval,
                        getTitlesWidget: (value, meta) {
                          if (value == 0 || value == meta.max) {
                            return const SizedBox.shrink();
                          }
                          return Text(
                            '${value.round()}',
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final i = value.toInt();
                          if (i < 0 || i >= 7) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              labels[i],
                              style: const TextStyle(fontSize: 11),
                            ),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: interval,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: Colors.grey.shade200,
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      tooltipRoundedRadius: 8,
                      getTooltipColor: (_) =>
                          Theme.of(context).colorScheme.inverseSurface,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                          BarTooltipItem(
                        '${rod.toY.round()} kcal',
                        TextStyle(
                          color: Theme.of(context).colorScheme.onInverseSurface,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Monthly Heatmap ─────────────────────────────────────────────────────────

  Widget _buildMonthlyHeatmap(BuildContext context) {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final leadingBlanks = DateTime(now.year, now.month, 1).weekday - 1;

    const monthNames = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${monthNames[now.month - 1]} ${now.year} — Consistency',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Row(
              children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                  .map(
                    (d) => Expanded(
                      child: Center(
                        child: Text(
                          d,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 6),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemCount: leadingBlanks + daysInMonth,
              itemBuilder: (context, index) {
                if (index < leadingBlanks) return const SizedBox.shrink();

                final day = index - leadingBlanks + 1;
                final calories = _monthlyCalories[day] ?? 0;
                final isPR = day == _prDay && calories > 0;
                final hasWorkout = calories > 0;

                final Color cellColor;
                if (isPR) {
                  cellColor = const Color(0xFF007BFF);
                } else if (hasWorkout) {
                  cellColor = const Color(0xFF90CAF9);
                } else {
                  cellColor = Colors.grey.shade300;
                }

                return Container(
                  decoration: BoxDecoration(
                    color: cellColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Center(
                    child: Text(
                      '$day',
                      style: TextStyle(
                        fontSize: 10,
                        color: hasWorkout ? Colors.white : Colors.grey.shade600,
                        fontWeight:
                            isPR ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _legendSquare(Colors.grey.shade300),
                const SizedBox(width: 4),
                const Text('No workout', style: TextStyle(fontSize: 11)),
                const SizedBox(width: 12),
                _legendSquare(const Color(0xFF90CAF9)),
                const SizedBox(width: 4),
                const Text('Workout', style: TextStyle(fontSize: 11)),
                const SizedBox(width: 12),
                _legendSquare(const Color(0xFF007BFF)),
                const SizedBox(width: 4),
                const Text('PR Day', style: TextStyle(fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _legendSquare(Color color) => Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2),
        ),
      );

  // ── Stat Cards ──────────────────────────────────────────────────────────────

  Widget _buildStatCards(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'All-Time Stats',
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _statCard(
                context,
                icon: Icons.fitness_center,
                value: '$_totalWorkouts',
                label: 'Total\nWorkouts',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _statCard(
                context,
                icon: Icons.local_fire_department,
                value: '$_currentStreak',
                label: 'Current\nStreak',
                iconColor: Colors.deepOrange,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _statCard(
                context,
                icon: Icons.emoji_events,
                value: '$_longestStreak',
                label: 'Longest\nStreak',
                iconColor: const Color(0xFFFFC107),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _statCard(
                context,
                icon: Icons.bolt,
                value: '${_totalCalories.round()}',
                label: 'Total Calories\nBurned',
                iconColor: Colors.orange,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _statCard(
                context,
                icon: Icons.sports_gymnastics,
                value: _mostTrainedMuscle,
                label: 'Most Trained\nMuscle',
                smallValue: _mostTrainedMuscle.length > 8,
              ),
            ),
            const SizedBox(width: 8),
            const Expanded(child: SizedBox.shrink()),
          ],
        ),
      ],
    );
  }

  Widget _statCard(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
    Color? iconColor,
    bool smallValue = false,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: iconColor ?? Theme.of(context).colorScheme.primary,
              size: 22,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: smallValue
                  ? Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold)
                  : Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  // ── Recent Workouts ─────────────────────────────────────────────────────────

  Widget _buildRecentWorkouts(BuildContext context) {
    final recent = _allWorkouts.take(5).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Workouts',
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        if (recent.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Column(
                children: [
                  Icon(
                    Icons.fitness_center_outlined,
                    size: 48,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No workouts yet.\nStart logging to see your progress!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          )
        else
          ...recent.map((w) => _workoutTile(context, w)),
      ],
    );
  }

  Widget _workoutTile(BuildContext context, WorkoutModel w) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: () => _showWorkoutDetail(context, w),
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Icon(
            Icons.fitness_center,
            color: Theme.of(context).colorScheme.primary,
            size: 20,
          ),
        ),
        title: Text(
          _formatDate(w.date),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${w.durationMinutes} min · ${w.caloriesBurned.round()} kcal'
          ' · ${w.exercises.length} exercise${w.exercises.length == 1 ? '' : 's'}',
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }

  void _showWorkoutDetail(BuildContext context, WorkoutModel w) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.55,
        maxChildSize: 0.92,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              _formatDate(w.date),
              style: Theme.of(ctx)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _detailChip(ctx, Icons.timer_outlined, '${w.durationMinutes} min'),
                _detailChip(
                  ctx,
                  Icons.local_fire_department_outlined,
                  '${w.caloriesBurned.round()} kcal',
                ),
                _detailChip(
                  ctx,
                  Icons.format_list_numbered,
                  '${w.exercises.length} exercise${w.exercises.length == 1 ? '' : 's'}',
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Exercises',
              style: Theme.of(ctx)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const Divider(height: 16),
            ...w.exercises.map(
              (e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 20,
                      color: Theme.of(ctx).colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${e.sets} sets × ${e.reps} reps'
                            '${e.muscleGroups.isNotEmpty ? ' · ${e.muscleGroups.join(', ')}' : ''}',
                            style: Theme.of(ctx).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailChip(BuildContext context, IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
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
