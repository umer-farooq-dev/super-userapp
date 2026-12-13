import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sixam_mart/features/payment/controllers/escrow_controller.dart';
import 'package:sixam_mart/features/payment/domain/models/escrow_model.dart';

class EscrowOtpScreen extends StatelessWidget {
  final EscrowTransactionModel escrow;

  const EscrowOtpScreen({super.key, required this.escrow});

  void _showDisputeDialog(BuildContext context) {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Open Dispute'),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Describe the issue',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              final reason = reasonCtrl.text.trim();
              if (reason.isEmpty) return;
              if (Get.isRegistered<EscrowController>()) {
                await Get.find<EscrowController>().openDispute(escrow.id, reason);
              }
              if (context.mounted) Get.back();
            },
            child: const Text('Submit', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isHeld = escrow.status == 'held';
    return Scaffold(
      appBar: AppBar(title: Text('escrow_protected'.tr)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF10B981)),
            ),
            child: Column(
              children: [
                Text(
                  escrow.status.toUpperCase(),
                  style: const TextStyle(color: Color(0xFF065F46), fontWeight: FontWeight.w800, letterSpacing: 1),
                ),
                const SizedBox(height: 6),
                Text(
                  '${escrow.amount.toStringAsFixed(0)} FCFA',
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 4),
                Text('Gateway: ${escrow.gateway}', style: const TextStyle(color: Colors.black54)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Center(
            child: Text('Delivery OTP (Give to Rider after inspection)', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              escrow.deliveryOtp,
              style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w900, letterSpacing: 14, color: Color(0xFF065F46)),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: QrImageView(
                data: 'superapp://escrow/${escrow.id}/${escrow.deliveryOtp}',
                size: 190,
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (isHeld)
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.redAccent,
                side: const BorderSide(color: Colors.redAccent),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () => _showDisputeDialog(context),
              icon: const Icon(Icons.report_problem_outlined),
              label: const Text('Report Issue / Open Dispute'),
            ),
        ],
      ),
    );
  }
}
