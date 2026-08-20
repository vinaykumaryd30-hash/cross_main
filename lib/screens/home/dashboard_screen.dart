import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _api = ApiService();
  Map<String, dynamic>? _data;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final d = await _api.dashboard();
      setState(() => _data = d);
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) return ErrorRetry(message: _error!, onRetry: _load);
    if (_data == null) return const LoaderWidget();
    final d = _data!;

    final cards = [
      ('Candidates checked', '${d['totalCandidates'] ?? 0}', Icons.people_outline),
      ('Offers analysed', '${d['offersAnalysed'] ?? 0}', Icons.description_outlined),
      ('High risk candidates', '${d['highRiskCandidates'] ?? 0}', Icons.warning_amber_outlined),
      ('Hiring success rate', '${d['hiringSuccessRate'] ?? 0}%', Icons.trending_up),
    ];

    final riskDist = (d['riskDistribution'] as List<dynamic>? ?? []);
    final joiningTrend = (d['joiningTrend'] as List<dynamic>? ?? []);
    final monthlyHiring = (d['monthlyHiring'] as List<dynamic>? ?? []);
    final verificationStatus = (d['verificationStatus'] as List<dynamic>? ?? []);
    final recent = (d['recentCandidates'] as List<dynamic>? ?? []);

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const PageTitleBar(
            title: 'Dashboard',
            subtitle: 'A complete overview of hiring verification and risk intelligence.',
          ),
          GridView.count(
            crossAxisCount: 2,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: cards
                .map((c) => Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(c.$3, color: AppColors.primary),
                            const Spacer(),
                            Text(c.$1, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                            Text(c.$2, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 8),
          if (riskDist.isNotEmpty) _sectionCard('Hiring risk distribution', _pieChart(riskDist)),
          if (joiningTrend.isNotEmpty)
            _sectionCard('Joining probability overview', _barChart(joiningTrend, 'month')),
          if (monthlyHiring.isNotEmpty) _sectionCard('Monthly hiring', _barChart(monthlyHiring, 'month')),
          if (verificationStatus.isNotEmpty)
            _sectionCard('Verification status', _barChart(verificationStatus, 'name')),
          if (recent.isNotEmpty) _recentTable(recent),
        ],
      ),
    );
  }

  Widget _sectionCard(String title, Widget chart) {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
            const SizedBox(height: 12),
            SizedBox(height: 200, child: chart),
          ],
        ),
      ),
    );
  }

  Widget _pieChart(List<dynamic> data) {
    final colors = [AppColors.success, AppColors.warning, AppColors.danger];
    return Row(
      children: [
        Expanded(
          child: PieChart(PieChartData(
            sectionsSpace: 3,
            centerSpaceRadius: 40,
            sections: [
              for (var i = 0; i < data.length; i++)
                PieChartSectionData(
                  value: (data[i]['value'] as num).toDouble(),
                  color: colors[i % colors.length],
                  title: '${data[i]['value']}',
                  radius: 45,
                  titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                ),
            ],
          )),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < data.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Container(width: 10, height: 10, color: colors[i % colors.length]),
                    const SizedBox(width: 6),
                    Text('${data[i]['name']}: ${data[i]['value']}', style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _barChart(List<dynamic> data, String labelKey) {
    return BarChart(BarChartData(
      borderData: FlBorderData(show: false),
      gridData: const FlGridData(show: true, drawVerticalLine: false),
      titlesData: FlTitlesData(
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 30)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, meta) {
              final i = value.toInt();
              if (i < 0 || i >= data.length) return const SizedBox.shrink();
              final label = '${data[i][labelKey]}';
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(label.length > 4 ? label.substring(0, 4) : label,
                    style: const TextStyle(fontSize: 10)),
              );
            },
          ),
        ),
      ),
      barGroups: [
        for (var i = 0; i < data.length; i++)
          BarChartGroupData(x: i, barRods: [
            BarChartRodData(
              toY: (data[i]['value'] as num).toDouble(),
              color: AppColors.primary,
              width: 16,
              borderRadius: BorderRadius.circular(4),
            ),
          ]),
      ],
    ));
  }

  Widget _recentTable(List<dynamic> rows) {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Recent candidate checks', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
            const SizedBox(height: 8),
            ...rows.map((c) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('${c['name']}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${c['position']} • Joining ${c['joiningProbability']}%'),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('${c['riskScore']}/100', style: const TextStyle(fontWeight: FontWeight.bold)),
                      StatusBadge(value: '${c['riskLevel'] ?? ''}'),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
