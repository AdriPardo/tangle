import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';

/// Cues the shell can ask for. Music is a separate bus.
enum AudioCue { correct, wrong, combo, button, reward, gameOver }

/// Playback port. Tests use a recorder. Devices use [AssetAudioOutput].
abstract interface class AudioOutput {
  Future<void> playEffect(AudioCue cue, double volume);

  Future<void> setMusicVolume(double volume);
}

class NullAudioOutput implements AudioOutput {
  const NullAudioOutput();

  @override
  Future<void> playEffect(AudioCue cue, double volume) async {}

  @override
  Future<void> setMusicVolume(double volume) async {}
}

class RecordingAudioOutput implements AudioOutput {
  final List<AudioCue> effects = <AudioCue>[];
  final List<double> effectVolumes = <double>[];
  final List<double> musicVolumes = <double>[];

  @override
  Future<void> playEffect(AudioCue cue, double volume) async {
    effects.add(cue);
    effectVolumes.add(volume);
  }

  @override
  Future<void> setMusicVolume(double volume) async {
    musicVolumes.add(volume);
  }
}

/// Original tones in `assets/audio`. A missing backend disables playback
/// instead of throwing into the round.
class AssetAudioOutput implements AudioOutput {
  AudioPlayer? _music;
  AudioPlayer? _effect;
  bool _disabled = false;

  @override
  Future<void> playEffect(AudioCue cue, double volume) async {
    if (_disabled || volume <= 0) {
      return;
    }
    try {
      final AudioPlayer player = _effect ??= AudioPlayer();
      await player.stop();
      await player.setVolume(volume);
      await player.play(AssetSource('audio/${_file(cue)}.wav'));
    } on Object {
      _disabled = true;
    }
  }

  @override
  Future<void> setMusicVolume(double volume) async {
    if (_disabled) {
      return;
    }
    try {
      final AudioPlayer player = _music ??= AudioPlayer();
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setVolume(volume);
      if (volume <= 0) {
        await player.stop();
        return;
      }
      if (player.state != PlayerState.playing) {
        await player.play(AssetSource('audio/music.wav'));
      }
    } on Object {
      _disabled = true;
    }
  }

  String _file(AudioCue cue) {
    return switch (cue) {
      AudioCue.correct => 'correct',
      AudioCue.wrong => 'wrong',
      AudioCue.combo => 'combo',
      AudioCue.button => 'button',
      AudioCue.reward => 'reward',
      AudioCue.gameOver => 'game_over',
    };
  }
}

AudioOutput createAudioOutput() {
  if (Platform.environment.containsKey('FLUTTER_TEST')) {
    return const NullAudioOutput();
  }
  return AssetAudioOutput();
}

/// Two volume buses. Effects never change the music player, and music never
/// plays an effect cue.
class AudioDirector {
  AudioDirector({AudioOutput? output, double music = 0.7, double effects = 1})
    : output = output ?? createAudioOutput(),
      musicVolume = music.clamp(0, 1).toDouble(),
      effectsVolume = effects.clamp(0, 1).toDouble();

  final AudioOutput output;
  double musicVolume;
  double effectsVolume;

  void play(AudioCue cue) {
    if (effectsVolume <= 0) {
      return;
    }
    unawaited(_play(cue));
  }

  Future<void> _play(AudioCue cue) async {
    try {
      await output.playEffect(cue, effectsVolume);
    } on Object {
      // The round must not fail because a speaker is missing.
    }
  }

  void setMusicVolume(double value) {
    musicVolume = value.clamp(0, 1).toDouble();
    unawaited(_pushMusic());
  }

  Future<void> _pushMusic() async {
    try {
      await output.setMusicVolume(musicVolume);
    } on Object {
      // Ignore a missing music backend.
    }
  }

  void setEffectsVolume(double value) {
    effectsVolume = value.clamp(0, 1).toDouble();
  }

  void applySaved({required double music, required double effects}) {
    setEffectsVolume(effects);
    setMusicVolume(music);
  }
}
