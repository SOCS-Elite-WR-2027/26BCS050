import 'dart:math' as math;
import 'dart:typed_data';

/// Accumulates streamed PCM16 audio and hands out fixed YAMNet windows.
///
/// Pure Dart so the buffering and hop logic can be unit tested without a
/// microphone.
class AudioWindowBuffer {
  AudioWindowBuffer({required this.windowSamples, required this.hopSamples})
    : assert(windowSamples > 0),
      assert(hopSamples > 0);

  final int windowSamples;
  final int hopSamples;

  final List<int> _samples = <int>[];
  int _samplesSinceWindow = 0;

  int get bufferedSamples => _samples.length;

  /// Adds a chunk of little-endian PCM16 bytes.
  void addPcm16(Uint8List bytes) {
    final data = ByteData.sublistView(bytes);
    final count = bytes.lengthInBytes ~/ 2;
    for (var i = 0; i < count; i++) {
      _samples.add(data.getInt16(i * 2, Endian.little));
    }
    _samplesSinceWindow += count;
    _trim();
  }

  void _trim() {
    // Keep the incoming window plus a little slack so the next hop can be
    // assembled without unbounded growth.
    final maxKeep = windowSamples + hopSamples;
    if (_samples.length > maxKeep) {
      _samples.removeRange(0, _samples.length - maxKeep);
    }
  }

  bool get hasFullWindow => _samples.length >= windowSamples;

  /// Returns the newest window as normalised float samples once a full window
  /// and at least [hopSamples] new samples are available; otherwise null.
  Float32List? takeWindowIfReady() {
    if (!hasFullWindow || _samplesSinceWindow < hopSamples) return null;
    _samplesSinceWindow = 0;
    final start = _samples.length - windowSamples;
    final window = Float32List(windowSamples);
    for (var i = 0; i < windowSamples; i++) {
      window[i] = _samples[start + i] / 32768.0;
    }
    return window;
  }

  void reset() {
    _samples.clear();
    _samplesSinceWindow = 0;
  }
}

/// Root-mean-square level of a PCM16 chunk, normalised to roughly 0..1.
double pcm16Level(Uint8List bytes) {
  final data = ByteData.sublistView(bytes);
  final count = bytes.lengthInBytes ~/ 2;
  if (count == 0) return 0;
  var sum = 0.0;
  for (var i = 0; i < count; i++) {
    final sample = data.getInt16(i * 2, Endian.little) / 32768.0;
    sum += sample * sample;
  }
  final rms = math.sqrt(sum / count);
  // Speech and alarms sit well below full scale; scale for a useful meter.
  return (rms * 6).clamp(0.0, 1.0);
}
