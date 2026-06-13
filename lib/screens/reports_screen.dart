import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../widgets/common.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final now = DateTime.now();
    final spending = s.spendingByCategory(now);
    final total = spending.values.fold<double>(0, (a, b) => a + b);

    // Build pie sections.
    final entries = spending.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final sections = <PieChartSectionData>[];
    for (final e in entries) {
      final cat = s.categoryById(e.key);
      final pct = total == 0 ? 0 : (e.value / total * 100);
      sections.add(PieChartSectionData(
        value: e.value,
        color: cat?.color ?? Colors.grey,
        title: pct >= 8 ? '${pct.toStringAsFixed(0)}%' : '',
        radius: 60,
        titleStyle: const TextStyle(
            color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
      ));
    }

    // Last 6 months trend (income vs expense) in base currency.
    final months = List.generate(6, (i) {
      final d = DateTime(now.year, now.month - (5 - i), 1);
      return d;
    });
    double maxBar = 0;
    final barGroups = <BarChartGroupData>[];
    for (var i = 0; i < months.length; i++) {
      final inc = s.incomeInMonth(months[i]);
      final exp = s.expenseInMonth(months[i]);
      maxBar = [maxBar, inc, exp].reduce((a, b) => a > b ? a : b);
      barGroups.add(BarChartGroupData(x: i, barRods: [
        BarChartRodData(
            toY: inc, color: const Color(0xFF10B981), width: 7),
        BarChartRodData(
            toY: exp, color: const Color(0xFFEF4444), width: 7),
      ]));
    }

    const monthLabels = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          const SectionHeader('Spending this month'),
          if (total == 0)
            const EmptyState(
                icon: Icons.donut_large_outlined,
                message: 'No spending recorded this month.')
          else
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SizedBox(
                    height: 200,
                    child: PieChart(PieChartData(
                      sections: sections,
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                    )),
                  ),
                  const SizedBox(height: 16),
                  ...entries.map((e) {
                    final cat = s.categoryById(e.key);
                    final pct =
                        total == 0 ? 0 : (e.value / total * 100);
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                                color: cat?.color ?? Colors.grey,
                                shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(cat?.name ?? 'Uncategorised')),
                          Text(
                              '${s.currency.formatBase(e.value)}  (${pct.toStringAsFixed(0)}%)',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          const SectionHeader('Income vs spending (6 months)'),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
            child: SizedBox(
              height: 220,
              child: BarChart(BarChartData(
                maxY: maxBar == 0 ? 10 : maxBar * 1.2,
                barGroups: barGroups,
                gridData: const FlGridData(show: true, drawVerticalLine: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final i = value.toInt();
                        if (i < 0 || i >= months.length) {
                          return const SizedBox();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(monthLabels[months[i].month - 1],
                              style: const TextStyle(fontSize: 11)),
                        );
                      },
                    ),
                  ),
                ),
              )),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _Legend(color: Color(0xFF10B981), label: 'Income'),
                SizedBox(width: 16),
                _Legend(color: Color(0xFFEF4444), label: 'Spending'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration:
              BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
  }
}
