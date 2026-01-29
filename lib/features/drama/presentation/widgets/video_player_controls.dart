import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../../core/theme/app_colors.dart';

class VideoPlayerControls extends StatelessWidget {
  final VideoPlayerController? controller;
  final bool isInitialized;
  final bool showControls;
  final bool isFullscreen;
  final String title;
  final String episodeNumber;
  final VoidCallback onPlayPause;
  final VoidCallback onToggleControls;
  final Function(Duration) onSeek;
  final VoidCallback onFullscreen;
  final VoidCallback onBack;

  const VideoPlayerControls({
    super.key,
    required this.controller,
    required this.isInitialized,
    required this.showControls,
    required this.isFullscreen,
    required this.title,
    required this.episodeNumber,
    required this.onPlayPause,
    required this.onToggleControls,
    required this.onSeek,
    required this.onFullscreen,
    required this.onBack,
  });

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    if (!showControls) return const SizedBox.shrink();

    return AnimatedOpacity(
      opacity: showControls ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300),
      child: Container(
        color: Colors.black.withValues(alpha: 0.5),
        child: Column(
          children: [
            // Top bar
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: onBack,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ep $episodeNumber',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Center controls
            Expanded(
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Rewind 10s
                    IconButton(
                      icon: const Icon(
                        Iconsax.backward,
                        color: Colors.white,
                        size: 36,
                      ),
                      onPressed: () {
                        final current =
                            controller?.value.position ?? Duration.zero;
                        onSeek(current - const Duration(seconds: 10));
                      },
                    ),
                    const SizedBox(width: 32),

                    // Play/Pause or Buffering
                    if (controller?.value.isBuffering == true)
                      const SizedBox(
                        width: 56,
                        height: 56,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 4,
                        ),
                      )
                    else
                      IconButton(
                        icon: Icon(
                          controller?.value.isPlaying == true
                              ? Iconsax.pause
                              : Iconsax.play,
                          color: Colors.white,
                          size: 56,
                        ),
                        onPressed: onPlayPause,
                      ),
                    const SizedBox(width: 32),

                    // Forward 10s
                    IconButton(
                      icon: const Icon(
                        Iconsax.forward,
                        color: Colors.white,
                        size: 36,
                      ),
                      onPressed: () {
                        final current =
                            controller?.value.position ?? Duration.zero;
                        onSeek(current + const Duration(seconds: 10));
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Bottom bar with progress
            SafeArea(
              top: false,
              child: Column(
                children: [
                  // Progress bar with buffering
                  if (isInitialized)
                    SizedBox(
                      height: 20,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Buffering progress (white line)
                          Container(
                            height: 4,
                            padding: const EdgeInsets.only(left: 16, right: 16),
                            child: VideoProgressIndicator(
                              controller!,
                              allowScrubbing: false,
                              colors: VideoProgressColors(
                                playedColor: Colors.transparent,
                                bufferedColor: Colors.white.withValues(
                                  alpha: 0.5,
                                ),
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.2,
                                ),
                              ),
                              padding: EdgeInsets.zero,
                            ),
                          ),

                          // Seek bar (slider)
                          SliderTheme(
                            data: SliderThemeData(
                              activeTrackColor: AppColors.primary,
                              inactiveTrackColor: Colors.transparent,
                              thumbColor: AppColors.primary,
                              trackHeight: 4,
                              trackShape: const RectangularSliderTrackShape(),
                              thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 6,
                              ),
                              overlayShape: const RoundSliderOverlayShape(
                                overlayRadius: 14,
                              ),
                            ),
                            child: Slider(
                              value: controller!.value.position.inSeconds
                                  .toDouble(),
                              min: 0,
                              max: controller!.value.duration.inSeconds
                                  .toDouble(),
                              onChanged: (value) {
                                onSeek(Duration(seconds: value.toInt()));
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Time and controls
                  Padding(
                    padding: const EdgeInsets.only(left: 16, right: 16),
                    child: Row(
                      children: [
                        Text(
                          isInitialized
                              ? _formatDuration(controller!.value.position)
                              : '00:00',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                        const Text(
                          ' / ',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        Text(
                          isInitialized
                              ? _formatDuration(controller!.value.duration)
                              : '00:00',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                        const Spacer(),

                        // Fullscreen toggle
                        IconButton(
                          icon: Icon(
                            isFullscreen
                                ? Iconsax.maximize_2
                                : Iconsax.maximize_3,
                            color: Colors.white,
                          ),
                          onPressed: onFullscreen,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
