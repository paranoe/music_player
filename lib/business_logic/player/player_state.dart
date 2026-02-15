import 'package:equatable/equatable.dart';
import '../../data/models/track.dart';

enum PlayerStateStatus {
  initial,
  loading,
  playing,
  paused,
  stopped,
  error,
}

enum RepeatMode {
  off,      // не повторять
  all,      // повторять все
  one,      // повторять один трек
}

class PlayerState extends Equatable {
  final PlayerStateStatus status;
  final Track? currentTrack;
  final List<Track> queue;
  final int currentIndex;
  final Duration position;
  final Duration duration;
  final String? errorMessage;
  
  // 👇 НОВЫЕ ПОЛЯ
  final RepeatMode repeatMode;
  final bool isShuffled;
  final List<Track> originalQueue;

  const PlayerState({
    this.status = PlayerStateStatus.initial,
    this.currentTrack,
    this.queue = const [],
    this.currentIndex = -1,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.errorMessage,
    this.repeatMode = RepeatMode.off,
    this.isShuffled = false,
    this.originalQueue = const [],
  });

  PlayerState copyWith({
    PlayerStateStatus? status,
    Track? currentTrack,
    List<Track>? queue,
    int? currentIndex,
    Duration? position,
    Duration? duration,
    String? errorMessage,
    RepeatMode? repeatMode,
    bool? isShuffled,
    List<Track>? originalQueue,
  }) {
    return PlayerState(
      status: status ?? this.status,
      currentTrack: currentTrack ?? this.currentTrack,
      queue: queue ?? this.queue,
      currentIndex: currentIndex ?? this.currentIndex,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      errorMessage: errorMessage ?? this.errorMessage,
      repeatMode: repeatMode ?? this.repeatMode,
      isShuffled: isShuffled ?? this.isShuffled,
      originalQueue: originalQueue ?? this.originalQueue,
    );
  }

  @override
  List<Object?> get props => [
        status,
        currentTrack,
        queue,
        currentIndex,
        position,
        duration,
        errorMessage,
        repeatMode,
        isShuffled,
        originalQueue,
      ];
}