import 'dart:math';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();

  final AudioPlayer _countPlayer = AudioPlayer();
  final AudioPlayer _resetPlayer = AudioPlayer();
  final AudioPlayer _uiPlayer = AudioPlayer();
  final AudioPlayer _victoryPlayer = AudioPlayer();

  Uint8List? _countSoundBytes;
  Uint8List? _resetSoundBytes;
  Uint8List? _uiSoundBytes;
  Uint8List? _victorySoundBytes;

  bool _isInitialized = false;
  bool isSoundEnabled = true;
  double volume = 1.0; // 0.2: Çok Kısık, 0.5: Kısık, 1.0: Normal

  Future<void> init({bool enabled = true, double vol = 1.0}) async {
    isSoundEnabled = enabled;
    volume = vol;

    if (_isInitialized) {
      await updateVolume(vol);
      return;
    }

    try {
      await _countPlayer.setReleaseMode(ReleaseMode.stop);
      await _resetPlayer.setReleaseMode(ReleaseMode.stop);
      await _uiPlayer.setReleaseMode(ReleaseMode.stop);
      await _victoryPlayer.setReleaseMode(ReleaseMode.stop);

      await updateVolume(vol);

      // Sentetik sesler
      _countSoundBytes = _generateCountClickWav();
      _resetSoundBytes = _generateResetChimeWav();
      _uiSoundBytes = _generateUiClickWav();
      _victorySoundBytes = _generateVictoryChimeWav();

      _isInitialized = true;
    } catch (_) {}
  }

  Future<void> updateVolume(double vol) async {
    volume = vol;
    try {
      await _countPlayer.setVolume(vol);
      await _resetPlayer.setVolume(vol);
      await _uiPlayer.setVolume(vol);
      await _victoryPlayer.setVolume(vol);
    } catch (_) {}
  }

  // ── 1. Tatmin Edici Mekanik Sayaç Tık Sesi ──
  Future<void> playCountSound() async {
    HapticFeedback.lightImpact();
    if (!isSoundEnabled) return;
    try {
      if (_countSoundBytes != null) {
        await _countPlayer.play(BytesSource(_countSoundBytes!));
      } else {
        SystemSound.play(SystemSoundType.click);
      }
    } catch (_) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  // ── 2. Farklı ve Belirgin Sıfırlama (Reset) Sesi ──
  Future<void> playResetSound() async {
    HapticFeedback.mediumImpact();
    if (!isSoundEnabled) return;
    try {
      if (_resetSoundBytes != null) {
        await _resetPlayer.play(BytesSource(_resetSoundBytes!));
      } else {
        SystemSound.play(SystemSoundType.click);
      }
    } catch (_) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  // ── 3. Modern Genel Buton Tıklama Sesi ──
  Future<void> playUiClick() async {
    HapticFeedback.selectionClick();
    if (!isSoundEnabled) return;
    try {
      if (_uiSoundBytes != null) {
        await _uiPlayer.play(BytesSource(_uiSoundBytes!));
      } else {
        SystemSound.play(SystemSoundType.click);
      }
    } catch (_) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  // ── 4. Hedefe Ulaşınca Zafer Sesi (Victory / Goal Completion) ──
  Future<void> playCompletionSound() async {
    HapticFeedback.heavyImpact();
    if (!isSoundEnabled) return;
    try {
      if (_victorySoundBytes != null) {
        await _victoryPlayer.play(BytesSource(_victorySoundBytes!));
      } else {
        SystemSound.play(SystemSoundType.alert);
      }
    } catch (_) {
      SystemSound.play(SystemSoundType.alert);
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // PCM WAV Sentezleyiciler
  // ───────────────────────────────────────────────────────────────────────────

  Uint8List _generateCountClickWav() {
    const sampleRate = 44100;
    const durationMs = 45;
    final numSamples = (sampleRate * durationMs / 1000).toInt();
    final samples = Float32List(numSamples);

    for (int i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      final progress = i / numSamples;
      final freq = 1600.0 * pow(1.0 - progress, 2.5) + 300.0;
      final wave1 = sin(2 * pi * freq * t);
      final wave2 = sin(2 * pi * (freq * 0.5) * t) * 0.4;
      final noise = (Random().nextDouble() * 2 - 1) * 0.15 * pow(1.0 - progress, 4);
      final env = pow(1.0 - progress, 1.8);
      samples[i] = ((wave1 + wave2 + noise) * env).clamp(-1.0, 1.0);
    }
    return _createWavBuffer(samples, sampleRate);
  }

  Uint8List _generateResetChimeWav() {
    const sampleRate = 44100;
    const durationMs = 120;
    final numSamples = (sampleRate * durationMs / 1000).toInt();
    final samples = Float32List(numSamples);

    for (int i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      final progress = i / numSamples;
      final wave1 = sin(2 * pi * 587.33 * t);
      final wave2 = sin(2 * pi * 880.0 * t) * 0.7;
      final env = pow(1.0 - progress, 2.2);
      samples[i] = ((wave1 + wave2) * 0.6 * env).clamp(-1.0, 1.0);
    }
    return _createWavBuffer(samples, sampleRate);
  }

  Uint8List _generateUiClickWav() {
    const sampleRate = 44100;
    const durationMs = 25;
    final numSamples = (sampleRate * durationMs / 1000).toInt();
    final samples = Float32List(numSamples);

    for (int i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      final progress = i / numSamples;
      final freq = 2200.0 * (1.0 - progress * 0.5);
      final wave = sin(2 * pi * freq * t);
      final env = pow(1.0 - progress, 3.0);
      samples[i] = (wave * env).clamp(-1.0, 1.0);
    }
    return _createWavBuffer(samples, sampleRate);
  }

  // Zafer / Hedef Tamamlama Sesi: 3 tonlu neşeli zafer melodisi (C5 -> E5 -> G5)
  Uint8List _generateVictoryChimeWav() {
    const sampleRate = 44100;
    const durationMs = 380;
    final numSamples = (sampleRate * durationMs / 1000).toInt();
    final samples = Float32List(numSamples);

    final notes = [
      {'freq': 523.25, 'start': 0.00, 'end': 0.35}, // C5
      {'freq': 659.25, 'start': 0.28, 'end': 0.65}, // E5
      {'freq': 783.99, 'start': 0.58, 'end': 1.00}, // G5
    ];

    for (int i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      final globalProgress = i / numSamples;
      double sampleVal = 0.0;

      for (final note in notes) {
        final start = note['start']!;
        final end = note['end']!;
        if (globalProgress >= start && globalProgress <= end) {
          final noteProgress = (globalProgress - start) / (end - start);
          final freq = note['freq']!;
          final wave = sin(2 * pi * freq * t);
          final harmonic = sin(2 * pi * freq * 2 * t) * 0.3;
          final env = sin(pi * pow(noteProgress, 0.6));
          sampleVal += (wave + harmonic) * env * 0.45;
        }
      }
      samples[i] = sampleVal.clamp(-1.0, 1.0);
    }
    return _createWavBuffer(samples, sampleRate);
  }

  Uint8List _createWavBuffer(Float32List samples, int sampleRate) {
    final byteData = ByteData(44 + samples.length * 2);

    byteData.setUint8(0, 0x52);
    byteData.setUint8(1, 0x49);
    byteData.setUint8(2, 0x46);
    byteData.setUint8(3, 0x46);
    byteData.setUint32(4, 36 + samples.length * 2, Endian.little);
    byteData.setUint8(8, 0x57);
    byteData.setUint8(9, 0x41);
    byteData.setUint8(10, 0x56);
    byteData.setUint8(11, 0x45);

    byteData.setUint8(12, 0x66);
    byteData.setUint8(13, 0x6D);
    byteData.setUint8(14, 0x74);
    byteData.setUint8(15, 0x20);
    byteData.setUint32(16, 16, Endian.little);
    byteData.setUint16(20, 1, Endian.little);
    byteData.setUint16(22, 1, Endian.little);
    byteData.setUint32(24, sampleRate, Endian.little);
    byteData.setUint32(28, sampleRate * 2, Endian.little);
    byteData.setUint16(32, 2, Endian.little);
    byteData.setUint16(34, 16, Endian.little);

    byteData.setUint8(36, 0x64);
    byteData.setUint8(37, 0x61);
    byteData.setUint8(38, 0x74);
    byteData.setUint8(39, 0x61);
    byteData.setUint32(40, samples.length * 2, Endian.little);

    int offset = 44;
    for (int i = 0; i < samples.length; i++) {
      final sample = (samples[i] * 32767.0).toInt().clamp(-32768, 32767);
      byteData.setInt16(offset, sample, Endian.little);
      offset += 2;
    }

    return byteData.buffer.asUint8List();
  }
}
