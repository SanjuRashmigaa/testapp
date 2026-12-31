import 'package:material_ui/material_ui.dart';

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.urgentAlertsEnabled = true,
    this.neighborhoodOnly = false,
  });

  final ThemeMode themeMode;
  final bool urgentAlertsEnabled;
  final bool neighborhoodOnly;

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? urgentAlertsEnabled,
    bool? neighborhoodOnly,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      urgentAlertsEnabled: urgentAlertsEnabled ?? this.urgentAlertsEnabled,
      neighborhoodOnly: neighborhoodOnly ?? this.neighborhoodOnly,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.name,
        'urgentAlertsEnabled': urgentAlertsEnabled,
        'neighborhoodOnly': neighborhoodOnly,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final modeName = json['themeMode'] as String?;
    final parsedMode = ThemeMode.values.firstWhere(
      (m) => m.name == modeName,
      orElse: () => ThemeMode.system,
    );

    return AppSettings(
      themeMode: parsedMode,
      urgentAlertsEnabled: json['urgentAlertsEnabled'] as bool? ?? true,
      neighborhoodOnly: json['neighborhoodOnly'] as bool? ?? false,
    );
  }
}
