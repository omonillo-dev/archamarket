import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/debtor.dart';
import '../providers/debtor_provider.dart';

class DebtorDetailScreen extends StatefulWidget {
  final int debtorId;
  const DebtorDetailScreen({super.key, required this.debtorId});

  @override
  State<DebtorDetailScreen> createState() => _DebtorDetailScreenState();
}

class _DebtorDetailScreenState extends State<DebtorDetailScreen> {
  Debtor? _debtor;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    setState(() => _isLoading = true);
    final debtor = await Provider.of<DebtorProvider>(context, listen: false)
        .getDebtorDetails(widget.debtorId);
    setState(() {
      _debtor = debtor;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator(color: Color(0xFF1E5AFF))));
    if (_debtor == null) return const Scaffold(body: Center(child: Text("Ma'lumot topilmadi")));

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Tafsilotlar", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => _showDeleteConfirm(),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  _buildProfileCard(),
                  const SizedBox(height: 32),
                  _buildBalanceSection(),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Amallar tarixi", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      TextButton(onPressed: () => _showTransactionDialog(context), child: const Text("Tozalash", style: TextStyle(color: Colors.grey))),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildTransactionList(),
                ],
              ),
            ),
          ),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: const Color(0xFF1E5AFF).withOpacity(0.1),
            child: Text(_debtor!.name[0].toUpperCase(), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1E5AFF))),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_debtor!.fullName, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text("Ro'yxatga olindi: ${DateFormat('dd.MM.yyyy').format(_debtor!.transactions?.first.createdAt ?? DateTime.now())}", style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF1E5AFF), Color(0xFF1040D0)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [BoxShadow(color: const Color(0xFF1E5AFF).withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Joriy qarz", style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 8),
          Text("${_debtor!.balance} UZS", style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMiniBalanceInfo("Berildi", "${_debtor!.totals?['total_debt_amount'] ?? 0}"),
              Container(width: 1, height: 30, color: Colors.white24),
              _buildMiniBalanceInfo("To'landi", "${_debtor!.totals?['total_paid'] ?? 0}"),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildMiniBalanceInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildTransactionList() {
    final txs = _debtor!.transactions ?? [];
    if (txs.isEmpty) return const Center(child: Text("Hozircha amallar yo'q", style: TextStyle(color: Colors.grey)));

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: txs.length,
      itemBuilder: (context, index) {
        final tx = txs[index];
        final isDebt = tx.isDebt;
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(20)),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: (isDebt ? Colors.red : Colors.green).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(isDebt ? Icons.arrow_upward : Icons.arrow_downward, color: isDebt ? Colors.red : Colors.green, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(isDebt ? "Qarz qo'shildi" : "To'lov qilindi", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    Text(DateFormat('dd.MM.yyyy HH:mm').format(tx.createdAt), style: const TextStyle(color: Colors.grey, fontSize: 11)),
                  ],
                ),
              ),
              Text("${isDebt ? '+' : '-'}${tx.amount}", style: TextStyle(color: isDebt ? Colors.redAccent : Colors.greenAccent, fontWeight: FontWeight.bold)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      decoration: const BoxDecoration(color: Color(0xFF1A1A1A), borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      child: Row(
        children: [
          Expanded(
            child: _buildMainButton("QARZ QO'SHISH", const Color(0xFF1A1A1A), Colors.white, () => _showTransactionDialog(context, isSettle: false)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildMainButton("TO'LOV", const Color(0xFF1E5AFF), Colors.white, () => _showTransactionDialog(context, isSettle: true)),
          ),
        ],
      ),
    );
  }

  Widget _buildMainButton(String label, Color bg, Color text, VoidCallback onTap) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: text,
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: bg == const Color(0xFF1A1A1A) ? const BorderSide(color: Colors.white10) : BorderSide.none),
        elevation: 0,
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1.1)),
    );
  }

  void _showTransactionDialog(BuildContext context, {bool isSettle = false}) {
    final amountController = TextEditingController();
    final noteController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
        decoration: const BoxDecoration(color: Color(0xFF1A1A1A), borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 24),
            Text(isSettle ? "To'lovni rasmiylashtirish" : "Yangi qarz qo'shish", style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            _buildDialogField(amountController, "Summa", Icons.money, isNumber: true),
            const SizedBox(height: 16),
            _buildDialogField(noteController, "Izoh (ixtiyoriy)", Icons.notes),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: _buildMainButton("TASDIQLASH", const Color(0xFF1E5AFF), Colors.white, () async {
                final success = await Provider.of<DebtorProvider>(context, listen: false).addTransaction(
                  _debtor!.id,
                  double.tryParse(amountController.text) ?? 0,
                  noteController.text,
                  isSettle,
                );
                if (success && mounted) {
                  Navigator.pop(context);
                  _loadDetails();
                }
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDialogField(TextEditingController controller, String label, IconData icon, {bool isNumber = false}) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey),
        prefixIcon: Icon(icon, color: const Color(0xFF1E5AFF)),
        filled: true,
        fillColor: const Color(0xFF0F0F0F),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
    );
  }

  void _showDeleteConfirm() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("O'chirish", style: TextStyle(color: Colors.white)),
        content: const Text("Haqiqatan ham bu qarzdorni va uning barcha tarixini o'chirmoqchimisiz?", style: TextStyle(color: Colors.grey)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Yo'q", style: TextStyle(color: Colors.grey))),
          TextButton(
            onPressed: () async {
              final success = await Provider.of<DebtorProvider>(context, listen: false).deleteDebtor(_debtor!.id);
              if (success && mounted) {
                Navigator.pop(context);
                Navigator.pop(context);
              }
            },
            child: const Text("Ha, o'chirilsin", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}
