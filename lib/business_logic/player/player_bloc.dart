import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:music_player/business_logic/player/player_event.dart';
import 'package:music_player/business_logic/player/player_state.dart';
import 'package:music_player/data/models/track.dart';



class PlayerBloc extends Bloc<PlayerEvent, PlayerState> {
  PlayerBloc() : super(const PlayerState()) {
    on<PlayTrack>(_onPlayTrack);
    on<PauseTrack>(_onPauseTrack);
    on<ResumeTrack>(_onResumeTrack);
    on<TogglePlayPause>(_onTogglePlayPause);
    on<NextTrack>(_onNextTrack);
    on<PreviousTrack>(_onPreviousTrack);
    on<SeekToPosition>(_onSeekToPosition);
    on<UpdatePlaylistQueue>(_onUpdatePlaylistQueue);
    on<AddTrackToQueue>(_onAddTrackToQueue);
    on<AddMultipleTracksToQueue>(_onAddMultipleTracksToQueue);
    on<RemoveTrackFromQueue>(_onRemoveTrackFromQueue);
    on<ClearQueue>(_onClearQueue);
    on<ShuffleQueue>(_onShuffleQueue);
    on<PlayTrackNext>(_onPlayTrackNext);
  }

  void _onPlayTrack(PlayTrack event, Emitter<PlayerState> emit) {
    final queue = event.queue ?? [event.track];
    final index = queue.indexWhere((t) => t.id == event.track.id);

    emit(state.copyWith(
      status: PlayerStateStatus.playing,
      currentTrack: event.track,
      queue: queue,
      originalQueue: queue,
      currentIndex: index >= 0 ? index : 0,
      duration: Duration(seconds: event.track.duration),
      position: Duration.zero,
      isShuffled: false,
    ));
  }

  void _onPauseTrack(PauseTrack event, Emitter<PlayerState> emit) {
    if (state.status == PlayerStateStatus.playing) {
      emit(state.copyWith(status: PlayerStateStatus.paused));
    }
  }

  void _onResumeTrack(ResumeTrack event, Emitter<PlayerState> emit) {
    if (state.status == PlayerStateStatus.paused) {
      emit(state.copyWith(status: PlayerStateStatus.playing));
    }
  }

  void _onTogglePlayPause(TogglePlayPause event, Emitter<PlayerState> emit) {
    if (state.status == PlayerStateStatus.playing) {
      emit(state.copyWith(status: PlayerStateStatus.paused));
    } else if (state.status == PlayerStateStatus.paused) {
      emit(state.copyWith(status: PlayerStateStatus.playing));
    }
  }

  void _onNextTrack(NextTrack event, Emitter<PlayerState> emit) {
    if (state.queue.isEmpty) return;

    var nextIndex = state.currentIndex + 1;

    if (nextIndex >= state.queue.length) {
      if (state.repeatMode == RepeatMode.all) {
        nextIndex = 0;
      } else {
        return;
      }
    }

    final nextTrack = state.queue[nextIndex];
    emit(state.copyWith(
      status: PlayerStateStatus.playing,
      currentTrack: nextTrack,
      currentIndex: nextIndex,
      duration: Duration(seconds: nextTrack.duration),
      position: Duration.zero,
    ));
  }

  void _onPreviousTrack(PreviousTrack event, Emitter<PlayerState> emit) {
    if (state.queue.isEmpty) return;

    var prevIndex = state.currentIndex - 1;

    if (prevIndex < 0 && state.repeatMode == RepeatMode.all) {
      prevIndex = state.queue.length - 1;
    }

    if (prevIndex >= 0) {
      final prevTrack = state.queue[prevIndex];
      emit(state.copyWith(
        status: PlayerStateStatus.playing,
        currentTrack: prevTrack,
        currentIndex: prevIndex,
        duration: Duration(seconds: prevTrack.duration),
        position: Duration.zero,
      ));
    }
  }

  void _onSeekToPosition(SeekToPosition event, Emitter<PlayerState> emit) {
    emit(state.copyWith(position: event.position));
  }

  void _onUpdatePlaylistQueue(UpdatePlaylistQueue event, Emitter<PlayerState> emit) {
    emit(state.copyWith(
      queue: event.queue,
      originalQueue: event.queue,
      isShuffled: false,
      currentIndex: event.queue.isEmpty ? -1 : 0,
      currentTrack: event.queue.isEmpty ? null : event.queue[0],
      status: event.queue.isEmpty ? PlayerStateStatus.stopped : state.status,
    ));
  }

  void _onAddTrackToQueue(AddTrackToQueue event, Emitter<PlayerState> emit) {
    final newQueue = List<Track>.from(state.queue)..add(event.track);

    emit(state.copyWith(
      queue: newQueue,
      originalQueue: state.isShuffled ? state.originalQueue : newQueue,
    ));
  }

  void _onAddMultipleTracksToQueue(AddMultipleTracksToQueue event, Emitter<PlayerState> emit) {
    final newQueue = List<Track>.from(state.queue)..addAll(event.tracks);

    emit(state.copyWith(
      queue: newQueue,
      originalQueue: state.isShuffled ? state.originalQueue : newQueue,
    ));
  }

  void _onRemoveTrackFromQueue(RemoveTrackFromQueue event, Emitter<PlayerState> emit) {
    if (event.index < 0 || event.index >= state.queue.length) return;

    final newQueue = List<Track>.from(state.queue)..removeAt(event.index);

    var newIndex = state.currentIndex;
    if (event.index < state.currentIndex) {
      newIndex--;
    } else if (event.index == state.currentIndex) {
      if (newQueue.isNotEmpty) {
        newIndex = event.index < newQueue.length ? event.index : newQueue.length - 1;
      } else {
        newIndex = -1;
      }
    }

    emit(state.copyWith(
      queue: newQueue,
      originalQueue: state.isShuffled ? state.originalQueue : newQueue,
      currentIndex: newIndex,
      currentTrack: newIndex >= 0 ? newQueue[newIndex] : null,
      status: newQueue.isEmpty ? PlayerStateStatus.stopped : state.status,
    ));
  }

  void _onClearQueue(ClearQueue event, Emitter<PlayerState> emit) {
    emit(const PlayerState());
  }

  void _onShuffleQueue(ShuffleQueue event, Emitter<PlayerState> emit) {
    if (state.queue.isEmpty) return;

    if (!state.isShuffled) {
      final originalQueue = List<Track>.from(state.queue);
      final shuffledQueue = List<Track>.from(state.queue)..shuffle();

      final currentTrackId = state.currentTrack?.id;
      final newIndex = shuffledQueue.indexWhere((t) => t.id == currentTrackId);

      emit(state.copyWith(
        queue: shuffledQueue,
        originalQueue: originalQueue,
        currentIndex: newIndex >= 0 ? newIndex : 0,
        isShuffled: true,
      ));
    } else {
      final originalQueue = state.originalQueue;
      final currentTrackId = state.currentTrack?.id;
      final newIndex = originalQueue.indexWhere((t) => t.id == currentTrackId);

      emit(state.copyWith(
        queue: originalQueue,
        originalQueue: const [],
        currentIndex: newIndex >= 0 ? newIndex : 0,
        isShuffled: false,
      ));
    }
  }

  void _onPlayTrackNext(PlayTrackNext event, Emitter<PlayerState> emit) {
    if (state.queue.isEmpty || state.currentIndex < 0) return;

    final newQueue = List<Track>.from(state.queue);
    final insertIndex = state.currentIndex + 1;

    if (insertIndex <= newQueue.length) {
      newQueue.insert(insertIndex, event.track);

      emit(state.copyWith(
        queue: newQueue,
        originalQueue: state.isShuffled ? state.originalQueue : newQueue,
      ));
    }
  }
}
