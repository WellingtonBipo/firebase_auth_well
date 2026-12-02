import 'package:material_ui/material_ui.dart';

sealed class DevicePreview {
  static void enable({EdgeInsets? padding}) {}
  static DevicePreviewController get controller => DevicePreviewController._();
}

final class DevicePreviewController._() {
  DeviceSimulation? get simulation => null;
  void applyPreset(dynamic preset) {}
  Future<void> update(
    DeviceSimulation Function(DeviceSimulation current) mutate,
  ) async {}
}

class DevicePresets {
  static DevicePreset get iPhoneSe3 => DevicePreset();
  static DevicePreset get iPhone17 => DevicePreset();
  static DevicePreset get iPadAir13M2 => DevicePreset();
}

class DevicePreset {
  String get id => '';
  double? get portraitKeyboardHeight => null;
}

class DeviceSimulation {
  Brightness get platformBrightness => Brightness.light;

  String? get presetId => null;
  DeviceSimulation copyWith({
    Object? platformBrightness,
    double? keyboardInset,
  }) => DeviceSimulation();
}
