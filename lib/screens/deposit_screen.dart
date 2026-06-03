
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class DepositScreen extends StatefulWidget {
  final String crNumber;
  const DepositScreen({super.key, required this.crNumber});

  @override
  DepositScreenState createState() => DepositScreenState();
}

class DepositScreenState extends State<DepositScreen> {
  final _amountController = TextEditingController();
  final _phoneController = TextEditingController();

  final double _exchangeRate = 136.01;
  final double _minUsd = 1.0;

  @override
  void dispose() {
    _amountController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _handleDeposit() async {
    final String amountStr = _amountController.text;
    final String phone = _phoneController.text;

    if (amountStr.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill in all fields")));
      return;
    }

    final phoneRegex = RegExp(r'^(?:254|\+254|0)(7\d{8})$');
    if (!phoneRegex.hasMatch(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Invalid M-Pesa number format")));
      return;
    }

    double amountKes = double.tryParse(amountStr) ?? 0;
    if ((amountKes / _exchangeRate) < _minUsd) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Amount is below 1 USD minimum")));
      return;
    }

    _initiateStkPush();
  }

  void _initiateStkPush() async {
    try {
      await ApiService.initiateDeposit(widget.crNumber, widget.crNumber, double.parse(_amountController.text), _phoneController.text);
      if (!mounted) return;
      showDialog(context: context, builder: (_) => const AlertDialog(title: Text("Success"), content: Text("STK Push sent to your phone.")));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Deposit Funds"), backgroundColor: Colors.green, foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text("Depositing to: ${widget.crNumber}", style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(controller: _amountController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Amount (KES)", border: OutlineInputBorder(), prefixIcon: Icon(Icons.money))),
            const SizedBox(height: 20),
            // ... (keep your existing Estimated Value card) ...
            TextField(controller: _phoneController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: "M-Pesa Number", border: OutlineInputBorder(), prefixIcon: Icon(Icons.phone))),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _handleDeposit,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 50)),
              child: const Text("Confirm and Pay")
            )
          ],
        ),
      ),
    );
  }
}