import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../constants/exercise_data.dart';
import '../../models/exercise_log_model.dart';
import '../../models/exercise_model.dart';
import '../../models/workout_model.dart';
import '../../services/auth_service.dart';
import '../../services/calorie_service.dart';
import '../../services/firestore_service.dart';

// ---------------------------------------------------------------------------
// Data helpers
// ---------------------------------------------------------------------------

class _Category {
  final String key;
  final String label;
  final IconData icon;
  const _Category(this.key, this.label, this.icon);
}

const _categories = [
  _Category('strength', 'Strength', Icons.fitness_center),
  _Category('cardio', 'Cardio', Icons.directions_run),
  _Category('hiit', 'HIIT', Icons.bolt),
  _Category('yoga', 'Yoga', Icons.self_improvement),
  _Category('flexibility', 'Flexibility', Icons.accessibility_new),
];

class _AddedExercise {
  final ExerciseModel exercise;
  int sets;
  int reps; // treated as "duration (min)" for cardio

  _AddedExercise({required this.exercise}) : sets = 3, reps = 10;
}

// ---------------------------------------------------------------------------
// Screen
// ---------------------------------------------------------------------------

class LogWorkoutScreen extends StatefulWidget {
  const LogWorkoutScreen({super.key});

  @override
  State<LogWorkoutScreen> createState() => _LogWorkoutScreenState();
}

class _LogWorkoutScreenState extends State<LogWorkoutScreen> {
  final _firestoreService = FirestoreService();
  final _calorieService = CalorieService();
  final _authService = AuthService();

  int _step = 0;
  String _selectedCategory = '';
  List<ExerciseModel> _allExercises = [];
  List<ExerciseModel> _filteredExercises = [];
  final List<_AddedExercise> _added = [];
  final _searchCtrl = TextEditingController();
  int _durationMinutes = 30;
  bool _loading = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Step 1 → Step 2: load exercises
  // ---------------------------------------------------------------------------

  void _selectCategory(String key) {
    HapticFeedback.lightImpact();
    final filtered = kExercises
        .where((e) => e.category.toLowerCase() == key.toLowerCase())
        .toList();
    setState(() {
      _selectedCategory = key;
      _allExercises = filtered;
      _filteredExercises = filtered;
      _step = 1;
    });
  }

  void _filterExercises(String query) {
    final q = query.toLowerCase();
    setState(() {
      _filteredExercises = _allExercises
          .where((e) => e.name.toLowerCase().contains(q))
          .toList();
    });
  }

  void _toggleExercise(ExerciseModel exercise) {
    setState(() {
      final idx = _added.indexWhere((a) => a.exercise.id == exercise.id);
      if (idx >= 0) {
        _added.removeAt(idx);
      } else {
        _added.add(_AddedExercise(exercise: exercise));
      }
    });
  }

  bool _isAdded(ExerciseModel e) =>
      _added.any((a) => a.exercise.id == e.id);

  // ---------------------------------------------------------------------------
  // Step 3: save
  // ---------------------------------------------------------------------------

  Set<String> get _allMuscleGroups =>
      _added.expand((a) => a.exercise.muscleGroups).toSet();

  double get _estimatedCalories {
    const defaultWeightKg = 70.0;
    return _calorieService.estimateCalories(
        _selectedCategory, _durationMinutes, defaultWeightKg);
  }

  Future<void> _saveWorkout() async {
    if (_added.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add at least one exercise before saving.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    HapticFeedback.lightImpact();
    final user = _authService.getCurrentUser();
    if (user == null) return;
    setState(() => _loading = true);

    final uid = user.uid;
    final id = '${uid}_${DateTime.now().millisecondsSinceEpoch}';
    final exercises = _added
        .map((a) => ExerciseLog(
              exerciseId: a.exercise.id,
              name: a.exercise.name,
              sets: a.sets,
              reps: a.reps,
              muscleGroups: a.exercise.muscleGroups,
            ))
        .toList();

    final workout = WorkoutModel(
      id: id,
      userId: uid,
      date: DateTime.now(),
      durationMinutes: _durationMinutes,
      caloriesBurned: _estimatedCalories,
      exercises: exercises,
    );

    await _firestoreService.logWorkout(workout);
    await _firestoreService.updateStreak(uid);

    setState(() => _loading = false);
    if (!mounted) return;
    await _showCongratulatoryDialog();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Workout saved! Keep it up 🔥'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _showCongratulatoryDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events_rounded,
                size: 64, color: Color(0xFFFFC107)),
            const SizedBox(height: 12),
            Text('Workout Saved!',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              'Great work! You burned ~${_estimatedCalories.toStringAsFixed(0)} kcal in $_durationMinutes min.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text('Keep the streak going! 🔥',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: Colors.orange)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Back to Home'),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(['Choose Category', 'Add Exercises', 'Summary'][_step]),
        leading: _step > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => setState(() => _step -= 1),
              )
            : null,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(value: (_step + 1) / 3),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : [_buildStep1, _buildStep2, _buildStep3][_step](),
    );
  }

  // ---------------------------------------------------------------------------
  // Step 1 – category selection
  // ---------------------------------------------------------------------------

  Widget _buildStep1() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('What are you working on today?',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.2),
              itemCount: _categories.length,
              itemBuilder: (_, i) {
                final cat = _categories[i];
                return _CategoryCard(
                  category: cat,
                  selected: _selectedCategory == cat.key,
                  onTap: () => _selectCategory(cat.key),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Step 2 – exercise picker
  // ---------------------------------------------------------------------------

  Widget _buildStep2() {
    final isCardio = _selectedCategory == 'cardio';
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: TextField(
            controller: _searchCtrl,
            onChanged: _filterExercises,
            decoration: InputDecoration(
              hintText: 'Search exercises…',
              prefixIcon: const Icon(Icons.search),
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
          ),
        ),
        if (_added.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Row(
              children: [
                const Icon(Icons.check_circle, size: 16, color: Colors.green),
                const SizedBox(width: 6),
                Text('${_added.length} exercise(s) added',
                    style: const TextStyle(
                        color: Colors.green, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        Expanded(
          child: _filteredExercises.isEmpty
              ? const Center(child: Text('No exercises found for this category.'))
              : ListView.builder(
                  padding: EdgeInsets.fromLTRB(
                      16, 10, 16, _added.isNotEmpty ? 8 : 16),
                  itemCount: _filteredExercises.length,
                  itemBuilder: (_, i) {
                    final ex = _filteredExercises[i];
                    final added = _isAdded(ex);
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        onTap: () => _toggleExercise(ex),
                        title: Text(ex.name,
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(ex.muscleGroups.join(', '),
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _DifficultyBadge(difficulty: ex.difficulty),
                            const SizedBox(width: 8),
                            Icon(
                              added
                                  ? Icons.remove_circle
                                  : Icons.add_circle_outline,
                              color: added ? Colors.red : Colors.green,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        if (_added.isNotEmpty)
          SafeArea(
            top: false,
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Divider(height: 1),
                    const SizedBox(height: 8),
                    ..._added.map((a) => _ExerciseInputRow(
                          addedExercise: a,
                          isCardio: isCardio,
                          onChanged: () => setState(() {}),
                        )),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        setState(() => _step = 2);
                      },
                      child: const Text('Continue to Summary'),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Step 3 – summary
  // ---------------------------------------------------------------------------

  Widget _buildStep3() {
    final muscles = _allMuscleGroups.toList()..sort();
    final isCardio = _selectedCategory == 'cardio';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Duration editor
          _SectionHeader('Duration'),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.timer_outlined),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('$_durationMinutes minutes',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: _durationMinutes > 5
                        ? () => setState(() => _durationMinutes -= 5)
                        : null,
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () => setState(() => _durationMinutes += 5),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Calories estimate
          _SectionHeader('Estimated Calories'),
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.local_fire_department,
                      color: Colors.deepOrange, size: 32),
                  const SizedBox(width: 12),
                  Text(
                    '${_estimatedCalories.toStringAsFixed(0)} kcal',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onPrimaryContainer),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Exercises logged
          _SectionHeader('Exercises (${_added.length})'),
          ..._added.map((a) => Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  title: Text(a.exercise.name,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(isCardio
                      ? '${a.reps} min duration'
                      : '${a.sets} sets × ${a.reps} reps'),
                  trailing: _DifficultyBadge(difficulty: a.exercise.difficulty),
                ),
              )),
          const SizedBox(height: 16),

          // Muscle groups
          if (muscles.isNotEmpty) ...[
            _SectionHeader('Muscle Groups Hit'),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: muscles
                  .map((m) => Chip(
                        label: Text(m,
                            style: const TextStyle(fontSize: 12)),
                        backgroundColor:
                            Theme.of(context).colorScheme.secondaryContainer,
                      ))
                  .toList(),
            ),
            const SizedBox(height: 24),
          ],

          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: _added.isEmpty ? null : _saveWorkout,
              icon: const Icon(Icons.save_alt_rounded),
              label: const Text('Save Workout',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Reusable sub-widgets
// ---------------------------------------------------------------------------

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title,
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final _Category category;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: selected ? scheme.primary : scheme.surfaceContainerHighest,
          border: Border.all(
            color: selected ? scheme.primary : Colors.transparent,
            width: 2,
          ),
          boxShadow: selected
              ? [BoxShadow(color: scheme.primary.withValues(alpha:0.35), blurRadius: 10)]
              : [],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(category.icon,
                size: 38,
                color: selected ? scheme.onPrimary : scheme.onSurfaceVariant),
            const SizedBox(height: 8),
            Text(category.label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color:
                      selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                )),
          ],
        ),
      ),
    );
  }
}

class _DifficultyBadge extends StatelessWidget {
  final String difficulty;
  const _DifficultyBadge({required this.difficulty});

  @override
  Widget build(BuildContext context) {
    final d = difficulty.toLowerCase();
    final color = d == 'beginner'
        ? Colors.green
        : d == 'intermediate'
            ? Colors.orange
            : Colors.red;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha:0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(difficulty,
          style: TextStyle(
              fontSize: 10, color: color, fontWeight: FontWeight.w600)),
    );
  }
}

class _ExerciseInputRow extends StatefulWidget {
  final _AddedExercise addedExercise;
  final bool isCardio;
  final VoidCallback onChanged;

  const _ExerciseInputRow({
    required this.addedExercise,
    required this.isCardio,
    required this.onChanged,
  });

  @override
  State<_ExerciseInputRow> createState() => _ExerciseInputRowState();
}

class _ExerciseInputRowState extends State<_ExerciseInputRow> {
  late final TextEditingController _primaryCtrl;
  late final TextEditingController _secondaryCtrl;

  @override
  void initState() {
    super.initState();
    _primaryCtrl = TextEditingController(
        text: widget.addedExercise.sets.toString());
    _secondaryCtrl = TextEditingController(
        text: widget.addedExercise.reps.toString());
  }

  @override
  void dispose() {
    _primaryCtrl.dispose();
    _secondaryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.addedExercise;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(a.exercise.name,
                style: const TextStyle(fontWeight: FontWeight.w500),
                overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: 8),
          if (!widget.isCardio) ...[
            _NumField(
              controller: _primaryCtrl,
              label: 'Sets',
              onChanged: (v) {
                a.sets = int.tryParse(v) ?? a.sets;
                widget.onChanged();
              },
            ),
            const SizedBox(width: 8),
          ],
          _NumField(
            controller: _secondaryCtrl,
            label: widget.isCardio ? 'Min' : 'Reps',
            onChanged: (v) {
              a.reps = int.tryParse(v) ?? a.reps;
              widget.onChanged();
            },
          ),
        ],
      ),
    );
  }
}

class _NumField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final ValueChanged<String> onChanged;

  const _NumField({
    required this.controller,
    required this.label,
    required this.onChanged,
  });

  @override
  State<_NumField> createState() => _NumFieldState();
}

class _NumFieldState extends State<_NumField> {
  String? _error;

  void _validate(String v) {
    final n = int.tryParse(v);
    setState(() {
      if (v.isEmpty) {
        _error = 'Required';
      } else if (n == null || n <= 0) {
        _error = '> 0';
      } else {
        _error = null;
      }
    });
    widget.onChanged(v);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 62,
      child: TextField(
        controller: widget.controller,
        onChanged: _validate,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          labelText: widget.label,
          errorText: _error,
          errorMaxLines: 1,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
          isDense: true,
        ),
      ),
    );
  }
}
