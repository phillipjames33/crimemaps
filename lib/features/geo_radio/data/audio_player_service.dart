import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../roots_streams/domain/roots_models.dart';
import '../domain/track_model.dart';

part 'audio_player_service.g.dart';

/// Distinguishes full-length Indie Radio / Podcast streams from 30-second
/// Roots & Streams CDN previews so preview completion never advances the
/// Indie Radio queue.
enum PlaybackSource {
  indie,
  preview,
}

/// Immutable playback state for Roots & Streams 30-second CDN previews.
@immutable
class PreviewPlaybackState {
  const PreviewPlaybackState({
    this.activeTrack,
    this.queue = const <PreviewTrack>[],
    this.queueIndex = -1,
    this.position = Duration.zero,
    this.duration = const Duration(seconds: 30),
    this.isPlaying = false,
    this.hasFinished = false,
    this.canResumeIndie = false,
    this.resumeIndieTrack,
    this.resumeIndiePosition = Duration.zero,
  });

  final PreviewTrack? activeTrack;
  final List<PreviewTrack> queue;
  final int queueIndex;
  final Duration position;
  final Duration duration;
  final bool isPlaying;
  final bool hasFinished;
  final bool canResumeIndie;
  final IndieTrack? resumeIndieTrack;
  final Duration resumeIndiePosition;

  /// True when the mini-player should display Roots Preview mode.
  bool get isActiveMode => activeTrack != null;

  /// Remaining preview time clamped to non-negative duration.
  Duration get remaining {
    final diff = duration - position;
    return diff.isNegative ? Duration.zero : diff;
  }

  /// True in the final 5 seconds of a preview clip (triggers cyan -> amber ring).
  bool get isFinalFiveSeconds =>
      duration > Duration.zero && remaining <= const Duration(seconds: 5);

  bool get hasNext => queueIndex >= 0 && queueIndex + 1 < queue.length;
  bool get hasPrevious => queueIndex > 0;

  PreviewPlaybackState copyWith({
    PreviewTrack? activeTrack,
    bool clearActiveTrack = false,
    List<PreviewTrack>? queue,
    int? queueIndex,
    Duration? position,
    Duration? duration,
    bool? isPlaying,
    bool? hasFinished,
    bool? canResumeIndie,
    IndieTrack? resumeIndieTrack,
    bool clearResumeIndieTrack = false,
    Duration? resumeIndiePosition,
  }) {
    return PreviewPlaybackState(
      activeTrack: clearActiveTrack ? null : (activeTrack ?? this.activeTrack),
      queue: queue ?? this.queue,
      queueIndex: queueIndex ?? this.queueIndex,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      isPlaying: isPlaying ?? this.isPlaying,
      hasFinished: hasFinished ?? this.hasFinished,
      canResumeIndie: canResumeIndie ?? this.canResumeIndie,
      resumeIndieTrack: clearResumeIndieTrack
          ? null
          : (resumeIndieTrack ?? this.resumeIndieTrack),
      resumeIndiePosition: resumeIndiePosition ?? this.resumeIndiePosition,
    );
  }
}

/// `audio_service` handler that exposes the shared `just_audio` player to
/// lock-screen / notification controls with background playback metadata.
class CrimeMapsAudioHandler extends BaseAudioHandler with SeekHandler {
  CrimeMapsAudioHandler(
    this._player, {
    this.onSkipNext,
    this.onSkipPrevious,
  }) {
    _eventSub = _player.playbackEventStream.listen(
      _broadcastState,
      onError: (Object error, StackTrace stackTrace) {},
    );
  }

  final AudioPlayer _player;
  final void Function()? onSkipNext;
  final void Function()? onSkipPrevious;
  StreamSubscription<PlaybackEvent>? _eventSub;

  static const Map<ProcessingState, AudioProcessingState> _processingMap =
      <ProcessingState, AudioProcessingState>{
    ProcessingState.idle: AudioProcessingState.idle,
    ProcessingState.loading: AudioProcessingState.loading,
    ProcessingState.buffering: AudioProcessingState.buffering,
    ProcessingState.ready: AudioProcessingState.ready,
    ProcessingState.completed: AudioProcessingState.completed,
  };

  void publishMediaItem(MediaItem item) => mediaItem.add(item);

  void _broadcastState(PlaybackEvent event) {
    final playing = _player.playing;
    playbackState.add(
      playbackState.value.copyWith(
        controls: <MediaControl>[
          MediaControl.skipToPrevious,
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.skipToNext,
        ],
        systemActions: const <MediaAction>{MediaAction.seek},
        androidCompactActionIndices: const <int>[0, 1, 2],
        processingState:
            _processingMap[_player.processingState] ?? AudioProcessingState.idle,
        playing: playing,
        updatePosition: _player.position,
        bufferedPosition: _player.bufferedPosition,
        speed: _player.speed,
      ),
    );
  }

  @override
  Future<void> play() async {
    unawaited(_player.play());
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> skipToNext() async => onSkipNext?.call();

  @override
  Future<void> skipToPrevious() async => onSkipPrevious?.call();

  @override
  Future<void> stop() async {
    await _player.stop();
    await _eventSub?.cancel();
    _eventSub = null;
    await super.stop();
  }
}

/// Clean wrapper around `just_audio` + `audio_service`.
///
/// When the platform audio channels are unavailable (unit tests, headless CI,
/// desktop without plugins) the service transparently degrades to a
/// state-only simulation so UI and controller logic keep working.
class AudioPlayerService {
  AudioPlayerService({bool headless = false}) : _forceHeadless = headless;

  /// Service that never touches platform channels (tests / demos).
  AudioPlayerService.headless() : _forceHeadless = true;

  static bool _backgroundInitialized = false;

  /// Volume used while a camera-zone chime is playing.
  static const double duckedVolume = 0.25;
  static const double normalVolume = 1.0;

  final bool _forceHeadless;
  AudioPlayer? _player;
  CrimeMapsAudioHandler? _handler;
  bool _platformFailed = false;
  bool _disposed = false;

  final List<StreamSubscription<dynamic>> _subscriptions =
      <StreamSubscription<dynamic>>[];

  final StreamController<Duration> _positionController =
      StreamController<Duration>.broadcast();
  final StreamController<Duration?> _durationController =
      StreamController<Duration?>.broadcast();
  final StreamController<bool> _playingController =
      StreamController<bool>.broadcast();
  final StreamController<void> _completedController =
      StreamController<void>.broadcast();
  final StreamController<void> _previewCompletedController =
      StreamController<void>.broadcast();
  final StreamController<PlaybackSource> _sourceController =
      StreamController<PlaybackSource>.broadcast();
  final StreamController<void> _skipNextController =
      StreamController<void>.broadcast();
  final StreamController<void> _skipPreviousController =
      StreamController<void>.broadcast();
  final StreamController<double> _volumeController =
      StreamController<double>.broadcast();

  PlaybackSource _currentSource = PlaybackSource.indie;
  bool _playing = false;
  Duration _position = Duration.zero;
  Duration? _duration;
  double _volume = normalVolume;
  Timer? _duckHoldTimer;
  Timer? _duckRampTimer;

  /// True when playback is simulated (no platform audio channel).
  bool get isHeadless => _forceHeadless || _platformFailed;
  PlaybackSource get currentSource => _currentSource;
  bool get isPlaying => _playing;
  Duration get position => _position;
  Duration? get duration => _duration;
  double get volume => _volume;

  Stream<PlaybackSource> get sourceStream => _sourceController.stream;
  Stream<Duration> get positionStream => _positionController.stream;
  Stream<Duration?> get durationStream => _durationController.stream;
  Stream<bool> get playingStream => _playingController.stream;

  /// Emits when the current Indie Radio / Podcast track finishes naturally.
  Stream<void> get completedStream => _completedController.stream;

  /// Emits when the current 30s Roots preview clip finishes naturally.
  Stream<void> get previewCompletedStream =>
      _previewCompletedController.stream;

  /// Emitted by lock-screen / notification "next" controls.
  Stream<void> get skipNextStream => _skipNextController.stream;
  Stream<void> get skipPreviousStream => _skipPreviousController.stream;
  Stream<double> get volumeStream => _volumeController.stream;

  /// Explicitly updates the active playback source channel.
  void setPlaybackSource(PlaybackSource source) => _setSource(source);

  /// Loads [track] (with background playback metadata) and starts playback.
  Future<void> playTrack(IndieTrack track) =>
      playTrackAt(track, position: Duration.zero);

  /// Loads [track], optionally seeks to [position], and starts Indie playback.
  Future<void> playTrackAt(
    IndieTrack track, {
    Duration position = Duration.zero,
  }) async {
    if (_disposed) return;
    _setSource(PlaybackSource.indie);
    _setPosition(position);
    _setDuration(Duration(seconds: track.durationSec));

    if (!isHeadless) {
      try {
        final player = await _ensurePlayer();
        final item = MediaItem(
          id: track.id,
          title: track.title,
          artist: track.artistName,
          album: '${track.cityName}, ${track.stateCode}',
          genre: track.genre,
          duration: Duration(seconds: track.durationSec),
          artUri: track.coverArtUrl.isEmpty
              ? null
              : Uri.tryParse(track.coverArtUrl),
        );
        _handler?.publishMediaItem(item);
        final loaded = await player.setUrl(track.audioUrl);
        if (loaded != null) _setDuration(loaded);
        if (position > Duration.zero) {
          await player.seek(position);
        }
        _setPlaying(true);
        unawaited(player.play());
        return;
      } catch (_) {
        _platformFailed = true;
      }
    }
    _setPlaying(true);
  }

  /// Streams a 30-second Roots preview directly from provider CDN (zero proxy).
  ///
  /// Switches [currentSource] to [PlaybackSource.preview] before touching the
  /// player so Indie Radio queue state and auto-advance are completely isolated.
  Future<void> playPreview(
    PreviewTrack track, {
    Duration fallbackDuration = const Duration(seconds: 30),
  }) async {
    if (_disposed) return;
    _setSource(PlaybackSource.preview);
    _setPosition(Duration.zero);
    _setDuration(fallbackDuration);

    final url = (track.previewUrl ?? '').trim();
    if (!isHeadless && url.isNotEmpty) {
      try {
        final player = await _ensurePlayer();
        final art = (track.artworkUrl ?? '').trim();
        final item = MediaItem(
          id: track.id,
          title: track.title,
          artist: track.artistName,
          album: track.albumTitle ?? track.attributionLabel,
          duration: fallbackDuration,
          artUri: art.isEmpty ? null : Uri.tryParse(art),
        );
        _handler?.publishMediaItem(item);
        final loaded = await player.setUrl(url);
        if (loaded != null && loaded > Duration.zero) {
          _setDuration(loaded);
        }
        _setPlaying(true);
        unawaited(player.play());
        return;
      } catch (_) {
        _platformFailed = true;
      }
    }
    _setPlaying(true);
  }

  Future<void> resume() async {
    if (_disposed) return;
    if (!isHeadless) {
      try {
        unawaited(_player?.play());
      } catch (_) {
        _platformFailed = true;
      }
    }
    _setPlaying(true);
  }

  Future<void> pause() async {
    if (_disposed) return;
    if (!isHeadless) {
      try {
        await _player?.pause();
      } catch (_) {
        _platformFailed = true;
      }
    }
    _setPlaying(false);
  }

  Future<void> stop() async {
    if (_disposed) return;
    if (!isHeadless) {
      try {
        await _player?.stop();
      } catch (_) {
        _platformFailed = true;
      }
    }
    _setPlaying(false);
    _setPosition(Duration.zero);
  }

  Future<void> seek(Duration position) async {
    if (_disposed) return;
    if (!isHeadless) {
      try {
        await _player?.seek(position);
      } catch (_) {
        _platformFailed = true;
      }
    }
    _setPosition(position);
  }

  /// Briefly ducks music volume to 0.25 for the camera-zone chime, then
  /// smoothly restores it to full volume.
  void duckForCameraChime({
    Duration hold = const Duration(milliseconds: 1200),
    Duration rampDuration = const Duration(milliseconds: 400),
  }) {
    if (_disposed) return;
    _duckHoldTimer?.cancel();
    _duckRampTimer?.cancel();
    _applyVolume(duckedVolume);

    _duckHoldTimer = Timer(hold, () {
      const steps = 8;
      final stepDuration = Duration(
        microseconds: (rampDuration.inMicroseconds / steps).round(),
      );
      var step = 0;
      _duckRampTimer = Timer.periodic(stepDuration, (timer) {
        step++;
        final t = step / steps;
        _applyVolume(duckedVolume + (normalVolume - duckedVolume) * t);
        if (step >= steps) {
          timer.cancel();
          _applyVolume(normalVolume);
        }
      });
    });
  }

  void _applyVolume(double value) {
    _volume = value;
    if (!_volumeController.isClosed) _volumeController.add(value);
    if (!isHeadless) {
      final player = _player;
      if (player != null) {
        unawaited(
          player.setVolume(value).catchError((Object _) {
            _platformFailed = true;
          }),
        );
      }
    }
  }

  Future<AudioPlayer> _ensurePlayer() async {
    final existing = _player;
    if (existing != null) return existing;

    final player = AudioPlayer();
    _player = player;

    _subscriptions
      ..add(
        player.positionStream.listen(
          _setPosition,
          onError: (Object _) {},
        ),
      )
      ..add(
        player.durationStream.listen(
          _setDuration,
          onError: (Object _) {},
        ),
      )
      ..add(
        player.playingStream.listen(
          _setPlaying,
          onError: (Object _) {},
        ),
      )
      ..add(
        player.processingStateStream.listen(
          (state) {
            if (state == ProcessingState.completed) {
              if (_currentSource == PlaybackSource.preview) {
                _setPlaying(false);
                if (!_previewCompletedController.isClosed) {
                  _previewCompletedController.add(null);
                }
              } else {
                if (!_completedController.isClosed) {
                  _completedController.add(null);
                }
              }
            }
          },
          onError: (Object _) {},
        ),
      );

    if (!_backgroundInitialized) {
      _backgroundInitialized = true;
      try {
        _handler = await AudioService.init<CrimeMapsAudioHandler>(
          builder: () => CrimeMapsAudioHandler(
            player,
            onSkipNext: () => _skipNextController.add(null),
            onSkipPrevious: () => _skipPreviousController.add(null),
          ),
          config: const AudioServiceConfig(
            androidNotificationChannelId: 'com.crimemaps.geo_radio.audio',
            androidNotificationChannelName: 'Crime Maps Indie Stream/Podcast',
            androidNotificationOngoing: true,
          ),
        );
      } catch (_) {
        // Background controls unavailable; in-app playback still works.
        _handler = null;
      }
    }
    return player;
  }

  void _setSource(PlaybackSource source) {
    if (_currentSource == source) return;
    _currentSource = source;
    if (!_sourceController.isClosed) _sourceController.add(source);
  }

  void _setPosition(Duration value) {
    _position = value;
    if (!_positionController.isClosed) _positionController.add(value);
  }

  void _setDuration(Duration? value) {
    _duration = value;
    if (!_durationController.isClosed) _durationController.add(value);
  }

  void _setPlaying(bool value) {
    if (_playing == value) return;
    _playing = value;
    if (!_playingController.isClosed) _playingController.add(value);
  }

  /// Headless test helper to advance playback position deterministically.
  @visibleForTesting
  void debugSetPosition(Duration value) => _setPosition(value);

  /// Headless test helper to override loaded clip duration.
  @visibleForTesting
  void debugSetDuration(Duration? value) => _setDuration(value);

  /// Headless test helper simulating natural completion of the active stream.
  @visibleForTesting
  void debugCompleteCurrentPlayback() {
    if (_disposed) return;
    if (_currentSource == PlaybackSource.preview) {
      _setPlaying(false);
      if (!_previewCompletedController.isClosed) {
        _previewCompletedController.add(null);
      }
    } else {
      if (!_completedController.isClosed) {
        _completedController.add(null);
      }
    }
  }

  /// Headless test helper simulating lock-screen skip next.
  @visibleForTesting
  void debugEmitSkipNext() {
    if (!_disposed && !_skipNextController.isClosed) {
      _skipNextController.add(null);
    }
  }

  /// Headless test helper simulating lock-screen skip previous.
  @visibleForTesting
  void debugEmitSkipPrevious() {
    if (!_disposed && !_skipPreviousController.isClosed) {
      _skipPreviousController.add(null);
    }
  }

  /// Releases the player, timers, subscriptions and stream controllers.
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _duckHoldTimer?.cancel();
    _duckRampTimer?.cancel();
    for (final sub in _subscriptions) {
      await sub.cancel();
    }
    _subscriptions.clear();
    final player = _player;
    _player = null;
    if (player != null) {
      try {
        await player.dispose();
      } catch (_) {}
    }
    await _positionController.close();
    await _durationController.close();
    await _playingController.close();
    await _completedController.close();
    await _previewCompletedController.close();
    await _sourceController.close();
    await _skipNextController.close();
    await _skipPreviousController.close();
    await _volumeController.close();
  }
}

@Riverpod(keepAlive: true)
AudioPlayerService audioPlayerService(Ref ref) {
  final service = AudioPlayerService();
  ref.onDispose(() => unawaited(service.dispose()));
  return service;
}
