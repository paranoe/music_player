import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/track.dart';
import '../../business_logic/player/player_bloc.dart';
import '../../business_logic/player/player_event.dart';  // ← ВАЖНО!

class TrackListTile extends StatelessWidget {
  final Track track;
  final bool showNumber;
  final int? number;
  final VoidCallback? onTap;
  final bool showAddToQueue;

  const TrackListTile({
    super.key,
    required this.track,
    this.showNumber = false,
    this.number,
    this.onTap,
    this.showAddToQueue = true,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: showNumber
          ? Container(
              width: 24,
              alignment: Alignment.center,
              child: Text(
                '${number ?? ''}',
                style: TextStyle(
                  color: Colors.grey[500],
                  fontWeight: FontWeight.w500,
                ),
              ),
            )
          : Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                image: DecorationImage(
                  image: NetworkImage(track.coverUrl),
                  fit: BoxFit.cover,
                ),
              ),
            ),
      title: Text(
        track.title,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        track.artistName,
        style: TextStyle(
          color: Colors.grey[600],
          fontSize: 12,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showAddToQueue)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, size: 20),
              onSelected: (value) {
                if (value == 'add_to_queue') {
                  context.read<PlayerBloc>().add(AddTrackToQueue(track));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${track.title} добавлен в очередь'),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                } else if (value == 'play_next') {
                  context.read<PlayerBloc>().add(PlayTrackNext(track));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${track.title} будет следующим'),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'add_to_queue',
                  child: Row(
                    children: [
                      Icon(Icons.queue, size: 18),
                      SizedBox(width: 8),
                      Text('В конец очереди'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'play_next',
                  child: Row(
                    children: [
                      Icon(Icons.skip_next, size: 18),
                      SizedBox(width: 8),
                      Text('Следующим'),
                    ],
                  ),
                ),
              ],
            ),
          IconButton(
            icon: Icon(
              track.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: track.isFavorite ? Colors.green : Colors.grey,
              size: 20,
            ),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
          Text(
            _formatDuration(Duration(seconds: track.duration)),
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 12,
            ),
          ),
        ],
      ),
      onTap: onTap ?? () {
        context.read<PlayerBloc>().add(PlayTrack(track));
      },
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}