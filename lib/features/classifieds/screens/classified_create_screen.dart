import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/classifieds/controllers/classifieds_controller.dart';
import 'package:sixam_mart/features/classifieds/domain/models/classified_model.dart';

class ClassifiedCreateScreen extends StatefulWidget {
  const ClassifiedCreateScreen({super.key});

  @override
  State<ClassifiedCreateScreen> createState() => _ClassifiedCreateScreenState();
}

class _ClassifiedCreateScreenState extends State<ClassifiedCreateScreen> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _priceCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();
  final Map<String, dynamic> _attrValues = {};

  ClassifiedCategoryModel? _selectedCategory;
  bool _isNegotiable = true;
  String _condition = 'used';

  @override
  void dispose() {
    _titleCtrl.dispose();
    _priceCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('sell_item'.tr)),
      body: GetBuilder<ClassifiedsController>(
        builder: (controller) {
          final cats = controller.categories;
          _selectedCategory ??= cats.isNotEmpty ? cats.first : null;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DropdownButtonFormField<ClassifiedCategoryModel>(
                initialValue: _selectedCategory,
                decoration: InputDecoration(labelText: 'categories'.tr, border: const OutlineInputBorder()),
                items: cats.map((c) => DropdownMenuItem(value: c, child: Text(c.name))).toList(),
                onChanged: (val) => setState(() {
                  _selectedCategory = val;
                  _attrValues.clear();
                }),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _titleCtrl,
                decoration: InputDecoration(labelText: 'item_title_label'.tr, border: const OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _priceCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'price_fcfa_label'.tr, border: const OutlineInputBorder()),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('negotiable'.tr),
                value: _isNegotiable,
                onChanged: (val) => setState(() => _isNegotiable = val),
              ),
              Wrap(
                spacing: 8,
                children: [
                  ('new', 'cond_new'.tr),
                  ('used', 'cond_used'.tr),
                  ('refurbished', 'cond_refurbished'.tr),
                ]
                    .map((entry) => ChoiceChip(
                          label: Text(entry.$2),
                          selected: _condition == entry.$1,
                          onSelected: (_) => setState(() => _condition = entry.$1),
                        ))
                    .toList(),
              ),
              if (_selectedCategory != null && _selectedCategory!.attributes.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('details_label'.tr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 8),
                ..._selectedCategory!.attributes.map(_buildDynamicField),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: InputDecoration(labelText: 'description_opt'.tr, border: const OutlineInputBorder()),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: controller.isSubmitting || _selectedCategory == null
                    ? null
                    : () async {
                        final double price = double.tryParse(_priceCtrl.text.trim()) ?? 0;
                        final bool ok = await controller.createListing(
                          categoryId: _selectedCategory!.id,
                          title: _titleCtrl.text.trim(),
                          price: price,
                          isNegotiable: _isNegotiable,
                          condition: _condition,
                          description: _descCtrl.text.trim(),
                          attributes: _attrValues,
                        );
                        if (ok && context.mounted) {
                          Get.back();
                        }
                      },
                child: controller.isSubmitting
                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text('publish_btn'.tr),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDynamicField(ClassifiedAttributeModel attr) {
    if (attr.fieldType == 'select' && attr.options.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: DropdownButtonFormField<String>(
          decoration: InputDecoration(labelText: attr.name, border: const OutlineInputBorder()),
          items: attr.options.map((opt) => DropdownMenuItem(value: opt, child: Text(opt))).toList(),
          onChanged: (val) => _attrValues[attr.fieldKey] = val,
        ),
      );
    }

    if (attr.fieldType == 'boolean') {
      return SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(attr.name),
        value: _attrValues[attr.fieldKey] == true,
        onChanged: (val) => setState(() => _attrValues[attr.fieldKey] = val),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        keyboardType: attr.fieldType == 'number' ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(labelText: attr.name, border: const OutlineInputBorder()),
        onChanged: (val) => _attrValues[attr.fieldKey] = val,
      ),
    );
  }
}
