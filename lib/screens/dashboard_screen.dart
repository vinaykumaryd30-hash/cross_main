import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? _data;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _data = null;
      _error = null;
    });
    try {
      final d = await ApiService.instance.dashboard();
      if (mounted) setState(() => _data = d);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return _errorPanel();
    }
    if (_data == null) return const AppLoader();
    final d = _data!;
    final riskDist = List<Map<String, dynamic>>.from(d['riskDistribution'] ?? []);
    final joiningTrend = List<Map<String, dynamic>>.from(d['joiningTrend'] ?? []);
    final monthlyHiring = List<Map<String, dynamic>>.from(d['monthlyHiring'] ?? []);
    final verificationStatus = List<Map<String, dynamic>>.from(d['verificationStatus'] ?? []);
    final recent = List<Map<String, dynamic>>.from(d['recentCandidates'] ?? []);

    final cards = [
      [Icons.people_outline, 'Candidates Checked', '${d['totalCandidates'] ?? 0}'],
      [Icons.fact_check_outlined, 'Offers Analysed', '${d['offersAnalysed'] ?? 0}'],
      [Icons.warning_amber_outlined, 'High Risk Candidates', '${d['highRiskCandidates'] ?? 0}'],
      [Icons.trending_up, 'Hiring Success Rate', '${d['hiringSuccessRate'] ?? 0}%'],
    ];

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const PageTitleHeader(title: 'Dashboard', subtitle: 'A complete overview of hiring verification and risk intelligence.'),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: cards
                .map((c) => Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(c[0] as IconData, color: AppColors.primary),
                          const Spacer(),
                          Text(c[2] as String, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.navyDark)),
                          Text(c[1] as String, style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                        ],
                      ),
                    ))
                .toList(),
          ),
          if (riskDist.isNotEmpty)
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Hiring Risk Distribution', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 180,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 3,
                        centerSpaceRadius: 44,
                        sections: List.generate(riskDist.length, (i) {
                          final colors = [AppColors.success, AppColors.warning, AppColors.danger];
                          final v = (riskDist[i]['value'] ?? 0);
                          return PieChartSectionData(
                            value: (v is num ? v : 0).toDouble(),
                            color: colors[i % colors.length],
                            title: '$v',
                            radius: 44,
                            titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
                          );
                        }),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 14,
                    runSpacing: 4,
                    children: List.generate(riskDist.length, (i) {
                      final colors = [AppColors.success, AppColors.warning, AppColors.danger];
                      return Row(mainAxisSize: MainAxisSize.min, children: [
                        Container(width: 8, height: 8, decoration: BoxDecoration(color: colors[i % colors.length], shape: BoxShape.circle)),
                        const SizedBox(width: 5),
                        Text('${riskDist[i]['name']}: ${riskDist[i]['value']}', style: const TextStyle(fontSize: 12)),
                      ]);
                    }),
                  ),
                ],
              ),
            ),
          if (joiningTrend.isNotEmpty) _lineChartCard('Joining Probability Overview', joiningTrend),
          if (monthlyHiring.isNotEmpty) _barChartCard('Monthly Hiring', monthlyHiring, 'month', AppColors.primary),
          if (verificationStatus.isNotEmpty) _barChartCard('Verification Status', verificationStatus, 'name', AppColors.success),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Recent Candidate Checks', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 10),
                if (recent.isEmpty) const EmptyState(),
                ...recent.map((c) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(10)),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${c['name'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                                Text('${c['position'] ?? ''} • Risk ${c['riskScore'] ?? 0}/100 • Joining ${c['joiningProbability'] ?? 0}%',
                                    style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                              ],
                            ),
                          ),
                          StatusBadge(value: '${c['riskLevel'] ?? ''}'),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _lineChartCard(String title, List<Map<String, dynamic>> points) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 12),
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: true, drawVerticalLine: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, meta) {
                        final i = v.toInt();
                        if (i < 0 || i >= points.length) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text('${points[i]['month'] ?? ''}', style: const TextStyle(fontSize: 10)),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                    spots: List.generate(points.length, (i) {
                      final v = points[i]['value'];
                      return FlSpot(i.toDouble(), (v is num ? v : 0).toDouble());
                    }),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _barChartCard(String title, List<Map<String, dynamic>> points, String labelKey, Color color) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 12),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                gridData: const FlGridData(show: true, drawVerticalLine: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, meta) {
                        final i = v.toInt();
                        if (i < 0 || i >= points.length) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text('${points[i][labelKey] ?? ''}', style: const TextStyle(fontSize: 10)),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(points.length, (i) {
                  final v = points[i]['value'];
                  return BarChartGroupData(x: i, barRods: [
                    BarChartRodData(toY: (v is num ? v : 0).toDouble(), color: color, width: 16, borderRadius: BorderRadius.circular(4)),
                  ]);
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorPanel() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: AppColors.danger, size: 40),
            const SizedBox(height: 12),
            Text(_error ?? 'Unable to load dashboard.', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted)),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _load, child: const Text('Try Again')),
          ],
        ),
      ),
    );
  }
}
