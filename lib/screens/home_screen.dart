import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/debtor_provider.dart';
import '../providers/notification_provider.dart';
import 'debtor_detail_screen.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
    final provider = Provider.of<DebtorProvider>(context);
    final stats = provider.dashboardData;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: provider.isLoading && stats.isEmpty
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF1E5AFF)))
            : RefreshIndicator(
                onRefresh: () async {
                  await provider.fetchDashboard();
                  await provider.fetchDebtors();
                },
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    // Header Section
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
                        child: _buildHeader(context, provider),
                      ),
                    ),

                    // Balance Card Section
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: _buildMainBalanceCard(stats),
                      ),
                    ),

                    // Quick Actions
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
                        child: _buildQuickActions(context),
                      ),
                    ),

                    // Debtors Section Header
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Qarzdorlar", 
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            TextButton(
                              onPressed: () {},
                              child: const Text("Barchasi", style: TextStyle(color: Colors.grey)),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Horizontal Debtors List
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 190,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          scrollDirection: Axis.horizontal,
                          itemCount: provider.debtors.length + 1,
                          itemBuilder: (context, index) {
                            if (index == provider.debtors.length) {
                              return _buildAddMoreCard(context);
                            }
                            final debtor = provider.debtors[index];
                            return _buildDebtorCard(debtor);
                          },
                        ),
                      ),
                    ),

                    // Recent Activity Header
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(24, 32, 24, 16),
                        child: Text("So'nggi amallar", 
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),

                    // Recent Activity List
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      sliver: _buildRecentActivityList(stats['recent_transactions']),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 120)),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, DebtorProvider provider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF1E5AFF).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(Icons.person, color: Color(0xFF1E5AFF)),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Xush kelibsiz!", style: TextStyle(color: Colors.grey, fontSize: 13)),
                Text(
                  provider.dashboardData['user_name'] ?? 'Admin',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
        _buildNotificationIcon(context),
      ],
    );
  }

  Widget _buildNotificationIcon(BuildContext context) {
    return Consumer<NotificationProvider>(
      builder: (context, notifProvider, _) {
        return GestureDetector(
          onTap: () => _showNotificationsBottomSheet(context),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_none_rounded),
                if (notifProvider.unreadCount > 0)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                      child: Text(
                        "${notifProvider.unreadCount}",
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 8, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMainBalanceCard(Map<String, dynamic> stats) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E5AFF), Color(0xFF1040D0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E5AFF).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Umumiy qarz miqdori", 
                style: TextStyle(color: Colors.white70, fontSize: 14)),
              Icon(Icons.account_balance_wallet_outlined, color: Colors.white.withOpacity(0.5)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            "${stats['total_debt'] ?? 0} UZS",
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              _buildMiniCardInfo("Qarzdorlar", "${stats['debtors_count'] ?? 0}"),
              const SizedBox(width: 32),
              _buildMiniCardInfo("Bugungi to'lov", "${stats['today_settled'] ?? 0}"),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildMiniCardInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _actionButton(
            "Qarz Berish",
            Icons.add_circle_outline_rounded,
            const Color(0xFF1E5AFF),
            () => _showTransactionSelector(context, isSettle: false),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _actionButton(
            "To'lov Qabul",
            Icons.check_circle_outline_rounded,
            const Color(0xFF1A1A1A),
            () => _showTransactionSelector(context, isSettle: true),
          ),
        ),
      ],
    );
  }

  Widget _actionButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          border: color == const Color(0xFF1A1A1A) 
              ? Border.all(color: Colors.white.withOpacity(0.05)) 
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(label, 
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _buildDebtorCard(dynamic debtor) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => DebtorDetailScreen(debtorId: debtor.id)),
        );
      },
      child: Container(
        width: 150,
        margin: const EdgeInsets.only(right: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: const Color(0xFF1E5AFF).withOpacity(0.1),
              child: Text(debtor.name[0].toUpperCase(), 
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E5AFF))),
            ),
            const SizedBox(height: 12),
            Text(debtor.name, 
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), 
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text("${debtor.balance} UZS", 
              style: const TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildAddMoreCard(BuildContext context) {
    return GestureDetector(
      onTap: () => _showAddDebtorBottomSheet(context),
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withOpacity(0.5),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add_rounded, size: 28, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            const Text("Yangi Qo'shish", 
              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivityList(List? txs) {
    if (txs == null || txs.isEmpty) {
      return const SliverToBoxAdapter(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(40),
            child: Text("Hozircha amallar yo'q", style: TextStyle(color: Colors.grey)),
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final tx = txs[index];
          final isDebt = tx['type'] == 'debt' || tx['type'] == 'add';
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: (isDebt ? Colors.red : Colors.green).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isDebt ? Icons.arrow_upward : Icons.arrow_downward,
                    color: isDebt ? Colors.red : Colors.green,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tx['debtor_name'] ?? "Noma'lum", 
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text(isDebt ? "Qarz berildi" : "To'lov qabul qilindi", 
                        style: const TextStyle(color: Colors.grey, fontSize: 11)),
                    ],
                  ),
                ),
                Text("${isDebt ? '+' : '-'}${tx['amount']} UZS", 
                  style: TextStyle(
                    fontWeight: FontWeight.bold, 
                    color: isDebt ? Colors.redAccent : Colors.greenAccent
                  ),
                ),
              ],
            ),
          );
        },
        childCount: txs.length,
      ),
    );
  }

  void _showTransactionSelector(BuildContext context, {required bool isSettle}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.withOpacity(0.3), borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            Text(isSettle ? "To'lovni kimdan qabul qilasiz?" : "Kimga qarz berasiz?", 
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Expanded(
              child: Consumer<DebtorProvider>(
                builder: (context, provider, _) => ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  itemCount: provider.debtors.length,
                  itemBuilder: (context, index) {
                    final debtor = provider.debtors[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFF1E5AFF).withOpacity(0.1),
                          child: Text(debtor.name[0].toUpperCase(), 
                            style: const TextStyle(color: Color(0xFF1E5AFF))),
                        ),
                        title: Text(debtor.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("Balans: ${debtor.balance} UZS", style: const TextStyle(fontSize: 12)),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => DebtorDetailScreen(debtorId: debtor.id)),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showNotificationsBottomSheet(BuildContext context) {
    final notifProvider = Provider.of<NotificationProvider>(context, listen: false);
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.withOpacity(0.3), borderRadius: BorderRadius.circular(2))),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Bildirishnomalar", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  TextButton(
                    onPressed: () {
                      notifProvider.markAllAsRead();
                    },
                    child: const Text("Hammasini o'qish"),
                  )
                ],
              ),
            ),
            Expanded(
              child: notifProvider.notifications.isEmpty
                  ? const Center(child: Text("Bildirishnomalar mavjud emas", style: TextStyle(color: Colors.grey)))
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: notifProvider.notifications.length,
                      separatorBuilder: (context, index) => const Divider(height: 32),
                      itemBuilder: (context, index) {
                        final n = notifProvider.notifications[index];
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: (n.isRead ? Colors.grey : const Color(0xFF1E5AFF)).withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                n.isRead ? Icons.notifications_none : Icons.notifications_active,
                                color: n.isRead ? Colors.grey : const Color(0xFF1E5AFF),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(n.title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: n.isRead ? Colors.grey : null)),
                                  const SizedBox(height: 4),
                                  Text(n.message, style: TextStyle(color: Colors.grey, fontSize: 14)),
                                  const SizedBox(height: 8),
                                  Text(
                                    DateFormat('HH:mm, dd.MM.yyyy').format(n.timestamp),
                                    style: const TextStyle(color: Colors.grey, fontSize: 10),
                                  ),
                                ],
                              ),
                            ),
                            if (!n.isRead)
                              const CircleAvatar(radius: 4, backgroundColor: Color(0xFF1E5AFF)),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddDebtorBottomSheet(BuildContext context) {
    final nameController = TextEditingController();
    final familyNameController = TextEditingController();
    final amountController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.withOpacity(0.3), borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 24),
            const Text("Yangi qarzdor qo'shish", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            _buildDialogField(context, nameController, "Ismi", Icons.person_outline),
            const SizedBox(height: 16),
            _buildDialogField(context, familyNameController, "Familiyasi", Icons.people_outline),
            const SizedBox(height: 16),
            _buildDialogField(context, amountController, "Boshlang'ich qarz", Icons.money, isNumber: true),
            const SizedBox(height: 32),
            SliverToBoxAdapter(
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (nameController.text.isEmpty) return;
                    
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (context) => const Center(child: CircularProgressIndicator(color: Color(0xFF1E5AFF))),
                    );

                    final success = await Provider.of<DebtorProvider>(context, listen: false).addDebtor(
                      nameController.text,
                      familyNameController.text,
                      double.tryParse(amountController.text) ?? 0,
                    );
                    
                    if (mounted) Navigator.pop(context);

                    if (success && mounted) {
                      Provider.of<NotificationProvider>(context, listen: false).addNotification(
                        "Yangi qarzdor",
                        "${nameController.text} ro'yxatga muvaffaqiyatli qo'shildi."
                      );
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Muvaffaqiyatli qo'shildi")));
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E5AFF),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text("SAQLASH", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDialogField(BuildContext context, TextEditingController controller, String label, IconData icon, {bool isNumber = false}) {
    return TextField(
      controller: controller,
      style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey),
        prefixIcon: Icon(icon, color: const Color(0xFF1E5AFF)),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
    );
  }
}
