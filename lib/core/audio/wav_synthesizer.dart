import 'dart:math' as math;
import 'dart:typed_data';

/// Generates crisp 8-bit/16-bit retro PCM WAV buffers procedurally in Dart
/// so the game has rich audio with zero external asset dependencies.
class WavSynthesizer {
  static const int sampleRate = 22050;

  static Uint8List _encodeWav(List<double> samples) {
    final int dataLen = samples.length * 2;
    final ByteData data = ByteData(44 + dataLen);

    // RIFF header
    data.setUint8(0, 0x52); // R
    data.setUint8(1, 0x49); // I
    data.setUint8(2, 0x46); // F
    data.setUint8(3, 0x46); // F
    data.setUint32(4, 36 + dataLen, Endian.little);
    data.setUint8(8, 0x57); // W
    data.setUint8(9, 0x41); // A
    data.setUint8(10, 0x56); // V
    data.setUint8(11, 0x45); // E

    // fmt chunk
    data.setUint8(12, 0x66); // f
    data.setUint8(13, 0x6D); // m
    data.setUint8(14, 0x74); // t
    data.setUint8(15, 0x20); // space
    data.setUint32(16, 16, Endian.little); // PCM
    data.setUint16(20, 1, Endian.little); // Linear PCM
    data.setUint16(22, 1, Endian.little); // Mono
    data.setUint32(24, sampleRate, Endian.little);
    data.setUint32(28, sampleRate * 2, Endian.little);
    data.setUint16(32, 2, Endian.little);
    data.setUint16(34, 16, Endian.little);

    // data chunk
    data.setUint8(36, 0x64); // d
    data.setUint8(37, 0x61); // a
    data.setUint8(38, 0x74); // t
    data.setUint8(39, 0x61); // a
    data.setUint32(40, dataLen, Endian.little);

    for (int i = 0; i < samples.length; i++) {
      final double clamped = samples[i].clamp(-1.0, 1.0);
      final int pcm = (clamped * 32767.0).round();
      data.setInt16(44 + i * 2, pcm, Endian.little);
    }
    return data.buffer.asUint8List();
  }

  static double _square(double phase, {double duty = 0.5}) {
    final double frac = phase - phase.floorToDouble();
    return frac < duty ? 1.0 : -1.0;
  }

  static double _triangle(double phase) {
    final double frac = phase - phase.floorToDouble();
    return 1.0 - 4.0 * (frac - 0.5).abs();
  }

  static List<double> _sweep({
    required double startHz,
    required double endHz,
    required double durationSec,
    double volume = 0.35,
    bool square = true,
    double duty = 0.5,
  }) {
    final int count = (sampleRate * durationSec).round();
    final List<double> out = List<double>.filled(count, 0.0);
    double phase = 0.0;
    for (int i = 0; i < count; i++) {
      final double t = i / count;
      final double freq = startHz + (endHz - startHz) * t;
      phase += freq / sampleRate;
      final double env = (1.0 - t) * (i < 120 ? i / 120.0 : 1.0);
      final double wave =
          square ? _square(phase, duty: duty) : math.sin(phase * math.pi * 2.0);
      out[i] = wave * volume * env;
    }
    return out;
  }

  static List<double> _sequence(
    List<(double hz, double dur)> notes, {
    double volume = 0.32,
    double duty = 0.5,
  }) {
    final List<double> out = [];
    for (final (double hz, double dur) in notes) {
      final int count = (sampleRate * dur).round();
      double phase = 0.0;
      for (int i = 0; i < count; i++) {
        final double t = i / count;
        if (hz <= 0) {
          out.add(0.0);
          continue;
        }
        phase += hz / sampleRate;
        final double attack = i < 80 ? i / 80.0 : 1.0;
        final double release = t > 0.78 ? (1.0 - t) / 0.22 : 1.0;
        out.add(_square(phase, duty: duty) * volume * attack * release);
      }
    }
    return out;
  }

  static Uint8List jump() => _encodeWav(
        _sweep(startHz: 240, endHz: 680, durationSec: 0.16, volume: 0.32, duty: 0.25),
      );

  static Uint8List coin() => _encodeWav(
        _sequence([(987.77, 0.07), (1318.51, 0.24)], volume: 0.34, duty: 0.25),
      );

  static Uint8List stomp() => _encodeWav(
        _sweep(startHz: 320, endHz: 95, durationSec: 0.12, volume: 0.42, duty: 0.5),
      );

  static Uint8List powerUp() => _encodeWav(
        _sequence([
          (523.25, 0.06),
          (659.25, 0.06),
          (783.99, 0.06),
          (1046.50, 0.08),
          (783.99, 0.06),
          (1046.50, 0.18),
        ], volume: 0.34, duty: 0.25),
      );

  static Uint8List fireball() => _encodeWav(
        _sweep(startHz: 820, endHz: 280, durationSec: 0.11, volume: 0.30, duty: 0.15),
      );

  static Uint8List brickBreak() {
    final rng = math.Random(42);
    final int count = (sampleRate * 0.14).round();
    final List<double> out = List<double>.filled(count, 0.0);
    double phase = 0.0;
    for (int i = 0; i < count; i++) {
      final double t = i / count;
      phase += (180 - 110 * t) / sampleRate;
      final double noise = (rng.nextDouble() * 2 - 1) * 0.55;
      final double thud = _square(phase) * 0.45;
      out[i] = (noise + thud) * (1.0 - t) * 0.38;
    }
    return _encodeWav(out);
  }

  static Uint8List dash() => _encodeWav(
        _sweep(startHz: 420, endHz: 1120, durationSec: 0.14, volume: 0.28, square: false),
      );

  static Uint8List oneUp() => _encodeWav(
        _sequence([
          (659.25, 0.07),
          (783.99, 0.07),
          (1318.51, 0.07),
          (1046.50, 0.07),
          (1174.66, 0.07),
          (1567.98, 0.18),
        ], volume: 0.34, duty: 0.25),
      );

  static Uint8List hurt() => _encodeWav(
        _sequence([
          (440.0, 0.07),
          (392.0, 0.07),
          (349.23, 0.07),
          (261.63, 0.18),
        ], volume: 0.36, duty: 0.5),
      );

  static Uint8List spring() => _encodeWav(
        _sweep(startHz: 220, endHz: 940, durationSec: 0.22, volume: 0.34, square: false),
      );

  static Uint8List bossHit() => _encodeWav(
        _sweep(startHz: 190, endHz: 65, durationSec: 0.24, volume: 0.45, duty: 0.5),
      );

  static Uint8List win() => _encodeWav(
        _sequence([
          (523.25, 0.10),
          (659.25, 0.10),
          (783.99, 0.10),
          (1046.50, 0.14),
          (783.99, 0.10),
          (1046.50, 0.34),
        ], volume: 0.36, duty: 0.25),
      );

  static Uint8List checkpoint() => _encodeWav(
        _sequence([
          (587.33, 0.08),
          (783.99, 0.08),
          (1174.66, 0.20),
        ], volume: 0.34, duty: 0.25),
      );

  /// Generates a bright, loopable 8-bit chiptune melody + triangle bassline.
  static Uint8List bgmForWorld(int worldIndex) {
    // Stage type in 4-level cycle (0: Overworld, 1: Underground/Water, 2: Athletic, 3: Castle)
    final int stageType = worldIndex % 4;
    final List<double> leadNotes;
    final List<double> bassNotes;
    final double stepSec;

    if (stageType == 0) {
      // Overworld: Bright C-major adventure theme
      stepSec = 0.16;
      leadNotes = [
        659.25, 659.25, 0, 659.25, 0, 523.25, 659.25, 0,
        783.99, 0, 0, 0, 392.00, 0, 0, 0,
        523.25, 0, 0, 392.00, 0, 0, 329.63, 0,
        0, 440.00, 0, 493.88, 0, 466.16, 440.00, 0,
      ];
      bassNotes = [
        130.81, 0, 196.00, 0, 130.81, 0, 196.00, 0,
        196.00, 0, 246.94, 0, 196.00, 0, 146.83, 0,
        130.81, 0, 196.00, 0, 164.81, 0, 130.81, 0,
        174.61, 0, 196.00, 0, 220.00, 0, 196.00, 0,
      ];
    } else if (stageType == 1 || stageType == 2) {
      // Underground / Athletic: Crystal Skyway synth-pop groove
      stepSec = 0.15;
      leadNotes = [
        587.33, 0, 739.99, 880.00, 0, 739.99, 587.33, 0,
        659.25, 0, 783.99, 987.77, 0, 783.99, 659.25, 0,
        880.00, 0, 987.77, 1174.66, 0, 987.77, 880.00, 739.99,
        659.25, 739.99, 783.99, 880.00, 739.99, 0, 587.33, 0,
      ];
      bassNotes = [
        146.83, 146.83, 0, 220.00, 146.83, 0, 220.00, 0,
        164.81, 164.81, 0, 246.94, 164.81, 0, 246.94, 0,
        196.00, 196.00, 0, 293.66, 196.00, 0, 293.66, 0,
        220.00, 0, 196.00, 0, 146.83, 0, 146.83, 0,
      ];
    } else {
      // Castle / Boss: Starlight Fortress energetic boss/castle march
      stepSec = 0.14;
      leadNotes = [
        440.00, 523.25, 659.25, 440.00, 587.33, 659.25, 783.99, 0,
        698.46, 659.25, 587.33, 523.25, 587.33, 0, 493.88, 0,
        440.00, 523.25, 659.25, 880.00, 783.99, 659.25, 587.33, 0,
        659.25, 587.33, 523.25, 493.88, 440.00, 0, 329.63, 0,
      ];
      bassNotes = [
        110.00, 0, 110.00, 164.81, 110.00, 0, 146.83, 164.81,
        174.61, 0, 146.83, 0, 130.81, 0, 123.47, 0,
        110.00, 0, 110.00, 164.81, 196.00, 0, 164.81, 0,
        146.83, 0, 130.81, 0, 110.00, 0, 110.00, 0,
      ];
    }

    final List<double> out = [];
    double leadPhase = 0.0;
    double bassPhase = 0.0;
    final int stepSamples = (sampleRate * stepSec).round();

    for (int s = 0; s < leadNotes.length; s++) {
      final double leadHz = leadNotes[s];
      final double bassHz = bassNotes[s % bassNotes.length];
      for (int i = 0; i < stepSamples; i++) {
        final double t = i / stepSamples;
        final double env = (i < 60 ? i / 60.0 : 1.0) * (t > 0.85 ? (1.0 - t) / 0.15 : 1.0);
        double sample = 0.0;
        if (leadHz > 0) {
          leadPhase += leadHz / sampleRate;
          sample += _square(leadPhase, duty: 0.25) * 0.16 * env;
        }
        if (bassHz > 0) {
          bassPhase += bassHz / sampleRate;
          sample += _triangle(bassPhase) * 0.22 * env;
        }
        out.add(sample);
      }
    }
    return _encodeWav(out);
  }
}
