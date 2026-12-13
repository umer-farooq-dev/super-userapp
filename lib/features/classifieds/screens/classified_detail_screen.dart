import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sixam_mart/features/classifieds/domain/models/classified_model.dart';
import 'package:sixam_mart/util/app_constants.dart';

class ClassifiedDetailScreen extends StatefulWidget {
  final ClassifiedListingModel listing;
  const ClassifiedDetailScreen({super.key, required this.listing});

  @override
  State<ClassifiedDetailScreen> createState() => _ClassifiedDetailScreenState();
}

class _ClassifiedDetailScreenState extends State<ClassifiedDetailScreen> {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggleVoice() async {
    final String? url = widget.listing.voiceNoteFullUrl;
    if (url == null || url.isEmpty) return;
    if (_isPlaying) {
      await _player.stop();
      setState(() => _isPlaying = false);
      return;
    }
    setState(() => _isPlaying = true);
    await _player.play(UrlSource(url));
    _player.onPlayerComplete.first.then((_) {
      if (mounted) setState(() => _isPlaying = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.listing;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => SharePlus.instance.share(
              ShareParams(text: '${l.title} - ${l.price.toStringAsFixed(0)} FCFA\n${AppConstants.baseUrl}/v/${l.id}'),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (l.imagesFullUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(l.imagesFullUrl.first, height: 240, fit: BoxFit.cover),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                '${l.price.toStringAsFixed(0)} FCFA',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Theme.of(context).primaryColor),
              ),
              const SizedBox(width: 8),
              if (l.isNegotiable)
                Chip(label: Text('negotiable'.tr), backgroundColor: Colors.green.shade50),
            ],
          ),
          const SizedBox(height: 6),
          Text(l.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          if (l.voiceNoteFullUrl != null) ...[
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _toggleVoice,
              icon: Icon(_isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded),
              label: Text(_isPlaying ? 'Stop Voice Note' : 'Listen Voice Note'),
            ),
          ],
          if (l.attributesJson.isNotEmpty) ...[
            const SizedBox(height: 16),
            ...l.attributesJson.entries.map(
              (e) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(e.key.replaceAll('_', ' ').toUpperCase(), style: const TextStyle(fontSize: 12, color: Colors.grey)),
                trailing: Text(e.value.toString(), style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
          ],
          if (l.description != null && l.description!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(l.description!),
          ],
        ],
      ),
    );
  }
}
