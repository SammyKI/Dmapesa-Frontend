


import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key});

  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  
  final double _exchangeRate = 136.01;

  @override
  void dispose() {
    _amount.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _handleWithdrawal() async {
    if (_amount.text.isEmpty || _phone.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill in all fields")));
      return;
    }

    final phoneRegex = RegExp(r'^(?:254|\+254|0)(7\d{8})$');
    if (!phoneRegex.hasMatch(_phone.text)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Invalid M-Pesa number")));
      return;
    }

    try {
      final user = FirebaseAuth.instance.currentUser;
      
      await FirebaseFirestore.instance.collection('withdrawals').add({
        'userId': user?.uid ?? 'unknown_user', 
        'amount': double.parse(_amount.text),
        'phone': _phone.text,
        'status': 'pending_approval', 
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Withdrawal request submitted!"), backgroundColor: Colors.green)
        );
        _amount.clear();
        _phone.clear();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Withdraw Funds"), backgroundColor: Colors.red, foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _amount, 
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "USD Amount", border: OutlineInputBorder(), prefixIcon: Icon(Icons.attach_money)),
            ),
            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                // Using .withValues for compatibility with newer Flutter SDK versions
                color: Colors.red.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Estimated Payout", style: TextStyle(fontSize: 14, color: Colors.red, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  AnimatedBuilder(
                    animation: _amount,
                    builder: (context, _) {
                      double val = double.tryParse(_amount.text) ?? 0;
                      return Text("KES ${(val * _exchangeRate).toStringAsFixed(2)}", style: const TextStyle(fontSize: 28, color: Colors.red, fontWeight: FontWeight.bold));
                    },
                  ),
                  Text("1 USD = $_exchangeRate KES", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            TextField(
              controller: _phone, 
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: "M-Pesa Number", border: OutlineInputBorder(), prefixIcon: Icon(Icons.phone)),
            ),
            const SizedBox(height: 30),
            
            ElevatedButton(
              onPressed: _handleWithdrawal,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, 
                foregroundColor: Colors.white, 
                minimumSize: const Size(double.infinity, 50)
              ),
              child: const Text("Request Withdrawal"),
            )
          ],
        ),
      ),
    );
  }
}