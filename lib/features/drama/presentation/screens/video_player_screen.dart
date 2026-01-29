import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../../../comment/presentation/widgets/comment_section.dart';
import '../../../history/presentation/providers/history_provider.dart';
import '../providers/drama_detail_provider.dart';
import '../widgets/video_player_controls.dart';

/// Video player screen
class VideoPlayerScreen extends ConsumerStatefulWidget {
  final String episodeId;

  const VideoPlayerScreen({super.key, required this.episodeId});

  @override
  ConsumerState<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends ConsumerState<VideoPlayerScreen> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _showControls = true;
  bool _isFullscreen = false;
  String? _error;

  Timer? _progressTimer;
  int _lastPosition = 0;
  bool _wasPlaying = false;
  bool _isDisposed = false;

  // Store notifier reference for safe disposal
  late final WatchHistoryNotifier _historyNotifier;

  @override
  void initState() {
    super.initState();
    _historyNotifier = ref.read(watchHistoryProvider.notifier);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    _isDisposed = true;
    _progressTimer?.cancel();
    _progressTimer = null;
    _recordProgressSync();
    _controller?.removeListener(_videoListener);
    _controller?.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  void _initializePlayer(String videoUrl, {Duration? initialPosition}) {
    if (_controller != null) return;

    final Map<String, String> headers = {
      // Ini wajib ada (KTP Anda)
      'Referer': 'https://drakorkita.stream/',

      // Ini opsional tapi SANGAT DISARANKAN (Biar server tidak curiga ini bot)
      'User-Agent':
          'Mozilla/5.0 (Linux; Android 6.0; Nexus 5 Build/MRA58N) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Mobile Safari/537.36',
    };

    _controller =
        VideoPlayerController.networkUrl(
            Uri.parse(videoUrl),
            httpHeaders: headers,
          )
          ..initialize()
              .then((_) {
                if (mounted) {
                  setState(() {
                    _isInitialized = true;
                  });

                  if (initialPosition != null &&
                      initialPosition > Duration.zero) {
                    _controller?.seekTo(initialPosition);
                  }

                  _controller?.play();
                  _startProgressRecording();
                }
              })
              .catchError((error) {
                if (mounted) {
                  setState(() {
                    _error = 'Gagal memuat video: $error';
                  });
                }
              });

    _controller?.addListener(_videoListener);
  }

  void _videoListener() {
    if (!mounted || _controller == null) return;

    final value = _controller!.value;
    final position = value.position.inSeconds;

    if (position != _lastPosition || value.isPlaying != _wasPlaying) {
      _lastPosition = position;
      _wasPlaying = value.isPlaying;
      setState(() {});
    }
  }

  void _startProgressRecording() {
    _progressTimer?.cancel();
    _progressTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      _recordProgress();
    });
  }

  void _recordProgressSync() {
    if (_controller == null || !_controller!.value.isInitialized) return;

    final position = _controller!.value.position.inSeconds;
    final duration = _controller!.value.duration.inSeconds;

    if (duration > 0) {
      final isFinished =
          position >= (duration - 30) || (position / duration) > 0.95;
      _historyNotifier.recordProgress(widget.episodeId, position, isFinished);
    }
  }

  Future<void> _recordProgress() async {
    if (_isDisposed) return;
    if (_controller == null || !_controller!.value.isInitialized) return;

    final position = _controller!.value.position.inSeconds;
    final duration = _controller!.value.duration.inSeconds;

    if (duration > 0) {
      final isFinished =
          position >= (duration - 30) || (position / duration) > 0.95;

      await _historyNotifier.recordProgress(
        widget.episodeId,
        position,
        isFinished,
      );
    }
  }

  void _togglePlayPause() {
    if (_controller == null) return;
    if (_controller!.value.isPlaying) {
      _controller!.pause();
    } else {
      _controller!.play();
    }
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });

    if (_showControls) {
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted && _controller?.value.isPlaying == true) {
          setState(() => _showControls = false);
        }
      });
    }
  }

  void _seekTo(Duration position) {
    _controller?.seekTo(position);
  }

  void _toggleFullscreen() {
    setState(() {
      _isFullscreen = !_isFullscreen;
    });

    if (_isFullscreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
        DeviceOrientation.portraitUp,
      ]);
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    }
  }

  void _onBack() {
    if (_isFullscreen) {
      _toggleFullscreen();
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final episodeAsync = ref.watch(episodeDetailProvider(widget.episodeId));
    final progressAsync = ref.watch(episodeProgressProvider(widget.episodeId));

    return Scaffold(
      backgroundColor: Colors.black,
      body: episodeAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (error, stack) => CustomErrorWidget(
          message: error.toString(),
          onRetry: () =>
              ref.invalidate(episodeDetailProvider(widget.episodeId)),
        ),
        data: (episode) {
          if (episode.videoUrl.isNotEmpty) {
            progressAsync.when(
              data: (history) {
                Duration? initialPos;
                if (history != null && history.watchedDuration > 0) {
                  initialPos = Duration(seconds: history.watchedDuration);
                }
                _initializePlayer(
                  episode.videoUrl,
                  initialPosition: initialPos,
                );
              },
              loading: () {}, // Handled by next check or wait
              error: (_, _) {
                _initializePlayer(episode.videoUrl);
              },
            );
          }

          if (progressAsync.isLoading && _controller == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (_error != null) {
            return CustomErrorWidget(
              message: _error!,
              onRetry: () {
                setState(() {
                  _error = null;
                  _controller?.dispose();
                  _controller = null;
                });
                _initializePlayer(episode.videoUrl);
              },
            );
          }

          final videoPlayerControls = VideoPlayerControls(
            controller: _controller,
            isInitialized: _isInitialized,
            showControls: _showControls,
            isFullscreen: _isFullscreen,
            title: episode.title,
            episodeNumber: episode.episodeNumber.toString(),
            onPlayPause: _togglePlayPause,
            onToggleControls: _toggleControls,
            onSeek: _seekTo,
            onFullscreen: _toggleFullscreen,
            onBack: _onBack,
          );

          final videoPlayerWidget = GestureDetector(
            onTap: _toggleControls,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Center(
                  child: _isInitialized
                      ? AspectRatio(
                          aspectRatio: _controller!.value.aspectRatio,
                          child: VideoPlayer(_controller!),
                        )
                      : const CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                ),
                videoPlayerControls,
              ],
            ),
          );

          if (_isFullscreen) {
            return videoPlayerWidget;
          }

          return SafeArea(
            child: Column(
              children: [
                AspectRatio(aspectRatio: 16 / 9, child: videoPlayerWidget),
                Expanded(child: CommentSection(episodeId: widget.episodeId)),
              ],
            ),
          );
        },
      ),
    );
  }
}
