class SleepTip {
  final String id;
  final String title;
  final String description;
  final String category;
  final String routineStep;

  const SleepTip({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    this.routineStep = '',
  });
}

class AppTips {
  AppTips._();

  static const List<SleepTip> dailyTips = [
    SleepTip(
      id: 't1',
      title: 'Keep a Steady Bedtime',
      description:
          'Go to bed and wake up at the same time every day—even on weekends. A steady rhythm helps your body feel sleepy naturally.',
      category: 'Schedule',
    ),
    SleepTip(
      id: 't2',
      title: 'Avoid Coffee After 2 PM',
      description:
          'Caffeine can stay in your body for 6 to 8 hours. Switching to warm herbal tea or water in the afternoon makes falling asleep easier.',
      category: 'Habits',
    ),
    SleepTip(
      id: 't3',
      title: 'Screen-Free Wind Down',
      description:
          'Bright phone and TV light slows down melatonin. Try setting your phone aside 45 minutes before bedtime and listen to calm audio or read.',
      category: 'Environment',
    ),
    SleepTip(
      id: 't4',
      title: 'Keep Naps Short and Early',
      description:
          'A short 20 to 30 minute nap before 3 PM refreshes your energy without making it harder to sleep deeply at night.',
      category: 'Habits',
    ),
    SleepTip(
      id: 't5',
      title: 'Morning Sunlight Helps Tonight',
      description:
          'Spending 15 to 20 minutes in gentle morning light signals your brain clock to release sleep hormones later that evening.',
      category: 'Schedule',
    ),
    SleepTip(
      id: 't6',
      title: 'Cool, Quiet, Dark Room',
      description:
          'Slightly cool bedrooms with soft curtains and minimal noise reduce night wakings and help seniors reach deeper rest.',
      category: 'Environment',
    ),
    SleepTip(
      id: 't7',
      title: 'Gentle Evening Stretching',
      description:
          'Light stretching or slow chair yoga relaxes stiff joints and eases muscle tension before you get into bed.',
      category: 'Relaxation',
    ),
    SleepTip(
      id: 't8',
      title: 'Try 4-4-6 Breathing',
      description:
          'Breathe in gently for 4 seconds, pause for 4 seconds, and breathe out slowly for 6 seconds. Repeat 5 times to calm your mind.',
      category: 'Relaxation',
    ),
    SleepTip(
      id: 't9',
      title: 'Evening Light Walk',
      description:
          'A comfortable 15-minute walk earlier in the day supports better sleep quality and reduces restlessness at night.',
      category: 'Activity',
    ),
    SleepTip(
      id: 't10',
      title: 'Mind Late Fluids',
      description:
          'Stay hydrated throughout the day, and taper down large drinks 2 hours before bed to reduce night bathroom trips.',
      category: 'Health',
    ),
  ];

  static const List<SleepTip> bedtimeRoutine = [
    SleepTip(
      id: 'r1',
      title: 'Dim the house lights',
      description: 'Lower bright overhead lights 1 hour before sleep.',
      category: 'Routine',
      routineStep: '9:00 PM',
    ),
    SleepTip(
      id: 'r2',
      title: 'Put away phone & bright screens',
      description: 'Charge your phone outside arm’s reach of the bed.',
      category: 'Routine',
      routineStep: '9:15 PM',
    ),
    SleepTip(
      id: 'r3',
      title: 'Warm sip or light stretch',
      description: 'Enjoy caffeine-free herbal tea and relax your shoulders.',
      category: 'Routine',
      routineStep: '9:30 PM',
    ),
    SleepTip(
      id: 'r4',
      title: 'Check bedroom comfort',
      description: 'Make sure room temperature, pillows, and night-light are safe.',
      category: 'Routine',
      routineStep: '9:45 PM',
    ),
    SleepTip(
      id: 'r5',
      title: 'Slow breathing in bed',
      description: 'Take 5 slow deep breaths and let go of tomorrow’s tasks.',
      category: 'Routine',
      routineStep: '10:00 PM',
    ),
  ];

  static SleepTip getTipForToday([DateTime? now]) {
    final day = now ?? DateTime.now();
    final index = day.difference(DateTime(day.year, 1, 1)).inDays % dailyTips.length;
    return dailyTips[index.abs()];
  }
}
