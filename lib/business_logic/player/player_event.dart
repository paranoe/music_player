import 'package:equatable/equatable.dart';
import '../../data/models/track.dart';

abstract class PlayerEvent extends Equatable {
  const PlayerEvent();

  @override
  List<Object?> get props => [];
}

class PlayTrack extends PlayerEvent {
  final Track track;
  final List<Track>? queue;
  const PlayTrack(this.track, {this.queue});
  @override
  List<Object?> get props => [track, queue];
}

class PauseTrack extends PlayerEvent {
  const PauseTrack();
}

class ResumeTrack extends PlayerEvent {
  const ResumeTrack();
}

class TogglePlayPause extends PlayerEvent {
  const TogglePlayPause();
}

class NextTrack extends PlayerEvent {
  const NextTrack();
}

class PreviousTrack extends PlayerEvent {
  const PreviousTrack();
}

class SeekToPosition extends PlayerEvent {
  final Duration position;
  const SeekToPosition(this.position);
  @override
  List<Object?> get props => [position];
}

class UpdatePlaylistQueue extends PlayerEvent {
  final List<Track> queue;
  const UpdatePlaylistQueue(this.queue);
  @override
  List<Object?> get props => [queue];
}

// Добавь эти классы в КОНЕЦ файла:
class AddTrackToQueue extends PlayerEvent {
  final Track track;
  const AddTrackToQueue(this.track);
  @override
  List<Object?> get props => [track];
}

class AddMultipleTracksToQueue extends PlayerEvent {
  final List<Track> tracks;
  const AddMultipleTracksToQueue(this.tracks);
  @override
  List<Object?> get props => [tracks];
}

class RemoveTrackFromQueue extends PlayerEvent {
  final int index;
  const RemoveTrackFromQueue(this.index);
  @override
  List<Object?> get props => [index];
}

class ClearQueue extends PlayerEvent {
  const ClearQueue();
}

class ShuffleQueue extends PlayerEvent {
  const ShuffleQueue();
}

class PlayTrackNext extends PlayerEvent {
  final Track track;
  const PlayTrackNext(this.track);
  @override
  List<Object?> get props => [track];
}