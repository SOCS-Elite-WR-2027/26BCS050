import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:safealert_deaf/services/audio_window_buffer.dart';

Uint8List pcm16(List<int> samples) {
  final data = ByteData(samples.length * 2);
  for (var i = 0; i < samples.length; i++) {
    data.setInt16(i * 2, samples[i], Endian.little);
  }
  return data.buffer.asUint8List();
}

void main() {
  group('AudioWindowBuffer', () {
    test('waits for a full window before emitting', () {
      final buffer = AudioWindowBuffer(windowSamples: 4, hopSamples: 2);
      buffer.addPcm16(pcm16(<int>[100, 200]));
      expect(buffer.hasFullWindow, isFalse);
      expect(buffer.takeWindowIfReady(), isNull);
    });

    test('normalises PCM16 into a float waveform', () {
      final buffer = AudioWindowBuffer(windowSamples: 4, hopSamples: 2);
      buffer.addPcm16(pcm16(<int>[0, 16384, -32768, 16384]));
      final window = buffer.takeWindowIfReady();
      expect(window, isNotNull);
      expect(window!.length, 4);
      expect(window[0], closeTo(0, 1e-6));
      expect(window[1], closeTo(0.5, 1e-6));
      expect(window[2], closeTo(-1, 1e-6));
      expect(window[3], closeTo(0.5, 1e-6));
    });

    test('respects the hop between windows', () {
      final buffer = AudioWindowBuffer(windowSamples: 4, hopSamples: 2);
      buffer.addPcm16(pcm16(<int>[1, 2, 3, 4]));
      expect(buffer.takeWindowIfReady(), isNotNull);

      buffer.addPcm16(pcm16(<int>[5]));
      expect(buffer.takeWindowIfReady(), isNull, reason: 'only 1 new sample');

      buffer.addPcm16(pcm16(<int>[6]));
      final window = buffer.takeWindowIfReady();
      expect(window, isNotNull);
      expect(window![3], closeTo(6 / 32768, 1e-6));
    });

    test('trims old audio so memory stays bounded', () {
      final buffer = AudioWindowBuffer(windowSamples: 4, hopSamples: 2);
      for (var i = 0; i < 100; i++) {
        buffer.addPcm16(pcm16(<int>[i]));
      }
      expect(buffer.bufferedSamples, lessThanOrEqualTo(6));
    });

    test('reset clears buffered audio', () {
      final buffer = AudioWindowBuffer(windowSamples: 4, hopSamples: 2);
      buffer.addPcm16(pcm16(<int>[1, 2, 3, 4]));
      buffer.reset();
      expect(buffer.bufferedSamples, 0);
      expect(buffer.takeWindowIfReady(), isNull);
    });
  });

  group('pcm16Level', () {
    test('silence is zero', () {
      expect(pcm16Level(pcm16(<int>[0, 0, 0, 0])), 0);
    });

    test('loud audio is capped at one', () {
      expect(
        pcm16Level(pcm16(<int>[32767, -32768, 32767, -32768])),
        closeTo(1, 1e-6),
      );
    });

    test('is higher for louder audio', () {
      final quiet = pcm16Level(pcm16(<int>[100, -100, 100, -100]));
      final loud = pcm16Level(pcm16(<int>[8000, -8000, 8000, -8000]));
      expect(loud, greaterThan(quiet));
    });
  });
}
