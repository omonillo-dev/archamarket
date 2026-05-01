import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/biometric_provider.dart';

class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bioProvider = Provider.of<BiometricProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Xavfsizlik"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.fingerprint, color: Color(0xFF1E5AFF)),
                  title: const Text("Barmoq izi bilan kirish"),
                  subtitle: const Text("Ilovaga kirishda xavfsizlikni oshirish"),
                  value: bioProvider.isEnabled,
                  onChanged: bioProvider.isBiometricsAvailable 
                    ? (value) => bioProvider.toggleBiometric(value)
                    : null,
                ),
                if (!bioProvider.isBiometricsAvailable)
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      "Qurilmangizda barmoq izi datchigi mavjud emas yoki qo'llab-quvvatlanmaydi",
                      style: TextStyle(color: Colors.redAccent, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildActionTile("Parolni o'zgartirish", Icons.lock_outline),
          _buildActionTile("Kirish tarixi", Icons.history),
        ],
      ),
    );
  }

  Widget _buildActionTile(String title, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14),
        onTap: () {},
      ),
    );
  }
}
