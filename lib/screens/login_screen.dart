import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isLogin = true;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      body: Stack(
        children: [
          // Background Creative Element
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF1E5AFF).withOpacity(0.15),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.account_balance_wallet_rounded, 
                      size: 72, 
                      color: Color(0xFF1E5AFF)
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      "ARCHA MARKET",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 32, 
                        fontWeight: FontWeight.bold, 
                        color: Colors.white,
                        letterSpacing: 1.5
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _isLogin 
                        ? "Hisobingizga kiring" 
                        : "Ro'yxatdan o'ting va boshlang",
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                    const SizedBox(height: 48),
                    
                    // Fields
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _isLogin 
                        ? const SizedBox.shrink() 
                        : Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _buildTextField(
                              controller: _nameController,
                              label: "Ismingiz",
                              icon: Icons.person_outline,
                            ),
                          ),
                    ),
                    
                    _buildTextField(
                      controller: _phoneController,
                      label: "Telefon raqam",
                      icon: Icons.phone_outlined,
                      prefix: "+998 ",
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _passwordController,
                      label: "Parol",
                      icon: Icons.lock_outline,
                      obscure: true,
                    ),
                    
                    if (_isLogin)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {},
                          child: const Text("Parolni unutdingizmi?", 
                            style: TextStyle(color: Colors.grey, fontSize: 13)
                          ),
                        ),
                      ),
                      
                    const SizedBox(height: 32),
                    
                    // Main Action Button
                    ElevatedButton(
                      onPressed: authProvider.isLoading
                          ? null
                          : () async {
                              final phone = "998${_phoneController.text.replaceAll(' ', '')}";
                              bool success;
                              if (_isLogin) {
                                success = await authProvider.login(phone, _passwordController.text);
                              } else {
                                success = await authProvider.register(
                                  _nameController.text,
                                  phone,
                                  _passwordController.text,
                                );
                              }
                              
                              if (!success && mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(authProvider.errorMessage ?? "Xatolik yuz berdi"),
                                    backgroundColor: Colors.redAccent,
                                  ),
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        backgroundColor: const Color(0xFF1E5AFF),
                        foregroundColor: Colors.white,
                        elevation: 8,
                        shadowColor: const Color(0xFF1E5AFF).withOpacity(0.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: authProvider.isLoading
                          ? const SizedBox(
                              height: 20, 
                              width: 20, 
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                            )
                          : Text(
                              _isLogin ? "KIRISH" : "RO'YXATDAN O'TISH", 
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2)
                            ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Toggle Login/Register
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _isLogin ? "Hisobingiz yo'qmi? " : "Hisobingiz bormi? ",
                          style: const TextStyle(color: Colors.grey),
                        ),
                        GestureDetector(
                          onTap: () => setState(() => _isLogin = !_isLogin),
                          child: Text(
                            _isLogin ? "Ro'yxatdan o'ting" : "Kiring",
                            style: const TextStyle(
                              color: Color(0xFF1E5AFF), 
                              fontWeight: FontWeight.bold
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? prefix,
    bool obscure = false,
    TextInputType? keyboardType,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey, fontSize: 14),
          prefixIcon: Icon(icon, color: const Color(0xFF1E5AFF), size: 22),
          prefixText: prefix,
          prefixStyle: const TextStyle(color: Colors.white),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      ),
    );
  }
}
