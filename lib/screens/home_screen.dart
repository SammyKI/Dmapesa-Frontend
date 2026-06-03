
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'deposit_screen.dart';
import 'withdraw_screen.dart';
import 'admin_panel.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Access the provider here
    final auth = Provider.of<AuthProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              const Text("Welcome back,", style: TextStyle(fontSize: 16, color: Colors.grey)),
              Text("Account: ${auth.crNumber ?? 'N/A'}", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 40),

              // Action Cards
              _buildActionCard(
                context,
                title: "Deposit Funds",
                subtitle: "Top up your account via M-Pesa",
                icon: Icons.account_balance_wallet_rounded,
                color: Colors.green,
                onTap: () => Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (_) => DepositScreen(crNumber: auth.crNumber ?? ""))
                ),
              ),
              _buildActionCard(
                context,
                title: "Withdraw Funds",
                subtitle: "Request a payout to M-Pesa",
                icon: Icons.payments_rounded,
                color: Colors.redAccent,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WithdrawScreen())),
              ),
              _buildActionCard(
                context,
                title: "Admin Control",
                subtitle: "Manage pending transactions",
                icon: Icons.admin_panel_settings_rounded,
                color: Colors.indigo,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPanel())),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- HELPER METHOD (Updated with .withValues) ---
  Widget _buildActionCard(BuildContext context, {
    required String title, 
    required String subtitle, 
    required IconData icon, 
    required Color color, 
    required VoidCallback onTap
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          // FIX: Replaced withOpacity with withValues
          BoxShadow(
            color: color.withValues(alpha: 0.1), 
            blurRadius: 15, 
            offset: const Offset(0, 8)
          )
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  // FIX: Replaced withOpacity with withValues
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1), 
                    borderRadius: BorderRadius.circular(16)
                  ),
                  child: Icon(icon, color: color, size: 30),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.grey)),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey[400], size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}