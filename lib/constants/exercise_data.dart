import '../models/exercise_model.dart';

const List<ExerciseModel> kExercises = [
  // ── STRENGTH ───────────────────────────────────────────────────────────────
  ExerciseModel(
    id: 'ex_001',
    name: 'Barbell Bench Press',
    muscleGroups: ['chest', 'triceps', 'shoulders'],
    difficulty: 'intermediate',
    instructions:
        '1. Lie flat on a bench with your eyes under the bar.\n'
        '2. Grip the bar slightly wider than shoulder-width, thumbs wrapped around.\n'
        '3. Unrack the bar and hold it directly over your chest.\n'
        '4. Lower the bar to your lower chest in a controlled arc.\n'
        '5. Press back up explosively until arms are fully extended.',
    tips: 'Keep your shoulder blades pinched together and feet flat on the floor.',
    category: 'strength',
  ),
  ExerciseModel(
    id: 'ex_002',
    name: 'Push-Up',
    muscleGroups: ['chest', 'triceps', 'core'],
    difficulty: 'beginner',
    instructions:
        '1. Place hands slightly wider than shoulder-width on the floor.\n'
        '2. Extend legs behind you into a high plank.\n'
        '3. Brace your core and squeeze your glutes.\n'
        '4. Lower your chest to just above the floor.\n'
        '5. Push the floor away to return to the starting position.',
    tips: 'Think about trying to "spread the floor apart" with your hands.',
    category: 'strength',
  ),
  ExerciseModel(
    id: 'ex_003',
    name: 'Pull-Up',
    muscleGroups: ['back', 'biceps'],
    difficulty: 'intermediate',
    instructions:
        '1. Hang from a bar with an overhand grip, hands slightly wider than shoulders.\n'
        '2. Depress and retract your shoulder blades before pulling.\n'
        '3. Drive elbows down toward your hips to bring your chin over the bar.\n'
        '4. Lower yourself fully until arms are straight.',
    tips: 'Initiate every rep by "putting your shoulder blades in your back pockets."',
    category: 'strength',
  ),
  ExerciseModel(
    id: 'ex_004',
    name: 'Barbell Back Squat',
    muscleGroups: ['quads', 'glutes', 'hamstrings', 'core'],
    difficulty: 'intermediate',
    instructions:
        '1. Set a barbell on a squat rack at upper-chest height.\n'
        '2. Step under the bar and rest it on your upper traps.\n'
        '3. Unrack, step back, and set feet shoulder-width.\n'
        '4. Break at hips and knees simultaneously, squatting until thighs are parallel.\n'
        '5. Drive through the whole foot to stand.',
    tips: 'Think "knees out, chest up" on every rep.',
    category: 'strength',
  ),
  ExerciseModel(
    id: 'ex_005',
    name: 'Deadlift',
    muscleGroups: ['back', 'glutes', 'hamstrings', 'core'],
    difficulty: 'advanced',
    instructions:
        '1. Stand with feet hip-width, bar over mid-foot.\n'
        '2. Hinge down, grip just outside your legs.\n'
        '3. Take a big breath, brace your core, and push the floor away.\n'
        '4. Keep the bar in contact with your legs as you rise to full lockout.\n'
        '5. Hinge back and lower the bar with control.',
    tips: '"Take the slack out of the bar" before pulling to pre-load the posterior chain.',
    category: 'strength',
  ),
  ExerciseModel(
    id: 'ex_006',
    name: 'Overhead Press',
    muscleGroups: ['shoulders', 'triceps', 'core'],
    difficulty: 'intermediate',
    instructions:
        '1. Hold a barbell at shoulder height, just outside shoulder-width.\n'
        '2. Brace the core, tuck the chin, and press the bar straight up.\n'
        '3. As the bar passes your forehead, push your head through.\n'
        '4. Lock out overhead with biceps by ears.\n'
        '5. Lower the bar back to shoulder height and repeat.',
    tips: 'Squeeze your glutes hard at the top to protect the lower back.',
    category: 'strength',
  ),
  ExerciseModel(
    id: 'ex_007',
    name: 'Bent-Over Row',
    muscleGroups: ['back', 'biceps', 'core'],
    difficulty: 'intermediate',
    instructions:
        '1. Stand with feet hip-width apart, barbell over mid-foot.\n'
        '2. Hinge at the hips until your torso is roughly parallel to the floor.\n'
        '3. Grip the bar slightly wider than shoulder-width.\n'
        '4. Pull the bar into your lower ribcage, leading with the elbows.\n'
        '5. Lower the bar under control and repeat.',
    tips: 'Keep your spine neutral throughout the movement.',
    category: 'strength',
  ),
  ExerciseModel(
    id: 'ex_008',
    name: 'Dumbbell Lateral Raise',
    muscleGroups: ['shoulders'],
    difficulty: 'beginner',
    instructions:
        '1. Stand with a dumbbell in each hand at your sides.\n'
        '2. With a slight bend in the elbows, raise arms out to the sides.\n'
        '3. Stop when arms are parallel to the floor.\n'
        '4. Lower slowly over 3 seconds.',
    tips: 'Lead with the pinky finger to maximize medial delt recruitment.',
    category: 'strength',
  ),
  ExerciseModel(
    id: 'ex_009',
    name: 'Barbell Bicep Curl',
    muscleGroups: ['biceps'],
    difficulty: 'beginner',
    instructions:
        '1. Stand with feet shoulder-width, holding a barbell with an underhand grip.\n'
        '2. Keep elbows pinned at your sides throughout.\n'
        '3. Curl the bar toward your shoulders by contracting the biceps.\n'
        '4. Squeeze at the top for one second.\n'
        '5. Lower in 3 seconds back to the start.',
    tips: 'Control the eccentric (lowering) phase for maximum hypertrophy.',
    category: 'strength',
  ),
  ExerciseModel(
    id: 'ex_010',
    name: 'Tricep Pushdown',
    muscleGroups: ['triceps'],
    difficulty: 'beginner',
    instructions:
        '1. Attach a straight bar or rope to a high cable pulley.\n'
        '2. Stand facing the cable, elbows at 90 degrees and tucked to your sides.\n'
        '3. Push the bar down until arms are fully extended.\n'
        '4. Hold for one second, then let the cable pull your hands back up slowly.',
    tips: 'Lean forward very slightly from the hips to load heavier safely.',
    category: 'strength',
  ),
  ExerciseModel(
    id: 'ex_011',
    name: 'Hip Thrust',
    muscleGroups: ['glutes', 'hamstrings'],
    difficulty: 'intermediate',
    instructions:
        '1. Sit on the floor with your upper back against a bench, barbell over your hips.\n'
        '2. Feet flat on the floor, hip-width apart.\n'
        '3. Drive through heels to push hips up until your body forms a straight line.\n'
        '4. Squeeze glutes hard at the top for 1–2 seconds.\n'
        '5. Lower hips close to the floor and repeat.',
    tips: 'Tuck your chin — eyes forward, not up.',
    category: 'strength',
  ),
  ExerciseModel(
    id: 'ex_012',
    name: 'Plank',
    muscleGroups: ['core'],
    difficulty: 'beginner',
    instructions:
        '1. Place forearms on the floor, elbows directly below shoulders.\n'
        '2. Extend legs behind you, toes on the floor.\n'
        '3. Squeeze glutes, quads, and abs simultaneously.\n'
        '4. Keep your body in a straight line from head to heels.\n'
        '5. Hold the position for the target duration.',
    tips: 'Breathe through your nose in short sips to maintain intra-abdominal pressure.',
    category: 'strength',
  ),

  // ── CARDIO ─────────────────────────────────────────────────────────────────
  ExerciseModel(
    id: 'ex_c01',
    name: 'Treadmill Run',
    muscleGroups: ['quads', 'hamstrings', 'calves', 'core'],
    difficulty: 'beginner',
    instructions:
        '1. Set the treadmill to your desired speed and incline.\n'
        '2. Start with a 2-minute walk warm-up.\n'
        '3. Increase speed to your running pace.\n'
        '4. Maintain an upright posture and relaxed arms.\n'
        '5. Cool down with a 2-minute walk.',
    tips: 'Land mid-foot, not heel-first, to reduce joint stress.',
    category: 'cardio',
  ),
  ExerciseModel(
    id: 'ex_c02',
    name: 'Cycling',
    muscleGroups: ['quads', 'hamstrings', 'glutes', 'calves'],
    difficulty: 'beginner',
    instructions:
        '1. Adjust the seat so your leg has a slight bend at the bottom of the pedal stroke.\n'
        '2. Set resistance to a comfortable level.\n'
        '3. Pedal at a steady cadence (80–100 RPM is typical).\n'
        '4. Keep your upper body relaxed.',
    tips: 'Higher cadence with lower resistance is easier on the knees than grinding a heavy gear.',
    category: 'cardio',
  ),
  ExerciseModel(
    id: 'ex_c03',
    name: 'Jump Rope',
    muscleGroups: ['calves', 'shoulders', 'core'],
    difficulty: 'intermediate',
    instructions:
        '1. Hold the handles lightly with elbows close to your sides.\n'
        '2. Spin the rope with your wrists, not your arms.\n'
        '3. Jump just high enough to clear the rope (1–2 inches).\n'
        '4. Land softly on the balls of your feet.',
    tips: 'Small jumps and wrist rotation — big arm swings waste energy.',
    category: 'cardio',
  ),
  ExerciseModel(
    id: 'ex_c04',
    name: 'Rowing Machine',
    muscleGroups: ['back', 'core', 'quads', 'hamstrings'],
    difficulty: 'intermediate',
    instructions:
        '1. Sit on the seat with feet strapped into the footrests.\n'
        '2. The stroke: legs → back → arms (drive), then arms → back → legs (recovery).\n'
        '3. Push through the footrests explosively with your legs first.\n'
        '4. Lean back slightly at the finish and pull the handle to your lower chest.',
    tips: '60% of the power comes from your legs — do not row with just your arms.',
    category: 'cardio',
  ),
  ExerciseModel(
    id: 'ex_c05',
    name: 'Stair Climber',
    muscleGroups: ['glutes', 'quads', 'calves'],
    difficulty: 'beginner',
    instructions:
        '1. Step onto the machine and set a comfortable speed.\n'
        '2. Keep your back straight and lightly hold the rails for balance only.\n'
        '3. Take full steps, pressing through the whole foot.\n'
        '4. Avoid leaning heavily on the handrails.',
    tips: 'Leaning on the rails reduces calorie burn significantly — use them only for balance.',
    category: 'cardio',
  ),

  // ── HIIT ───────────────────────────────────────────────────────────────────
  ExerciseModel(
    id: 'ex_h01',
    name: 'Burpees',
    muscleGroups: ['full body', 'core', 'chest'],
    difficulty: 'intermediate',
    instructions:
        '1. Stand with feet shoulder-width apart.\n'
        '2. Drop into a squat, place hands on the floor.\n'
        '3. Jump feet back into a push-up position.\n'
        '4. Perform a push-up (optional).\n'
        '5. Jump feet forward, then explosively jump up with arms overhead.',
    tips: 'Move fast but keep your core tight throughout to protect your lower back.',
    category: 'hiit',
  ),
  ExerciseModel(
    id: 'ex_h02',
    name: 'Box Jumps',
    muscleGroups: ['quads', 'glutes', 'calves'],
    difficulty: 'intermediate',
    instructions:
        '1. Stand in front of a sturdy box or platform.\n'
        '2. Bend your knees slightly and swing your arms back.\n'
        '3. Explosively jump onto the box, landing softly with knees slightly bent.\n'
        '4. Stand up fully on the box.\n'
        '5. Step or jump back down carefully.',
    tips: 'Always step down rather than jumping down to reduce knee impact.',
    category: 'hiit',
  ),
  ExerciseModel(
    id: 'ex_h03',
    name: 'Mountain Climbers',
    muscleGroups: ['core', 'shoulders', 'quads'],
    difficulty: 'beginner',
    instructions:
        '1. Start in a high plank position.\n'
        '2. Drive your right knee toward your chest.\n'
        '3. Quickly switch legs — left knee in, right leg back.\n'
        '4. Continue alternating as fast as possible while keeping hips level.',
    tips: 'Keep your hips down — they should not rise as you speed up.',
    category: 'hiit',
  ),
  ExerciseModel(
    id: 'ex_h04',
    name: 'Kettlebell Swings',
    muscleGroups: ['glutes', 'hamstrings', 'core', 'shoulders'],
    difficulty: 'intermediate',
    instructions:
        '1. Stand with feet slightly wider than hip-width, kettlebell between feet.\n'
        '2. Hinge at the hips, grab the handle with both hands.\n'
        '3. Hike the kettlebell back between your legs.\n'
        '4. Drive hips forward explosively to swing the bell to chest height.\n'
        '5. Let it swing back and repeat.',
    tips: 'This is a hip hinge, not a squat — the power comes from the glutes, not the arms.',
    category: 'hiit',
  ),
  ExerciseModel(
    id: 'ex_h05',
    name: 'Jump Squats',
    muscleGroups: ['quads', 'glutes', 'calves'],
    difficulty: 'intermediate',
    instructions:
        '1. Stand with feet shoulder-width apart.\n'
        '2. Lower into a squat.\n'
        '3. Explode upward as high as you can.\n'
        '4. Land softly, immediately lowering back into the squat.\n'
        '5. Repeat without pausing.',
    tips: 'Land with a soft knee to absorb impact and protect your joints.',
    category: 'hiit',
  ),

  // ── YOGA ───────────────────────────────────────────────────────────────────
  ExerciseModel(
    id: 'ex_y01',
    name: 'Downward Dog',
    muscleGroups: ['hamstrings', 'calves', 'shoulders', 'core'],
    difficulty: 'beginner',
    instructions:
        '1. Start on hands and knees.\n'
        '2. Tuck toes and lift hips toward the ceiling.\n'
        '3. Straighten legs as much as comfortable.\n'
        '4. Press the floor away and lengthen your spine.\n'
        '5. Hold for 5 breaths.',
    tips: 'It is OK to bend your knees if your hamstrings are tight.',
    category: 'yoga',
  ),
  ExerciseModel(
    id: 'ex_y02',
    name: 'Warrior I',
    muscleGroups: ['quads', 'hip flexors', 'shoulders'],
    difficulty: 'beginner',
    instructions:
        '1. Stand and step one foot back into a wide stance.\n'
        '2. Turn the back foot out 45 degrees.\n'
        '3. Bend the front knee to 90 degrees.\n'
        '4. Raise arms overhead and gaze up.\n'
        '5. Hold for 5 breaths, then switch sides.',
    tips: 'Square your hips to the front as much as possible.',
    category: 'yoga',
  ),
  ExerciseModel(
    id: 'ex_y03',
    name: 'Child\'s Pose',
    muscleGroups: ['back', 'hips', 'shoulders'],
    difficulty: 'beginner',
    instructions:
        '1. Kneel on the floor and sit back on your heels.\n'
        '2. Fold forward, extending your arms in front of you.\n'
        '3. Rest your forehead on the mat.\n'
        '4. Breathe deeply and relax into the pose.\n'
        '5. Hold for 5–10 breaths.',
    tips: 'Widen your knees if it is hard to fold forward completely.',
    category: 'yoga',
  ),
  ExerciseModel(
    id: 'ex_y04',
    name: 'Tree Pose',
    muscleGroups: ['core', 'quads', 'glutes'],
    difficulty: 'beginner',
    instructions:
        '1. Stand on one foot.\n'
        '2. Place the sole of the other foot on your inner calf or thigh (not the knee).\n'
        '3. Bring hands to prayer position or raise them overhead.\n'
        '4. Fix your gaze on a still point for balance.\n'
        '5. Hold for 5 breaths, then switch.',
    tips: 'Never place the foot directly on the knee joint.',
    category: 'yoga',
  ),
  ExerciseModel(
    id: 'ex_y05',
    name: 'Sun Salutation',
    muscleGroups: ['full body'],
    difficulty: 'beginner',
    instructions:
        '1. Mountain pose — stand tall, hands at heart.\n'
        '2. Inhale, sweep arms up.\n'
        '3. Exhale, fold forward.\n'
        '4. Step back to plank, lower to floor.\n'
        '5. Upward dog, then downward dog. Step forward and rise back up.',
    tips: 'Let your breath guide the pace — one breath per movement.',
    category: 'yoga',
  ),

  // ── FLEXIBILITY ────────────────────────────────────────────────────────────
  ExerciseModel(
    id: 'ex_f01',
    name: 'Standing Quad Stretch',
    muscleGroups: ['quads', 'hip flexors'],
    difficulty: 'beginner',
    instructions:
        '1. Stand on one leg, holding a wall for balance if needed.\n'
        '2. Bend the other knee and hold your ankle behind you.\n'
        '3. Keep knees together and stand tall.\n'
        '4. Hold for 30 seconds, then switch.',
    tips: 'Do not pull the heel toward the glute — focus on keeping knees aligned.',
    category: 'flexibility',
  ),
  ExerciseModel(
    id: 'ex_f02',
    name: 'Seated Hamstring Stretch',
    muscleGroups: ['hamstrings', 'lower back'],
    difficulty: 'beginner',
    instructions:
        '1. Sit on the floor with legs extended straight.\n'
        '2. Hinge forward from the hips, reaching toward your feet.\n'
        '3. Keep your back flat — do not round.\n'
        '4. Hold for 30–60 seconds.',
    tips: 'Use a towel or strap around your feet to extend your reach without rounding.',
    category: 'flexibility',
  ),
  ExerciseModel(
    id: 'ex_f03',
    name: 'Pigeon Pose',
    muscleGroups: ['glutes', 'hip flexors', 'piriformis'],
    difficulty: 'intermediate',
    instructions:
        '1. From a plank, bring one knee forward and place it behind your wrist.\n'
        '2. Extend the opposite leg straight behind you.\n'
        '3. Lower your hips toward the floor.\n'
        '4. Fold forward over the front leg for a deeper stretch.\n'
        '5. Hold for 60 seconds, then switch.',
    tips: 'Place a folded blanket under the hip of your front leg if it does not reach the floor.',
    category: 'flexibility',
  ),
  ExerciseModel(
    id: 'ex_f04',
    name: 'Cat-Cow Stretch',
    muscleGroups: ['spine', 'core', 'back'],
    difficulty: 'beginner',
    instructions:
        '1. Start on hands and knees, wrists under shoulders, knees under hips.\n'
        '2. Inhale — drop your belly, lift your chest and tailbone (Cow).\n'
        '3. Exhale — round your spine toward the ceiling, tuck chin and tailbone (Cat).\n'
        '4. Continue flowing with your breath for 10 rounds.',
    tips: 'Move slowly and let your breath drive each transition.',
    category: 'flexibility',
  ),
  ExerciseModel(
    id: 'ex_f05',
    name: 'Hip Flexor Lunge Stretch',
    muscleGroups: ['hip flexors', 'quads'],
    difficulty: 'beginner',
    instructions:
        '1. Step one foot forward into a lunge, back knee on the floor.\n'
        '2. Shift your weight forward until you feel a stretch in the front of the back hip.\n'
        '3. Keep your torso upright.\n'
        '4. Hold for 30–60 seconds, then switch sides.',
    tips: 'Squeeze the glute of the back leg to deepen the hip flexor stretch.',
    category: 'flexibility',
  ),
];
