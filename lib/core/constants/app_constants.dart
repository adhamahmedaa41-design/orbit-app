class AppConstants {
  AppConstants._();

  static const String appName = 'ORBIT';
  static const String tokenKey = 'orbit_auth_token';
  static const String themeKey = 'orbit_dark_mode';

  // Home page
  static const String badgeText = 'Wearable Safety and Health Platform';
  static const String headline = 'Always around you';
  static const String subtext =
      'ORBIT pairs a smart medical bracelet with a powerful health platform — '
      'continuous vitals tracking, one-tap SOS alerts, and instant guest access for first responders.';

  // Login
  static const String guestInfo = 'Enter the bracelet code for emergency access to medical profile (read-only)';
  static const String braceletHelper = 'Alphanumeric, minimum 6 characters';

  // Register
  static const String registerTitle = 'Create Account';
  static const String registerSubtitle = 'Join ORBIT for comprehensive health monitoring';
  static const String braceletFieldHelper =
      'Your medical bracelet ID. Alphanumeric + dashes, min 6 characters. Used for guest access.';
  static const String passwordHelper = 'Min. 8 characters';
  static const String otpTitle = 'Verify Your Email';
  static const String otpExpiry = 'Code expires in 10 minutes';

  // Dashboard
  static const String braceletCardHelper =
      'Share this code with emergency personnel for instant access to your medical profile';
  static const String locationLive = 'Live tracking active';

  // Emergency portal
  static const String portalTitle = 'Emergency Response Portal';
  static const String portalSubtext =
      'For emergency personnel and authorized responders. Enter the patient\'s bracelet code for instant access to critical medical information.';

  // Medical profile guest banner
  static const String guestBannerTitle = 'Guest Access';
  static const String guestBannerText =
      'You are viewing this profile in read-only mode. Only the profile owner can make changes.';

  // Features
  static const List<Map<String, String>> features = [
    {
      'title': 'Real-Time Vitals',
      'description': 'Continuous heart rate monitoring and health tracking through your smart bracelet',
    },
    {
      'title': 'Guest Access',
      'description': 'Emergency responders can access your medical profile instantly with your bracelet code',
    },
    {
      'title': 'Secure and Private',
      'description': 'Your health data is encrypted and only accessible to authorized users',
    },
    {
      'title': 'One-Tap SOS',
      'description': 'Instantly alert emergency contacts and share your location with a single tap',
    },
    {
      'title': 'Smart Dashboard',
      'description': 'Real-time insights into your health metrics, device status, and safety data',
    },
  ];

  // Contact form
  static const String contactSectionTitle = 'Get in Touch';
  static const String contactSectionSubtitle = 'Have questions? We\'d love to hear from you.';
}
