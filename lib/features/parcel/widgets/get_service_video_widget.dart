import 'package:flutter/material.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:video_player/video_player.dart';

class GetServiceVideoWidget extends StatefulWidget {
  final String youtubeVideoUrl;
  final String fileVideoUrl;
  const GetServiceVideoWidget({super.key, required this.youtubeVideoUrl, required this.fileVideoUrl});

  @override
  State<GetServiceVideoWidget> createState() => _GetServiceVideoWidgetState();
}

class _GetServiceVideoWidgetState extends State<GetServiceVideoWidget> {

  VideoPlayerController? _videoPlayerController;
  YoutubePlayerController? _youtubeController;
  bool _isYoutubeVideo = false;

  @override
  void initState() {
    super.initState();

    String mediaUrl = widget.youtubeVideoUrl;
    final String? videoId = YoutubePlayerController.convertUrlToId(mediaUrl);
    if(videoId != null && videoId.isNotEmpty) {
      _isYoutubeVideo = true;
      _youtubeController = YoutubePlayerController.fromVideoId(
        videoId: videoId,
        autoPlay: true,
        params: const YoutubePlayerParams(mute: true),
      );
    } else if(widget.fileVideoUrl.isNotEmpty){
      _isYoutubeVideo = false;
      configureForMp4(widget.fileVideoUrl);
    }
  }

  void configureForMp4(String videoUrl) {
    _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(videoUrl))
      ..initialize().then((_) {
        if (mounted) {
          setState(() {});
        }
      });
    _videoPlayerController?.play();
    _videoPlayerController?.setVolume(0);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && _videoPlayerController != null) {
        _videoPlayerController?.pause();
        _videoPlayerController?.setVolume(1);
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _youtubeController?.close();
    _videoPlayerController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isYoutubeVideo && _youtubeController != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
        child: YoutubePlayer(controller: _youtubeController!),
      );
    } else if (!_isYoutubeVideo && _videoPlayerController != null) {
      return Stack(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
          child: _videoPlayerController!.value.isInitialized ? AspectRatio(
            aspectRatio: _videoPlayerController!.value.aspectRatio,
            child: VideoPlayer(_videoPlayerController!),
          ) : const SizedBox(),
        ),

        _videoPlayerController!.value.isInitialized ? Positioned(bottom: Dimensions.paddingSizeSmall, left: Dimensions.paddingSizeLarge,
          child: InkWell(
            onTap: (){
              if (mounted) {
                setState(() {
                  _videoPlayerController!.value.isPlaying ? _videoPlayerController!.pause() : _videoPlayerController!.play();
                });
              }
            },
            child: Icon(_videoPlayerController!.value.isPlaying ? Icons.pause : Icons.play_arrow, size: 34),
          ),
        ) : const SizedBox(),
      ]);
    }
    return const SizedBox();
  }
}
// SUMMARY
// Parcel "how it works" video. Plays a YouTube link muted with player controls, or falls
// back to an uploaded MP4 that previews briefly and then waits for the user to play it.
