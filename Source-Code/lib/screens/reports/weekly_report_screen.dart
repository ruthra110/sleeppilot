import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/sleep_utils.dart';
import '../../providers/app_state.dart';
import '../../widgets/senior_button.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/voice_read_button.dart';
import '../insights/sleep_insights_screen.dart';

class WeeklyReportScreen extends StatelessWidget {
  const WeeklyReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final records = state.lastSevenDaysSleep;
    final habits = state.habitRecords.take(7).toList();
    final theme = Theme.of(context);
    final targetHours = state.currentUser?.targetHours ?? 8.0;

    final avgHours = state.weeklyAverageHours;
    final avgQuality = records.isEmpty
        ? 0.0
        : records.fold<int>(0, (s, r) => s + r.quality) / records.length;
    final totalWakings = records.fold<int>(0, (s, r) => s + r.nightWakings);
    final avgCoffee = habits.isEmpty
        ? 0.0
        : habits.fold<int>(0, (s, h) => s + h.coffeeCups) / habits.length;
    final avgExercise = habits.isEmpty
        ? 0.0
        : habits.fold<int>(0, (s, h) => s + h.exerciseMinutes) / habits.length;

    final voiceSummary = records.isEmpty
        ? 'No sleep records yet for your weekly report.'
        : 'Your weekly sleep report across ${records.length} nights. '
            'Average duration is ${avgHours.toStringAsFixed(1)} hours. '
            'Average quality is ${avgQuality.toStringAsFixed(1)} out of 5. '
            'Total night wakings: $totalWakings.';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly Report'),
        actions: [
          VoiceReadButton(
            textToRead: voiceSummary,
            tooltip: 'Read weekly report aloud',
          ),
        ],
      ),
      body: records.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.bar_chart_rounded,
                      size: 72,
                      color: theme.colorScheme.primary.withValues(alpha: 0.6),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No Chart Data Yet',
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Log sleep nights or load 7 days of sample data to preview your charts.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 22),
                    SeniorButton(
                      label: 'Load 7-Day Sample Data',
                      icon: Icons.auto_graph_rounded,
                      isLoading: state.isBusy,
                      onPressed: () async {
                        await state.loadSampleData();
                      },
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Summary Stats Row
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.25,
                  children: [
                    StatCard(
                      title: 'Avg Duration',
                      value: '${avgHours.toStringAsFixed(1)}h',
                      subtitle: 'Goal: ${targetHours.toStringAsFixed(1)}h',
                      icon: Icons.bedtime_rounded,
                      accentColor: AppColors.primaryBlue,
                    ),
                    StatCard(
                      title: 'Avg Quality',
                      value: '${avgQuality.toStringAsFixed(1)}/5',
                      subtitle: SleepUtils.qualityLabel(avgQuality.round()),
                      icon: Icons.star_rounded,
                      accentColor: AppColors.primaryPurple,
                    ),
                    StatCard(
                      title: 'Night Wakings',
                      value: '$totalWakings',
                      subtitle: 'Last ${records.length} nights',
                      icon: Icons.nights_stay_rounded,
                      accentColor: AppColors.warning,
                    ),
                    StatCard(
                      title: 'Avg Exercise',
                      value: '${avgExercise.round()}m',
                      subtitle: 'Coffee: ${avgCoffee.toStringAsFixed(1)} cups',
                      icon: Icons.directions_walk_rounded,
                      accentColor: AppColors.success,
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // 7-Day Sleep Duration Bar Chart
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '7-Day Sleep Duration (Hours)',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Dashed line shows your ${targetHours.toStringAsFixed(1)}h goal',
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 230,
                          child: BarChart(
                            BarChartData(
                              alignment: BarChartAlignment.spaceAround,
                              maxY: 11,
                              gridData: FlGridData(
                                show: true,
                                horizontalInterval: 2,
                                drawVerticalLine: false,
                              ),
                              extraLinesData: ExtraLinesData(
                                horizontalLines: [
                                  HorizontalLine(
                                    y: targetHours,
                                    color: AppColors.success,
                                    strokeWidth: 2,
                                    dashArray: [6, 4],
                                  ),
                                ],
                              ),
                              borderData: FlBorderData(show: false),
                              titlesData: FlTitlesData(
                                topTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                rightTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    interval: 2,
                                    reservedSize: 32,
                                    getTitlesWidget: (value, meta) => Text(
                                      '${value.toInt()}h',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 30,
                                    getTitlesWidget: (value, meta) {
                                      final idx = value.toInt();
                                      if (idx < 0 || idx >= records.length) {
                                        return const SizedBox.shrink();
                                      }
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Text(
                                          SleepUtils.formatShortDay(
                                            records[idx].date,
                                          ),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              barGroups: List.generate(records.length, (i) {
                                final h = records[i].durationHours;
                                return BarChartGroupData(
                                  x: i,
                                  barRods: [
                                    BarChartRodData(
                                      toY: h.clamp(0, 11),
                                      width: 22,
                                      borderRadius: BorderRadius.circular(8),
                                      color: h >= targetHours - 0.5
                                          ? AppColors.primaryBlue
                                          : AppColors.primaryPurple,
                                    ),
                                  ],
                                );
                              }),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Sleep Quality Line Chart
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sleep Quality Trend (1–5)',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          height: 200,
                          child: LineChart(
                            LineChartData(
                              minY: 0,
                              maxY: 5.5,
                              gridData: FlGridData(
                                show: true,
                                horizontalInterval: 1,
                                drawVerticalLine: false,
                              ),
                              borderData: FlBorderData(show: false),
                              titlesData: FlTitlesData(
                                topTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                rightTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    interval: 1,
                                    reservedSize: 28,
                                    getTitlesWidget: (value, meta) {
                                      if (value < 1 || value > 5) {
                                        return const SizedBox.shrink();
                                      }
                                      return Text(
                                        '${value.toInt()}',
                                        style: const TextStyle(fontSize: 12),
                                      );
                                    },
                                  ),
                                ),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    interval: 1,
                                    reservedSize: 30,
                                    getTitlesWidget: (value, meta) {
                                      final idx = value.toInt();
                                      if (idx < 0 || idx >= records.length) {
                                        return const SizedBox.shrink();
                                      }
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Text(
                                          SleepUtils.formatShortDay(
                                            records[idx].date,
                                          ),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              lineBarsData: [
                                LineChartBarData(
                                  spots: List.generate(
                                    records.length,
                                    (i) => FlSpot(
                                      i.toDouble(),
                                      records[i].quality.toDouble(),
                                    ),
                                  ),
                                  isCurved: true,
                                  barWidth: 4,
                                  color: AppColors.primaryPurple,
                                  dotData: const FlDotData(show: true),
                                  belowBarData: BarAreaData(
                                    show: true,
                                    color: AppColors.primaryPurple
                                        .withValues(alpha: 0.14),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SeniorButton(
                  label: 'View Personalized Sleep Insights',
                  icon: Icons.insights_rounded,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const SleepInsightsScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
    );
  }
}
