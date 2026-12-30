// Generates the placeholder sound effects and music in assets/audio/.
//
//   dart run tool/generate_placeholder_audio.dart
//
// Simple synthesized tones, so the game has working audio (and no licensing
// questions) until the final sound design replaces these files.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

const int sampleRate = 22050;

void main() {
  final out = Directory('assets/audio')..createSync(recursive: true);
  final files = <String, List<double>>{
    'find.wav': _chime([880, 1318.5], noteLength: 0.09, decay: 0.35),
    'miss.wav': _thud(),
    'hint.wav': _chime([1046.5, 1318.5, 1568, 2093], noteLength: 0.06),
    'complete.wav': _chime(
      [523.3, 659.3, 784, 1046.5],
      noteLength: 0.14,
      decay: 0.9,
    ),
    'time_up.wav': _chime([784, 659.3, 523.3, 392], noteLength: 0.16),
    'hurry.wav': _soft(_chime([587.3, 440], noteLength: 0.16, decay: 0.5)),
    'tick.wav': _tick(),
    'music.wav': _ambientLoop(),
  };
  for (final MapEntry(key: name, value: samples) in files.entries) {
    File('${out.path}/$name').writeAsBytesSync(_wav(samples));
    stdout.writeln('wrote ${out.path}/$name');
  }
}

/// Notes struck one after another, each ringing out like a small bell.
List<double> _chime(
  List<double> frequencies, {
  required double noteLength,
  double decay = 0.4,
}) {
  final total = noteLength * (frequencies.length - 1) + decay;
  final samples = List<double>.filled((total * sampleRate).ceil(), 0);
  for (var n = 0; n < frequencies.length; n++) {
    final start = (n * noteLength * sampleRate).round();
    for (var i = 0; start + i < samples.length; i++) {
      final t = i / sampleRate;
      final envelope = math.exp(-t * 6 / decay) * math.min(1, t * 400);
      final f = frequencies[n];
      samples[start + i] +=
          0.3 *
          envelope *
          (math.sin(2 * math.pi * f * t) +
              0.3 * math.sin(2 * math.pi * 2 * f * t));
    }
  }
  return samples;
}

/// The same sound at half its loudness, for a gentle warning.
List<double> _soft(List<double> samples) => [for (final s in samples) s * 0.5];

/// A quiet wooden tick for the last seconds.
List<double> _tick() {
  final samples = List<double>.filled((0.07 * sampleRate).round(), 0);
  for (var i = 0; i < samples.length; i++) {
    final t = i / sampleRate;
    samples[i] =
        0.25 *
        math.exp(-t * 70) *
        math.sin(2 * math.pi * 760 * t) *
        math.min(1, t * 800);
  }
  return samples;
}

/// Short low knock for a wrong tap: noticeable but not harsh.
List<double> _thud() {
  final samples = List<double>.filled((0.18 * sampleRate).round(), 0);
  for (var i = 0; i < samples.length; i++) {
    final t = i / sampleRate;
    final f = 180 - 400 * t;
    samples[i] =
        0.6 *
        math.exp(-t * 25) *
        math.sin(2 * math.pi * f * t) *
        math.min(1, t * 600);
  }
  return samples;
}

/// A calm 16-second chord loop (Am - F - C - G) with a soft arpeggio. Both
/// ends are silent-free and phase-continuous enough to loop smoothly.
List<double> _ambientLoop() {
  const chords = [
    [220.0, 261.6, 329.6],
    [174.6, 220.0, 261.6],
    [130.8, 196.0, 261.6],
    [196.0, 246.9, 293.7],
  ];
  const chordSeconds = 4.0;
  final length = (chordSeconds * chords.length * sampleRate).round();
  final samples = List<double>.filled(length, 0);
  final chordSamples = (chordSeconds * sampleRate).round();

  for (var i = 0; i < length; i++) {
    final t = i / sampleRate;
    final index = i ~/ chordSamples;
    final inChord = (i % chordSamples) / sampleRate;
    // Crossfade chords so changes are smooth.
    final fadeIn = math.min(1, inChord / 0.6);
    final fadeOut = math.min(1, (chordSeconds - inChord) / 0.6);
    final level = math.min(fadeIn, fadeOut).toDouble();

    var pad = 0.0;
    for (final f in chords[index]) {
      pad +=
          math.sin(2 * math.pi * f * t) +
          0.2 * math.sin(2 * math.pi * f * 2 * t);
    }
    samples[i] += 0.06 * level * pad;

    // Arpeggio: one plucked chord tone (an octave up) every half second.
    final step = (inChord / 0.5).floor();
    final sinceNote = inChord - step * 0.5;
    final note = chords[index][step % 3] * 2;
    samples[i] +=
        0.08 *
        math.exp(-sinceNote * 5) *
        math.min(1, sinceNote * 300) *
        math.sin(2 * math.pi * note * sinceNote);
  }
  return samples;
}

/// 16-bit mono PCM WAV.
Uint8List _wav(List<double> samples) {
  final data = ByteData(44 + samples.length * 2);
  void ascii(int offset, String s) {
    for (var i = 0; i < s.length; i++) {
      data.setUint8(offset + i, s.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  data.setUint32(4, 36 + samples.length * 2, Endian.little);
  ascii(8, 'WAVE');
  ascii(12, 'fmt ');
  data
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little) // PCM
    ..setUint16(22, 1, Endian.little) // mono
    ..setUint32(24, sampleRate, Endian.little)
    ..setUint32(28, sampleRate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  data.setUint32(40, samples.length * 2, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    final v = (samples[i].clamp(-1.0, 1.0) * 32767).round();
    data.setInt16(44 + i * 2, v, Endian.little);
  }
  return data.buffer.asUint8List();
}
