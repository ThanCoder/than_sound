part of 'player_state_controller.dart';

sealed class AudioFileSource {
  const new();

  bool isSome(AudioFileSource other) {
    return switch ((this, other)) {
      (NoneAudioSource(), NoneAudioSource()) => true,
      (AllFileStateSource(), AllFileStateSource()) => true,
      (FavouriteStateSource(), FavouriteStateSource()) => true,
      (LibStateSource(:final id), LibStateSource(id: final otherId)) =>
        id == otherId,
      _ => false,
    };
  }

  factory AudioFileSource.none() => const NoneAudioSource();
  factory AudioFileSource.allFileState() => const AllFileStateSource();
  factory AudioFileSource.favouriteState() => const FavouriteStateSource();
  factory AudioFileSource.libState(String id) => LibStateSource(id);
}

class NoneAudioSource extends AudioFileSource {
  const NoneAudioSource();
}

class AllFileStateSource extends AudioFileSource {
  const AllFileStateSource();
}

class FavouriteStateSource extends AudioFileSource {
  const FavouriteStateSource();
}

class LibStateSource extends AudioFileSource {
  final String id;
  const LibStateSource(this.id);
}
