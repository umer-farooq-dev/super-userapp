import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/monetization/controllers/monetization_controller.dart';

class BoostAndKycScreen extends StatefulWidget {
  final String? boostTargetType;
  final int? boostTargetId;

  const BoostAndKycScreen({
    super.key,
    this.boostTargetType,
    this.boostTargetId,
  });

  @override
  State<BoostAndKycScreen> createState() => _BoostAndKycScreenState();
}

class _BoostAndKycScreenState extends State<BoostAndKycScreen> {
  final TextEditingController _bizCtrl = TextEditingController();
  final TextEditingController _docNoCtrl = TextEditingController();
  String _docType = 'cnib';

  @override
  void initState() {
    super.initState();
    final ctrl = Get.find<MonetizationController>();
    ctrl.loadPackages();
    ctrl.loadKycStatus();
  }

  @override
  void dispose() {
    _bizCtrl.dispose();
    _docNoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Boost & Verification'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Boost Listing'),
              Tab(text: 'Seller KYC'),
            ],
          ),
        ),
        body: GetBuilder<MonetizationController>(
          builder: (ctrl) {
            return TabBarView(
              children: [
                ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: ctrl.packages.length,
                  itemBuilder: (_, i) {
                    final pkg = ctrl.packages[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFFEF3C7),
                          child: Icon(Icons.rocket_launch_rounded, color: Color(0xFFD97706)),
                        ),
                        title: Text(pkg.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${pkg.durationHours}h top placement'),
                        trailing: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF10B981), foregroundColor: Colors.white),
                          onPressed: widget.boostTargetType == null || widget.boostTargetId == null || ctrl.isLoading
                              ? null
                              : () => ctrl.purchaseBoost(
                                    packageId: pkg.id,
                                    targetType: widget.boostTargetType!,
                                    targetId: widget.boostTargetId!,
                                  ),
                          child: Text('${pkg.priceXof.toStringAsFixed(0)} FCFA'),
                        ),
                      ),
                    );
                  },
                ),
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (ctrl.isVerified)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFF10B981)),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.verified_rounded, color: Color(0xFF059669), size: 32),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text('Verified Seller Badge Active',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF065F46))),
                            ),
                          ],
                        ),
                      )
                    else ...[
                      if (ctrl.kyc != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text('Current Status: ${ctrl.kyc!.status.toUpperCase()}',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
                        ),
                      TextField(
                        controller: _bizCtrl,
                        decoration: const InputDecoration(labelText: 'Business Name (Optional)', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _docType,
                        decoration: const InputDecoration(labelText: 'Document Type', border: OutlineInputBorder()),
                        items: const [
                          DropdownMenuItem(value: 'cnib', child: Text('CNIB (Burkina Faso ID)')),
                          DropdownMenuItem(value: 'passport', child: Text('Passport')),
                          DropdownMenuItem(value: 'rccm', child: Text('RCCM (Business Registration)')),
                        ],
                        onChanged: (v) => setState(() => _docType = v ?? 'cnib'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _docNoCtrl,
                        decoration: const InputDecoration(labelText: 'Document Number', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 18),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF10B981), foregroundColor: Colors.white),
                        onPressed: ctrl.isLoading
                            ? null
                            : () => ctrl.submitKyc(
                                  documentType: _docType,
                                  documentNumber: _docNoCtrl.text.trim(),
                                  businessName: _bizCtrl.text.trim().isEmpty ? null : _bizCtrl.text.trim(),
                                ),
                        child: const Text('Submit KYC for Verification'),
                      ),
                    ],
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
