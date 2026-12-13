class VoicePackPrompt {
  final int id;
  final String promptKey;
  final String scope;
  final String language;
  final String title;
  final String? audioFullUrl;
  final int? durationSec;
  final int version;

  const VoicePackPrompt({
    required this.id,
    required this.promptKey,
    required this.scope,
    required this.language,
    required this.title,
    this.audioFullUrl,
    this.durationSec,
    this.version = 1,
  });

  factory VoicePackPrompt.fromJson(Map<String, dynamic> json) {
    return VoicePackPrompt(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      promptKey: json['prompt_key']?.toString() ?? '',
      scope: json['scope']?.toString() ?? 'ui',
      language: json['language']?.toString() ?? 'fr',
      title: json['title']?.toString() ?? '',
      audioFullUrl: json['audio_full_url']?.toString(),
      durationSec: int.tryParse(json['duration_sec']?.toString() ?? ''),
      version: int.tryParse(json['version']?.toString() ?? '') ?? 1,
    );
  }
}
