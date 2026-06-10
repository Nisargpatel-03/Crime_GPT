import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/theme.dart';
import '../../cases/presentation/cases_provider.dart';
import '../../cases/domain/case_model.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rawCasesAsync = ref.watch(rawCasesStreamProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardBg = isDark ? AppColors.darkCard : Colors.white;
    final textColor = isDark ? AppColors.textWhite : AppColors.darkBlueText;
    final subColor = isDark ? AppColors.textLight : AppColors.textDark;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;

    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 1000;
    final isTablet = width >= 600 && width < 1000;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: rawCasesAsync.when(
        data: (cases) {
          // Dynamic metric computations
          final totalCount = cases.length;
          final openCount = cases
              .where((c) => c.status == CaseStatus.open)
              .length;
          final closedCount = cases
              .where((c) => c.status == CaseStatus.closed)
              .length;
          final highPriorityCount = cases
              .where((c) => c.priority == CasePriority.high)
              .length;
          final aiReportsCount = cases
              .where((c) => c.aiAnalysis != null)
              .length;

          // Crime type counts
          final Map<String, int> typeCounts = {};
          for (final c in cases) {
            typeCounts[c.crimeType] = (typeCounts[c.crimeType] ?? 0) + 1;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Welcome Heading
                Text(
                  'System Dashboard',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Crime Database Metrics & System Integrity Logs',
                  style: TextStyle(color: subColor, fontSize: 14),
                ),
                const SizedBox(height: 24),

                // Stat Cards Grid
                _buildStatCardsGrid(
                  total: totalCount,
                  open: openCount,
                  closed: closedCount,
                  high: highPriorityCount,
                  aiGenerated: aiReportsCount,
                  isDesktop: isDesktop,
                  isTablet: isTablet,
                  cardBg: cardBg,
                  textColor: textColor,
                  subColor: subColor,
                  borderColor: borderColor,
                ),
                const SizedBox(height: 24),

                // Charts Row
                if (isDesktop) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: _buildLineChartCard(
                          'Monthly Reports Filings',
                          cardBg,
                          textColor,
                          borderColor,
                          subColor,
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 2,
                        child: _buildPieChartCard(
                          'Cases By Category',
                          typeCounts,
                          cardBg,
                          textColor,
                          borderColor,
                          subColor,
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  _buildLineChartCard(
                    'Monthly Reports Filings',
                    cardBg,
                    textColor,
                    borderColor,
                    subColor,
                  ),
                  const SizedBox(height: 24),
                  _buildPieChartCard(
                    'Cases By Category',
                    typeCounts,
                    cardBg,
                    textColor,
                    borderColor,
                    subColor,
                  ),
                ],
                const SizedBox(height: 24),

                // Recent Cases Table Card
                _buildRecentCasesTableCard(
                  cases.take(4).toList(),
                  context,
                  ref,
                  cardBg,
                  textColor,
                  subColor,
                  borderColor,
                ),
              ],
            ),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primaryTeal),
        ),
        error: (err, _) => Center(
          child: Text(
            'Error loading dashboard data: $err',
            style: const TextStyle(color: Colors.redAccent),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCardsGrid({
    required int total,
    required int open,
    required int closed,
    required int high,
    required int aiGenerated,
    required bool isDesktop,
    required bool isTablet,
    required Color cardBg,
    required Color textColor,
    required Color subColor,
    required Color borderColor,
  }) {
    final cards = [
      _StatCardData(
        title: 'Total Cases',
        value: '$total',
        subtitle: '+12% from last month',
        icon: Icons.folder,
        iconColor: AppColors.primaryTeal,
      ),
      _StatCardData(
        title: 'Pending Investigation',
        value: '$open',
        subtitle: 'Awaiting updates',
        icon: Icons.pending_actions,
        iconColor: AppColors.investigationStatus,
      ),
      _StatCardData(
        title: 'Solved Cases',
        value: '$closed',
        subtitle: 'Closed logs archived',
        icon: Icons.check_circle_outline,
        iconColor: AppColors.closedStatus,
      ),
      _StatCardData(
        title: 'High Priority',
        value: '$high',
        subtitle: 'Immediate action items',
        icon: Icons.warning_amber_outlined,
        iconColor: AppColors.highPriority,
      ),
      _StatCardData(
        title: 'AI Reports Generated',
        value: '$aiGenerated',
        subtitle: 'Generative analysis complete',
        icon: Icons.psychology,
        iconColor: Colors.purpleAccent,
      ),
    ];

    int crossAxisCount = 1;
    if (isDesktop) {
      crossAxisCount = 5;
    } else if (isTablet) {
      crossAxisCount = 3;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final double itemWidth =
            (constraints.maxWidth - (crossAxisCount - 1) * 16) / crossAxisCount;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: cards.map((c) {
            return Container(
              width: isDesktop || isTablet ? itemWidth : double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: c.iconColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(c.icon, color: c.iconColor, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.title,
                          style: TextStyle(
                            color: subColor,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          c.value,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          c.subtitle,
                          style: const TextStyle(
                            color: AppColors.textLight,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildPieChartCard(
    String title,
    Map<String, int> data,
    Color cardBg,
    Color textColor,
    Color borderColor,
    Color subColor,
  ) {
    final colorPalette = [
      AppColors.primaryTeal,
      Colors.indigoAccent,
      Colors.amberAccent,
      Colors.redAccent,
      Colors.greenAccent,
      Colors.deepOrangeAccent,
    ];

    int colorIndex = 0;
    final List<PieChartSectionData> sections = [];
    final List<Widget> legends = [];

    data.forEach((key, val) {
      final color = colorPalette[colorIndex % colorPalette.length];
      sections.add(
        PieChartSectionData(
          value: val.toDouble(),
          title: '$val',
          color: color,
          radius: 36,
          titleStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
      );

      legends.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2.0),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(key, style: TextStyle(color: textColor, fontSize: 11)),
            ],
          ),
        ),
      );
      colorIndex++;
    });

    if (sections.isEmpty) {
      sections.add(
        PieChartSectionData(
          value: 1,
          title: '0',
          color: Colors.grey,
          radius: 30,
        ),
      );
    }

    return Container(
      height: 300,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: PieChart(
                    PieChartData(
                      sections: sections,
                      centerSpaceRadius: 40,
                      sectionsSpace: 2,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: legends,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLineChartCard(
    String title,
    Color cardBg,
    Color textColor,
    Color borderColor,
    Color subColor,
  ) {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        switch (value.toInt()) {
                          case 1:
                            return const Text(
                              'Jan',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textLight,
                              ),
                            );
                          case 2:
                            return const Text(
                              'Feb',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textLight,
                              ),
                            );
                          case 3:
                            return const Text(
                              'Mar',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textLight,
                              ),
                            );
                          case 4:
                            return const Text(
                              'Apr',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textLight,
                              ),
                            );
                          case 5:
                            return const Text(
                              'May',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textLight,
                              ),
                            );
                          case 6:
                            return const Text(
                              'Jun',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textLight,
                              ),
                            );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(1, 4),
                      FlSpot(2, 6),
                      FlSpot(3, 3),
                      FlSpot(4, 9),
                      FlSpot(5, 7),
                      FlSpot(6, 12),
                    ],
                    isCurved: true,
                    color: AppColors.primaryTeal,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.primaryTeal.withOpacity(0.12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentCasesTableCard(
    List<CaseModel> recentCases,
    BuildContext context,
    WidgetRef ref,
    Color cardBg,
    Color textColor,
    Color subColor,
    Color borderColor,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Case Filings',
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    context.go('/cases');
                  },
                  child: const Text('View All Cases'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          if (recentCases.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32.0),
              child: Center(
                child: Text(
                  'No cases recorded in system logs yet.',
                  style: TextStyle(color: subColor),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recentCases.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final c = recentCases[index];
                return ListTile(
                  onTap: () {
                    ref.read(selectedCaseIdProvider.notifier).state = c.caseId;
                    context.push('/cases/${c.caseId}');
                  },
                  leading: const Icon(
                    Icons.folder_outlined,
                    color: AppColors.primaryTeal,
                  ),
                  title: Text(
                    c.title,
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text(
                    '${c.crimeType} • Location: ${c.location}',
                    style: TextStyle(color: subColor, fontSize: 12),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: c.priority == CasePriority.high
                              ? AppColors.highPriority.withOpacity(0.12)
                              : AppColors.primaryTeal.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          c.priority.displayName,
                          style: TextStyle(
                            color: c.priority == CasePriority.high
                                ? AppColors.highPriority
                                : AppColors.primaryTeal,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        DateFormat('dd MMM').format(c.createdAt),
                        style: TextStyle(color: subColor, fontSize: 11),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _StatCardData {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color iconColor;

  _StatCardData({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
  });
}
