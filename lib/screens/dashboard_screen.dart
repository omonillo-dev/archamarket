import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/debtor_provider.dart';
import 'debtor_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DebtorProvider>(context, listen: false).fetchDashboard();
      Provider.of<DebtorProvider>(context, listen: false).fetchDebtors();
    });
  }

  @override
  Widget build(BuildContext context) {
    final debtorProvider = Provider.of<DebtorProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("ARCHA MARKET"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => authProvider.logout(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await debtorProvider.fetchDashboard();
          await debtorProvider.fetchDebtors();
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatsCard(debtorProvider.dashboardData),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Qarzdorlar",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () => _showAddDebtorDialog(context),
                    child: const Text("+ Yangi qo'shish"),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildDebtorsList(debtorProvider),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsCard(Map<String, dynamic> stats) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue.shade700,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Umumiy qarz", style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          Text(
            "${stats['total_debt'] ?? 0} UZS",
            style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _statItem("Qarzdorlar", "${stats['debtors_count'] ?? 0}"),
              _statItem("Bugungi to'lovlar", "${stats['today_settled'] ?? 0}"),
            ],
          )
        ],
      ),
    );
  }

  Widget _statItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildDebtorsList(DebtorProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.debtors.isEmpty) {
      return const Center(child: Text("Hozircha qarzdorlar yo'q"));
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.debtors.length,
      separatorBuilder: (context, index) => const Divider(),
      itemBuilder: (context, index) {
        final debtor = provider.debtors[index];
        return ListTile(
          title: Text(debtor.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text("Qarz: ${debtor.balance} UZS", style: const TextStyle(color: Colors.red)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => DebtorDetailScreen(debtorId: debtor.id)),
            );
          },
        );
      },
    );
  }

  void _showAddDebtorDialog(BuildContext context) {
    final nameController = TextEditingController();
    final familyNameController = TextEditingController();
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Yangi qarzdor"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: "Ism")),
            TextField(controller: familyNameController, decoration: const InputDecoration(labelText: "Familiya")),
            TextField(
              controller: amountController,
              decoration: const InputDecoration(labelText: "Boshlang'ich qarz"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Bekor qilish")),
          ElevatedButton(
            onPressed: () async {
              final success = await Provider.of<DebtorProvider>(context, listen: false).addDebtor(
                nameController.text,
                familyNameController.text,
                double.tryParse(amountController.text) ?? 0,
              );
              if (success && mounted) Navigator.pop(context);
            },
            child: const Text("Qo'shish"),
          ),
        ],
      ),
    );
  }
}
