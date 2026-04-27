class SettingsNotifications {
  final bool emergencyAlerts;
  final bool healthAlerts;
  final String frequency;

  SettingsNotifications({
    this.emergencyAlerts = true,
    this.healthAlerts = true,
    this.frequency = 'Immediate',
  });

  factory SettingsNotifications.fromJson(Map<String, dynamic> json) => SettingsNotifications(
        emergencyAlerts: json['emergencyAlerts'] ?? true,
        healthAlerts: json['healthAlerts'] ?? true,
        frequency: json['frequency'] ?? 'Immediate',
      );

  Map<String, dynamic> toJson() => {
        'emergencyAlerts': emergencyAlerts,
        'healthAlerts': healthAlerts,
        'frequency': frequency,
      };
}

class SettingsPrivacy {
  final bool profileVisible;
  final bool locationSharing;
  final String dataRetention;

  SettingsPrivacy({
    this.profileVisible = true,
    this.locationSharing = true,
    this.dataRetention = '90',
  });

  factory SettingsPrivacy.fromJson(Map<String, dynamic> json) => SettingsPrivacy(
        profileVisible: json['profileVisible'] ?? true,
        locationSharing: json['locationSharing'] ?? true,
        dataRetention: json['dataRetention']?.toString() ?? '90',
      );

  Map<String, dynamic> toJson() => {
        'profileVisible': profileVisible,
        'locationSharing': locationSharing,
        'dataRetention': dataRetention,
      };
}

class SettingsSafety {
  final int heartRateHighThreshold;
  final int heartRateLowThreshold;
  final int geofenceRadius;
  final int inactivityTimeout;
  final double minLatitude;
  final double maxLatitude;
  final double minLongitude;
  final double maxLongitude;

  SettingsSafety({
    this.heartRateHighThreshold = 120,
    this.heartRateLowThreshold = 50,
    this.geofenceRadius = 1000,
    this.inactivityTimeout = 3600,
    this.minLatitude = 30.0,
    this.maxLatitude = 31.0,
    this.minLongitude = 31.0,
    this.maxLongitude = 32.0,
  });

  factory SettingsSafety.fromJson(Map<String, dynamic> json) => SettingsSafety(
        heartRateHighThreshold: json['heartRateHighThreshold'] ?? 120,
        heartRateLowThreshold: json['heartRateLowThreshold'] ?? 50,
        geofenceRadius: json['geofenceRadius'] ?? 1000,
        inactivityTimeout: json['inactivityTimeout'] ?? 3600,
        minLatitude: (json['minLatitude'] as num?)?.toDouble() ?? 30.0,
        maxLatitude: (json['maxLatitude'] as num?)?.toDouble() ?? 31.0,
        minLongitude: (json['minLongitude'] as num?)?.toDouble() ?? 31.0,
        maxLongitude: (json['maxLongitude'] as num?)?.toDouble() ?? 32.0,
      );

  Map<String, dynamic> toJson() => {
        'heartRateHighThreshold': heartRateHighThreshold,
        'heartRateLowThreshold': heartRateLowThreshold,
        'geofenceRadius': geofenceRadius,
        'inactivityTimeout': inactivityTimeout,
        'minLatitude': minLatitude,
        'maxLatitude': maxLatitude,
        'minLongitude': minLongitude,
        'maxLongitude': maxLongitude,
      };
}

class SettingsModel {
  final String? id;
  final String userId;
  final String usageMode;
  final SettingsNotifications notifications;
  final SettingsPrivacy privacy;
  final SettingsSafety safety;
  final bool darkMode;

  SettingsModel({
    this.id,
    this.userId = '',
    this.usageMode = 'Individual',
    SettingsNotifications? notifications,
    SettingsPrivacy? privacy,
    SettingsSafety? safety,
    this.darkMode = true,
  })  : notifications = notifications ?? SettingsNotifications(),
        privacy = privacy ?? SettingsPrivacy(),
        safety = safety ?? SettingsSafety();

  factory SettingsModel.fromJson(Map<String, dynamic> json) => SettingsModel(
        id: json['_id'] ?? json['id'],
        userId: json['userId'] ?? '',
        usageMode: json['usageMode'] ?? 'Individual',
        notifications: json['notifications'] != null
            ? SettingsNotifications.fromJson(json['notifications'])
            : SettingsNotifications(),
        privacy: json['privacy'] != null
            ? SettingsPrivacy.fromJson(json['privacy'])
            : SettingsPrivacy(),
        safety: json['safety'] != null
            ? SettingsSafety.fromJson(json['safety'])
            : SettingsSafety(),
        darkMode: json['darkMode'] ?? true,
      );

  Map<String, dynamic> toJson() => {
        'usageMode': usageMode,
        'notifications': notifications.toJson(),
        'privacy': privacy.toJson(),
        'safety': safety.toJson(),
        'darkMode': darkMode,
      };

  SettingsModel copyWith({
    String? usageMode,
    SettingsNotifications? notifications,
    SettingsPrivacy? privacy,
    SettingsSafety? safety,
    bool? darkMode,
  }) {
    return SettingsModel(
      id: id,
      userId: userId,
      usageMode: usageMode ?? this.usageMode,
      notifications: notifications ?? this.notifications,
      privacy: privacy ?? this.privacy,
      safety: safety ?? this.safety,
      darkMode: darkMode ?? this.darkMode,
    );
  }
}
