import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/classifieds/controllers/classifieds_controller.dart';
import 'package:sixam_mart/features/classifieds/domain/models/classified_model.dart';
import 'package:sixam_mart/features/classifieds/screens/classified_create_screen.dart';
import 'package:sixam_mart/features/classifieds/screens/classified_detail_screen.dart';
import 'package:sixam_mart/features/voice_pack/widgets/voice_speaker_button.dart';

class ClassifiedsScreen extends StatefulWidget {
  const ClassifiedsScreen({super.key});

  @override
  State<ClassifiedsScreen> createState() => _ClassifiedsScreenState();
}

class _ClassifiedsScreenState extends State<ClassifiedsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final List<Map<String, String>> _verticals = const [
    {'key': '', 'label': 'All'},
    {'key': 'classifieds', 'label': 'Classifieds'},
    {'key': 'cars', 'label': 'Cars'},
    {'key': 'housing', 'label': 'Housing'},
  ];

  @override
  void initState() {
    super.initState();
    final ctrl = Get.find<ClassifiedsController>();
    ctrl.loadCategories();
    ctrl.loadListings();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text('classifieds'.tr),
            const SizedBox(width: 6),
            const VoiceSpeakerButton(promptKey: 'nav.classifieds'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.to(() => const ClassifiedCreateScreen()),
        icon: const Icon(Icons.add_a_photo_outlined),
        label: Text('sell_item'.tr),
      ),
      body: GetBuilder<ClassifiedsController>(
        builder: (controller) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchCtrl,
                  onSubmitted: (val) => controller.loadListings(
                    verticalType: controller.selectedVertical,
                    categoryId: controller.selectedCategoryId,
                    search: val,
                  ),
                  decoration: InputDecoration(
                    hintText: 'search'.tr,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.mic_none_rounded),
                      onPressed: () => controller.loadListings(
                        verticalType: controller.selectedVertical,
                        search: _searchCtrl.text,
                      ),
                    ),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _verticals.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, index) {
                    final item = _verticals[index];
                    final String key = item['key']!;
                    final bool selected = (controller.selectedVertical ?? '') == key;
                    return ChoiceChip(
                      label: Text(item['label']!),
                      selected: selected,
                      onSelected: (_) => controller.loadListings(
                        verticalType: key.isEmpty ? null : key,
                        search: _searchCtrl.text,
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                child: controller.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : controller.listings.isEmpty
                        ? Center(child: Text('no_data_found'.tr))
                        : GridView.builder(
                            padding: const EdgeInsets.all(16),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 0.72,
                            ),
                            itemCount: controller.listings.length,
                            itemBuilder: (_, index) {
                              final ClassifiedListingModel listing = controller.listings[index];
                              return _ListingCard(
                                listing: listing,
                                onTap: () => Get.to(() => ClassifiedDetailScreen(listing: listing)),
                              );
                            },
                          ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  final ClassifiedListingModel listing;
  final VoidCallback onTap;

  const _ListingCard({required this.listing, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final String? cover = listing.imagesFullUrl.isNotEmpty ? listing.imagesFullUrl.first : null;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (cover != null)
                    Image.network(cover, fit: BoxFit.cover)
                  else
                    Container(
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.image_outlined, size: 40, color: Colors.grey),
                    ),
                  if (listing.isBoosted)
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade700,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('TOP', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  if (listing.voiceNoteFullUrl != null)
                    const Positioned(
                      bottom: 6,
                      right: 6,
                      child: CircleAvatar(
                        radius: 13,
                        backgroundColor: Colors.black54,
                        child: Icon(Icons.mic, size: 14, color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${listing.price.toStringAsFixed(0)} FCFA',
                    style: TextStyle(fontWeight: FontWeight.w800, color: Theme.of(context).primaryColor),
                  ),
                  const SizedBox(height: 2),
                  Text(listing.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                  if (listing.isNegotiable)
                    Text('negotiable'.tr, style: const TextStyle(fontSize: 11, color: Colors.green)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
