import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'ORBIT'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Safety. Trust. Innovation.'**
  String get appTagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navMedicalProfile.
  ///
  /// In en, this message translates to:
  /// **'Medical Profile'**
  String get navMedicalProfile;

  /// No description provided for @navContacts.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contacts'**
  String get navContacts;

  /// No description provided for @navIncidents.
  ///
  /// In en, this message translates to:
  /// **'Incidents'**
  String get navIncidents;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @navChatbot.
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get navChatbot;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get navProfile;

  /// No description provided for @navLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get navLogout;

  /// No description provided for @navDoctor.
  ///
  /// In en, this message translates to:
  /// **'My Doctor'**
  String get navDoctor;

  /// No description provided for @authLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get authLogin;

  /// No description provided for @authRegister.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get authRegister;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get authConfirmPassword;

  /// No description provided for @authFirstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get authFirstName;

  /// No description provided for @authLastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get authLastName;

  /// No description provided for @authPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get authPhone;

  /// No description provided for @authBraceletCode.
  ///
  /// In en, this message translates to:
  /// **'Bracelet Code'**
  String get authBraceletCode;

  /// No description provided for @authSelectDoctor.
  ///
  /// In en, this message translates to:
  /// **'Select Your Doctor'**
  String get authSelectDoctor;

  /// No description provided for @authDoctorPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Choose a doctor (optional)'**
  String get authDoctorPlaceholder;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get authForgotPassword;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get authNoAccount;

  /// No description provided for @authHasAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authHasAccount;

  /// No description provided for @authVerifyOtp.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get authVerifyOtp;

  /// No description provided for @authOtpSent.
  ///
  /// In en, this message translates to:
  /// **'A verification code was sent to your email.'**
  String get authOtpSent;

  /// No description provided for @authResendOtp.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get authResendOtp;

  /// No description provided for @authUserLogin.
  ///
  /// In en, this message translates to:
  /// **'User Login'**
  String get authUserLogin;

  /// No description provided for @authGuestLogin.
  ///
  /// In en, this message translates to:
  /// **'Guest Login'**
  String get authGuestLogin;

  /// No description provided for @authDoctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get authDoctor;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get authSignIn;

  /// No description provided for @authSigningIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in...'**
  String get authSigningIn;

  /// No description provided for @authDoctorSignIn.
  ///
  /// In en, this message translates to:
  /// **'Doctor Sign In'**
  String get authDoctorSignIn;

  /// No description provided for @authDoctorHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your doctor credentials to access your patients dashboard.'**
  String get authDoctorHint;

  /// No description provided for @authDoctorEmail.
  ///
  /// In en, this message translates to:
  /// **'Doctor Email'**
  String get authDoctorEmail;

  /// No description provided for @authAccessMedical.
  ///
  /// In en, this message translates to:
  /// **'Access Medical Profile'**
  String get authAccessMedical;

  /// No description provided for @authAccessing.
  ///
  /// In en, this message translates to:
  /// **'Accessing...'**
  String get authAccessing;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get authCreateAccount;

  /// No description provided for @authCreatingAccount.
  ///
  /// In en, this message translates to:
  /// **'Creating account...'**
  String get authCreatingAccount;

  /// No description provided for @authFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get authFullName;

  /// No description provided for @authVerifyEmail.
  ///
  /// In en, this message translates to:
  /// **'Verify Email'**
  String get authVerifyEmail;

  /// No description provided for @authVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying...'**
  String get authVerifying;

  /// No description provided for @authResendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get authResendCode;

  /// No description provided for @authSending.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get authSending;

  /// No description provided for @authDidntReceive.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive a code?'**
  String get authDidntReceive;

  /// No description provided for @authBackToRegister.
  ///
  /// In en, this message translates to:
  /// **'Back to Registration'**
  String get authBackToRegister;

  /// No description provided for @authCodeSentTo.
  ///
  /// In en, this message translates to:
  /// **'We\'ve sent a 6-digit code to'**
  String get authCodeSentTo;

  /// No description provided for @authEmergencyPortal.
  ///
  /// In en, this message translates to:
  /// **'Emergency Response Portal'**
  String get authEmergencyPortal;

  /// No description provided for @authResendSuccess.
  ///
  /// In en, this message translates to:
  /// **'Verification code resent!'**
  String get authResendSuccess;

  /// No description provided for @authResendFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to resend code. Please try again.'**
  String get authResendFailed;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get profileTitle;

  /// No description provided for @profileFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get profileFullName;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @profilePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get profilePhone;

  /// No description provided for @profileDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get profileDateOfBirth;

  /// No description provided for @profileGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get profileGender;

  /// No description provided for @profileNationality.
  ///
  /// In en, this message translates to:
  /// **'Nationality'**
  String get profileNationality;

  /// No description provided for @profileAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get profileAddress;

  /// No description provided for @profileCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get profileCity;

  /// No description provided for @profileUploadPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload Photo'**
  String get profileUploadPhoto;

  /// No description provided for @profileAssignedDoctor.
  ///
  /// In en, this message translates to:
  /// **'Assigned Doctor'**
  String get profileAssignedDoctor;

  /// No description provided for @profileSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get profileSaveChanges;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved successfully!'**
  String get profileSaved;

  /// No description provided for @medicalTitle.
  ///
  /// In en, this message translates to:
  /// **'Medical Profile'**
  String get medicalTitle;

  /// No description provided for @medicalBloodType.
  ///
  /// In en, this message translates to:
  /// **'Blood Type'**
  String get medicalBloodType;

  /// No description provided for @medicalHeight.
  ///
  /// In en, this message translates to:
  /// **'Height (cm)'**
  String get medicalHeight;

  /// No description provided for @medicalWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get medicalWeight;

  /// No description provided for @medicalBmi.
  ///
  /// In en, this message translates to:
  /// **'BMI'**
  String get medicalBmi;

  /// No description provided for @medicalAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get medicalAllergies;

  /// No description provided for @medicalChronicDiseases.
  ///
  /// In en, this message translates to:
  /// **'Chronic Diseases'**
  String get medicalChronicDiseases;

  /// No description provided for @medicalMedications.
  ///
  /// In en, this message translates to:
  /// **'Current Medications'**
  String get medicalMedications;

  /// No description provided for @medicalMedicationName.
  ///
  /// In en, this message translates to:
  /// **'Medication Name'**
  String get medicalMedicationName;

  /// No description provided for @medicalDosage.
  ///
  /// In en, this message translates to:
  /// **'Dosage'**
  String get medicalDosage;

  /// No description provided for @medicalFrequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get medicalFrequency;

  /// No description provided for @medicalSurgicalHistory.
  ///
  /// In en, this message translates to:
  /// **'Surgical History'**
  String get medicalSurgicalHistory;

  /// No description provided for @medicalProcedure.
  ///
  /// In en, this message translates to:
  /// **'Procedure'**
  String get medicalProcedure;

  /// No description provided for @medicalDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get medicalDate;

  /// No description provided for @medicalHospital.
  ///
  /// In en, this message translates to:
  /// **'Hospital'**
  String get medicalHospital;

  /// No description provided for @medicalFamilyHistory.
  ///
  /// In en, this message translates to:
  /// **'Family Medical History'**
  String get medicalFamilyHistory;

  /// No description provided for @medicalCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get medicalCondition;

  /// No description provided for @medicalRelation.
  ///
  /// In en, this message translates to:
  /// **'Relation'**
  String get medicalRelation;

  /// No description provided for @medicalDisability.
  ///
  /// In en, this message translates to:
  /// **'Disability / Special Needs'**
  String get medicalDisability;

  /// No description provided for @medicalSmokingStatus.
  ///
  /// In en, this message translates to:
  /// **'Smoking Status'**
  String get medicalSmokingStatus;

  /// No description provided for @medicalAlcoholStatus.
  ///
  /// In en, this message translates to:
  /// **'Alcohol Status'**
  String get medicalAlcoholStatus;

  /// No description provided for @medicalInsuranceProvider.
  ///
  /// In en, this message translates to:
  /// **'Insurance Provider'**
  String get medicalInsuranceProvider;

  /// No description provided for @medicalPolicyNumber.
  ///
  /// In en, this message translates to:
  /// **'Policy Number'**
  String get medicalPolicyNumber;

  /// No description provided for @medicalPrimaryContact.
  ///
  /// In en, this message translates to:
  /// **'Primary Emergency Contact'**
  String get medicalPrimaryContact;

  /// No description provided for @medicalSecondaryContact.
  ///
  /// In en, this message translates to:
  /// **'Secondary Emergency Contact'**
  String get medicalSecondaryContact;

  /// No description provided for @medicalLastCheckup.
  ///
  /// In en, this message translates to:
  /// **'Last Medical Checkup Date'**
  String get medicalLastCheckup;

  /// No description provided for @medicalVaccinations.
  ///
  /// In en, this message translates to:
  /// **'Vaccination Records'**
  String get medicalVaccinations;

  /// No description provided for @medicalVaccineName.
  ///
  /// In en, this message translates to:
  /// **'Vaccine Name'**
  String get medicalVaccineName;

  /// No description provided for @medicalEmergencyNotes.
  ///
  /// In en, this message translates to:
  /// **'Emergency Notes'**
  String get medicalEmergencyNotes;

  /// No description provided for @medicalAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get medicalAddItem;

  /// No description provided for @medicalRemoveItem.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get medicalRemoveItem;

  /// No description provided for @medicalSave.
  ///
  /// In en, this message translates to:
  /// **'Save Medical Profile'**
  String get medicalSave;

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboardTitle;

  /// No description provided for @dashboardWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get dashboardWelcome;

  /// No description provided for @dashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your real-time health monitoring dashboard'**
  String get dashboardSubtitle;

  /// No description provided for @dashboardHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart Rate'**
  String get dashboardHeartRate;

  /// No description provided for @dashboardBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get dashboardBattery;

  /// No description provided for @dashboardLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get dashboardLocation;

  /// No description provided for @dashboardStatus.
  ///
  /// In en, this message translates to:
  /// **'Device Status'**
  String get dashboardStatus;

  /// No description provided for @dashboardOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get dashboardOnline;

  /// No description provided for @dashboardOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get dashboardOffline;

  /// No description provided for @dashboardTriggerSOS.
  ///
  /// In en, this message translates to:
  /// **'Trigger SOS'**
  String get dashboardTriggerSOS;

  /// No description provided for @dashboardSosActive.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get dashboardSosActive;

  /// No description provided for @dashboardBpm.
  ///
  /// In en, this message translates to:
  /// **'BPM'**
  String get dashboardBpm;

  /// No description provided for @dashboardWaitingForData.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Sensor Data…'**
  String get dashboardWaitingForData;

  /// No description provided for @dashboardWaitingDesc.
  ///
  /// In en, this message translates to:
  /// **'No readings yet. Data will appear automatically once the bracelet sends its first reading.'**
  String get dashboardWaitingDesc;

  /// No description provided for @dashboardEmergencySignal.
  ///
  /// In en, this message translates to:
  /// **'🚨 EMERGENCY SIGNAL'**
  String get dashboardEmergencySignal;

  /// No description provided for @dashboardEmergencySignalDesc.
  ///
  /// In en, this message translates to:
  /// **'Emergency signal received from bracelet!'**
  String get dashboardEmergencySignalDesc;

  /// No description provided for @dashboardEmergencyActive.
  ///
  /// In en, this message translates to:
  /// **'EMERGENCY ACTIVE'**
  String get dashboardEmergencyActive;

  /// No description provided for @dashboardTriggered.
  ///
  /// In en, this message translates to:
  /// **'Triggered'**
  String get dashboardTriggered;

  /// No description provided for @dashboardCancelEmergency.
  ///
  /// In en, this message translates to:
  /// **'Cancel Emergency'**
  String get dashboardCancelEmergency;

  /// No description provided for @dashboardBraceletCode.
  ///
  /// In en, this message translates to:
  /// **'Your Emergency Bracelet Code'**
  String get dashboardBraceletCode;

  /// No description provided for @dashboardLocationTracking.
  ///
  /// In en, this message translates to:
  /// **'📍 Location Tracking'**
  String get dashboardLocationTracking;

  /// No description provided for @dashboardCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current Location'**
  String get dashboardCurrentLocation;

  /// No description provided for @dashboardWaitingForLocation.
  ///
  /// In en, this message translates to:
  /// **'Waiting for data…'**
  String get dashboardWaitingForLocation;

  /// No description provided for @dashboardDeviceOffline.
  ///
  /// In en, this message translates to:
  /// **'Device offline'**
  String get dashboardDeviceOffline;

  /// No description provided for @dashboardSignal.
  ///
  /// In en, this message translates to:
  /// **'Signal'**
  String get dashboardSignal;

  /// No description provided for @dashboardMaxContacts.
  ///
  /// In en, this message translates to:
  /// **'/5 maximum'**
  String get dashboardMaxContacts;

  /// No description provided for @dashboardQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get dashboardQuickActions;

  /// No description provided for @dashboardUpdateProfile.
  ///
  /// In en, this message translates to:
  /// **'Update Profile'**
  String get dashboardUpdateProfile;

  /// No description provided for @dashboardReportIncident.
  ///
  /// In en, this message translates to:
  /// **'Report Incident'**
  String get dashboardReportIncident;

  /// No description provided for @dashboardAddContact.
  ///
  /// In en, this message translates to:
  /// **'Add Contact'**
  String get dashboardAddContact;

  /// No description provided for @dashboardSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get dashboardSettings;

  /// No description provided for @dashboardEmergencyContacts.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contacts'**
  String get dashboardEmergencyContacts;

  /// No description provided for @dashboardManageContacts.
  ///
  /// In en, this message translates to:
  /// **'Manage Contacts'**
  String get dashboardManageContacts;

  /// No description provided for @dashboardNoContactsYet.
  ///
  /// In en, this message translates to:
  /// **'No emergency contacts yet'**
  String get dashboardNoContactsYet;

  /// No description provided for @dashboardCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get dashboardCall;

  /// No description provided for @dashboardHrLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get dashboardHrLow;

  /// No description provided for @dashboardHrElevated.
  ///
  /// In en, this message translates to:
  /// **'Elevated'**
  String get dashboardHrElevated;

  /// No description provided for @dashboardHrHighNormal.
  ///
  /// In en, this message translates to:
  /// **'High Normal'**
  String get dashboardHrHighNormal;

  /// No description provided for @dashboardHrNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get dashboardHrNormal;

  /// No description provided for @dashboardAlertEmergency.
  ///
  /// In en, this message translates to:
  /// **'🚨 EMERGENCY signal received from bracelet!'**
  String get dashboardAlertEmergency;

  /// No description provided for @dashboardAlertHrLow.
  ///
  /// In en, this message translates to:
  /// **'⚠️ Pulse TOO LOW: {bpm} BPM (Min: {min})'**
  String dashboardAlertHrLow(int bpm, int min);

  /// No description provided for @dashboardAlertHrHigh.
  ///
  /// In en, this message translates to:
  /// **'⚠️ Pulse TOO HIGH: {bpm} BPM (Max: {max})'**
  String dashboardAlertHrHigh(int bpm, int max);

  /// No description provided for @dashboardAlertLocation.
  ///
  /// In en, this message translates to:
  /// **'⚠️ LOCATION OUT OF BOUNDS!\nLat: {lat}, Lng: {lng}'**
  String dashboardAlertLocation(String lat, String lng);

  /// No description provided for @contactsTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contacts'**
  String get contactsTitle;

  /// No description provided for @contactsCount.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contacts ({count}/5)'**
  String contactsCount(int count);

  /// No description provided for @contactsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Contact'**
  String get contactsAdd;

  /// No description provided for @contactsAddFirst.
  ///
  /// In en, this message translates to:
  /// **'Add Your First Contact'**
  String get contactsAddFirst;

  /// No description provided for @contactsNoContacts.
  ///
  /// In en, this message translates to:
  /// **'No Emergency Contacts'**
  String get contactsNoContacts;

  /// No description provided for @contactsNoContactsYet.
  ///
  /// In en, this message translates to:
  /// **'No emergency contacts added yet.'**
  String get contactsNoContactsYet;

  /// No description provided for @contactsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Contact'**
  String get contactsEdit;

  /// No description provided for @contactsUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update Contact'**
  String get contactsUpdate;

  /// No description provided for @contactsSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get contactsSaving;

  /// No description provided for @contactsName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get contactsName;

  /// No description provided for @contactsRelationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get contactsRelationship;

  /// No description provided for @contactsPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get contactsPhone;

  /// No description provided for @contactsEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get contactsEmail;

  /// No description provided for @contactsPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get contactsPriority;

  /// No description provided for @contactsPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get contactsPrimary;

  /// No description provided for @contactsSecondary.
  ///
  /// In en, this message translates to:
  /// **'Secondary'**
  String get contactsSecondary;

  /// No description provided for @contactsTertiary.
  ///
  /// In en, this message translates to:
  /// **'Tertiary'**
  String get contactsTertiary;

  /// No description provided for @contactsNotifPrefs.
  ///
  /// In en, this message translates to:
  /// **'Notification Preferences'**
  String get contactsNotifPrefs;

  /// No description provided for @contactsCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get contactsCall;

  /// No description provided for @contactsSms.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get contactsSms;

  /// No description provided for @contactsEmailNotif.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get contactsEmailNotif;

  /// No description provided for @contactsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Contact'**
  String get contactsDeleteTitle;

  /// No description provided for @contactsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {name}?'**
  String contactsDeleteConfirm(String name);

  /// No description provided for @incidentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Incident Reports'**
  String get incidentsTitle;

  /// No description provided for @incidentsReport.
  ///
  /// In en, this message translates to:
  /// **'Report Incident'**
  String get incidentsReport;

  /// No description provided for @incidentsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Incident'**
  String get incidentsEdit;

  /// No description provided for @incidentsUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get incidentsUpdate;

  /// No description provided for @incidentsUpdating.
  ///
  /// In en, this message translates to:
  /// **'Updating...'**
  String get incidentsUpdating;

  /// No description provided for @incidentsReporting.
  ///
  /// In en, this message translates to:
  /// **'Reporting...'**
  String get incidentsReporting;

  /// No description provided for @incidentsNoIncidents.
  ///
  /// In en, this message translates to:
  /// **'No Incidents Reported'**
  String get incidentsNoIncidents;

  /// No description provided for @incidentsType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get incidentsType;

  /// No description provided for @incidentsSeverity.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get incidentsSeverity;

  /// No description provided for @incidentsAllTypes.
  ///
  /// In en, this message translates to:
  /// **'All Types'**
  String get incidentsAllTypes;

  /// No description provided for @incidentsAllSeverity.
  ///
  /// In en, this message translates to:
  /// **'All Severity'**
  String get incidentsAllSeverity;

  /// No description provided for @incidentsFall.
  ///
  /// In en, this message translates to:
  /// **'Fall'**
  String get incidentsFall;

  /// No description provided for @incidentsAccident.
  ///
  /// In en, this message translates to:
  /// **'Accident'**
  String get incidentsAccident;

  /// No description provided for @incidentsMedical.
  ///
  /// In en, this message translates to:
  /// **'Medical Emergency'**
  String get incidentsMedical;

  /// No description provided for @incidentsOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get incidentsOther;

  /// No description provided for @incidentsLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get incidentsLow;

  /// No description provided for @incidentsMediumSev.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get incidentsMediumSev;

  /// No description provided for @incidentsHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get incidentsHigh;

  /// No description provided for @incidentsCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get incidentsCritical;

  /// No description provided for @incidentsDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get incidentsDescription;

  /// No description provided for @incidentsLatitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get incidentsLatitude;

  /// No description provided for @incidentsLongitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get incidentsLongitude;

  /// No description provided for @incidentsWitnesses.
  ///
  /// In en, this message translates to:
  /// **'Witnesses (comma-separated)'**
  String get incidentsWitnesses;

  /// No description provided for @incidentsShareCommunity.
  ///
  /// In en, this message translates to:
  /// **'Share with community'**
  String get incidentsShareCommunity;

  /// No description provided for @incidentsShared.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get incidentsShared;

  /// No description provided for @incidentsWitnessesLabel.
  ///
  /// In en, this message translates to:
  /// **'Witnesses'**
  String get incidentsWitnessesLabel;

  /// No description provided for @incidentsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Incident'**
  String get incidentsDeleteTitle;

  /// No description provided for @incidentsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this incident?'**
  String get incidentsDeleteConfirm;

  /// No description provided for @chatbotTitle.
  ///
  /// In en, this message translates to:
  /// **'ORBIT Assistant'**
  String get chatbotTitle;

  /// No description provided for @chatbotPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Ask me anything about ORBIT...'**
  String get chatbotPlaceholder;

  /// No description provided for @chatbotSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatbotSend;

  /// No description provided for @chatbotSetup.
  ///
  /// In en, this message translates to:
  /// **'How to set up?'**
  String get chatbotSetup;

  /// No description provided for @chatbotSos.
  ///
  /// In en, this message translates to:
  /// **'How does SOS work?'**
  String get chatbotSos;

  /// No description provided for @chatbotBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery life?'**
  String get chatbotBattery;

  /// No description provided for @chatbotHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart rate info'**
  String get chatbotHeartRate;

  /// No description provided for @chatbotPrice.
  ///
  /// In en, this message translates to:
  /// **'Product prices'**
  String get chatbotPrice;

  /// No description provided for @doctorMyDoctor.
  ///
  /// In en, this message translates to:
  /// **'My Doctor'**
  String get doctorMyDoctor;

  /// No description provided for @doctorSpecialty.
  ///
  /// In en, this message translates to:
  /// **'Specialty'**
  String get doctorSpecialty;

  /// No description provided for @doctorCallDoctor.
  ///
  /// In en, this message translates to:
  /// **'Call Doctor'**
  String get doctorCallDoctor;

  /// No description provided for @doctorPortal.
  ///
  /// In en, this message translates to:
  /// **'Doctor Portal'**
  String get doctorPortal;

  /// No description provided for @doctorPatients.
  ///
  /// In en, this message translates to:
  /// **'My Patients'**
  String get doctorPatients;

  /// No description provided for @doctorNoPatients.
  ///
  /// In en, this message translates to:
  /// **'No patients assigned yet.'**
  String get doctorNoPatients;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsDark.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get settingsDark;

  /// No description provided for @settingsLight.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get settingsLight;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Data'**
  String get settingsPrivacy;

  /// No description provided for @settingsProfileVisible.
  ///
  /// In en, this message translates to:
  /// **'Profile Visible'**
  String get settingsProfileVisible;

  /// No description provided for @settingsLocationSharing.
  ///
  /// In en, this message translates to:
  /// **'Location Sharing'**
  String get settingsLocationSharing;

  /// No description provided for @settingsSafetyThresholds.
  ///
  /// In en, this message translates to:
  /// **'Safety Thresholds'**
  String get settingsSafetyThresholds;

  /// No description provided for @settingsHighHr.
  ///
  /// In en, this message translates to:
  /// **'High Heart Rate (bpm)'**
  String get settingsHighHr;

  /// No description provided for @settingsLowHr.
  ///
  /// In en, this message translates to:
  /// **'Low Heart Rate (bpm)'**
  String get settingsLowHr;

  /// No description provided for @settingsGeofence.
  ///
  /// In en, this message translates to:
  /// **'Geofence Radius (meters)'**
  String get settingsGeofence;

  /// No description provided for @settingsSave.
  ///
  /// In en, this message translates to:
  /// **'Save Settings'**
  String get settingsSave;

  /// No description provided for @settingsSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get settingsSaving;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved!'**
  String get settingsSaved;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get commonLoading;

  /// No description provided for @commonError.
  ///
  /// In en, this message translates to:
  /// **'An error occurred'**
  String get commonError;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get commonSubmit;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonNoData.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get commonNoData;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
