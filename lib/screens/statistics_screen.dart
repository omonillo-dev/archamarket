import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/debtor_provider.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  String _selectedPeriod = '30d';

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  void _fetchData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DebtorProvider>(context, listen: false).fetchStatistics(period: _selectedPeriod);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DebtorProvider>(context);
    final stats = provider.statsData;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Tahlillar", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async => provider.fetchStatistics(period: _selectedPeriod),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPeriodSelector(),
              const SizedBox(height: 32),
              _buildChartSection(stats),
              const SizedBox(height: 32),
              _buildSpendBreakdown(stats),
              const SizedBox(height: 32),
              const Text("Asosiy ko'rsatkichlar", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildMiniStatsGrid(stats),
              const SizedBox(height: 120),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _periodBtn("7 kun", "7d"),
          _periodBtn("30 kun", "30d"),
          _periodBtn("1 yil", "1y"),
        ],
      ),
    );
  }

  Widget _periodBtn(String label, String code) {
    bool isSelected = _selectedPeriod == code;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _selectedPeriod = code);
          _fetchData();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF1E5AFF) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChartSection(Map<String, dynamic> stats) {
    return Container(
      height: 220,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: PieChart(
              PieChartData(
                sectionsSpace: 0,
                centerSpaceRadius: 40,
                startDegreeOffset: -90,
                sections: [
                  PieChartSectionData(
                    value: (stats['totalPayments'] ?? 1).toDouble(),
                    color: const Color(0xFF1E5AFF),
                    radius: 20,
                    showTitle: false,
                  ),
                  PieChartSectionData(
                    value: (stats['totalNewDebt'] ?? 1).toDouble(),
                    color: Colors.redAccent,
                    radius: 15,
                    showTitle: false,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 3,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Umumiy sarf", style: TextStyle(color: Colors.grey, fontSize: 14)),
                const SizedBox(height: 4),
                Text("${(stats['totalNewDebt'] ?? 0) + (stats['totalPayments'] ?? 0)} UZS", 
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _chartLegend("To'lovlar", const Color(0xFF1E5AFF)),
                const SizedBox(height: 8),
                _chartLegend("Yangi qarz", Colors.redAccent),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _chartLegend(String label, Color color) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }

  Widget _buildSpendBreakdown(Map<String, dynamic> stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Xarajatlar tahlili", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        _breakdownItem("Kritik qarzdorlar", "${stats['critical'] ?? 0}", Colors.red, (stats['critical'] ?? 0).toDouble() / 10),
        _breakdownItem("O'rtacha qarzdorlar", "${stats['warning'] ?? 0}", Colors.orange, (stats['warning'] ?? 0).toDouble() / 10),
        _breakdownItem("Yaxshi holatdagilar", "${stats['normal'] ?? 0}", Colors.green, (stats['normal'] ?? 0).toDouble() / 10),
      ],
    );
  }

  Widget _breakdownItem(String title, String count, Color color, double percent) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.analytics_outlined, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: percent.clamp(0, 1),
                  backgroundColor: Colors.white10,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  borderRadius: BorderRadius.circular(4),
                )
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text(count, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildMiniStatsGrid(Map<String, dynamic> stats) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.4,
      children: [
        _miniStat("O'rtacha qarz", "${stats['avgDebt'] ?? 0}", Icons.trending_up, Colors.blue),
        _miniStat("Faol mijozlar", "${stats['activeDebtors'] ?? 0}", Icons.people_outline, Colors.purple),
      ],
    );
  }

  Widget _miniStat(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const Spacer(),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
        ],
      ),
    );
  }
}
