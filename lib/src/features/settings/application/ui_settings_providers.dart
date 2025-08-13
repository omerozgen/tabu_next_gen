import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../../../core/hive/hive_manager.dart';

class UiSettings {
  final bool soundEnabled;
  final bool hapticsEnabled;

  const UiSettings({required this.soundEnabled, required this.hapticsEnabled});

  UiSettings copyWith({bool? soundEnabled, bool? hapticsEnabled}) => UiSettings(
    soundEnabled: soundEnabled ?? this.soundEnabled,
    hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
  );
}

final uiSettingsProvider = NotifierProvider<UiSettingsViewModel, UiSettings>(
  UiSettingsViewModel.new,
);

class UiSettingsViewModel extends Notifier<UiSettings> {
  static const String _keySound = 'sound_enabled';
  static const String _keyHaptics = 'haptics_enabled';

  @override
  UiSettings build() {
    _load();
    return const UiSettings(soundEnabled: true, hapticsEnabled: true);
  }

  void _load() {
    final box = Hive.box(HiveManager.metaBoxName);
    final sound = box.get(_keySound) as bool?;
    final haptics = box.get(_keyHaptics) as bool?;
    if (sound != null || haptics != null) {
      state = UiSettings(
        soundEnabled: sound ?? state.soundEnabled,
        hapticsEnabled: haptics ?? state.hapticsEnabled,
      );
    }
  }

  Future<void> setSoundEnabled(bool value) async {
    state = state.copyWith(soundEnabled: value);
    final box = Hive.box(HiveManager.metaBoxName);
    await box.put(_keySound, value);
  }

  Future<void> setHapticsEnabled(bool value) async {
    state = state.copyWith(hapticsEnabled: value);
    final box = Hive.box(HiveManager.metaBoxName);
    await box.put(_keyHaptics, value);
  }
}
