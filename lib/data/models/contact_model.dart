class NotificationPreferences {
  final bool call;
  final bool sms;
  final bool email;

  NotificationPreferences({
    this.call = true,
    this.sms = true,
    this.email = true,
  });

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    return NotificationPreferences(
      call: json['call'] ?? true,
      sms: json['sms'] ?? true,
      email: json['email'] ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'call': call,
        'sms': sms,
        'email': email,
      };
}

class ContactModel {
  final String? id;
  final String userId;
  final String name;
  final String relationship;
  final String phone;
  final String email;
  final String priority;
  final NotificationPreferences notificationPreferences;

  ContactModel({
    this.id,
    this.userId = '',
    required this.name,
    required this.relationship,
    required this.phone,
    required this.email,
    this.priority = 'Primary',
    NotificationPreferences? notificationPreferences,
  }) : notificationPreferences = notificationPreferences ?? NotificationPreferences();

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      id: json['_id'] ?? json['id'],
      userId: json['userId'] ?? '',
      name: json['name'] ?? '',
      relationship: json['relationship'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      priority: json['priority'] ?? 'Primary',
      notificationPreferences: json['notificationPreferences'] != null
          ? NotificationPreferences.fromJson(json['notificationPreferences'])
          : NotificationPreferences(),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'relationship': relationship,
        'phone': phone,
        'email': email,
        'priority': priority,
        'notificationPreferences': notificationPreferences.toJson(),
      };
}
