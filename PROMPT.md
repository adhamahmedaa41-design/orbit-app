# ORBIT Smart Safety Bracelet — Flutter Mobile App Development Prompt

## PROJECT CONTEXT

You are building a **Flutter/Dart mobile application** called **ORBIT — Smart Safety Bracelet** inside the `orbit-app` folder. This app is the mobile counterpart of an existing MERN-stack website located in the `test orb/test orb/` folder. The design reference for the app is in the `Reviewprojectdetails-main/` folder.

**Key principle:** The mobile app must connect to the **exact same backend API and MongoDB database** as the existing website. Do NOT create a new backend or database — reuse the existing one.

---

## EXISTING BACKEND (DO NOT MODIFY — CONNECT TO IT)

The backend is a **Node.js/Express/TypeScript** server running on **port 5000**. The app must make HTTP requests to this backend.

### Base URL
```
http://<SERVER_IP>:5000
```
Use a configurable base URL (environment variable or config file) so it can be changed for production.

### Database
- **MongoDB Atlas** via Mongoose
- Connection: `mongodb+srv://samakhaled102_db_user:orb123@orbit.cdlw8gq.mongodb.net/`
- Database name: `orbit-safety`
- The app does NOT connect to MongoDB directly — it communicates through the REST API.

### Authentication System (JWT-based)

The app must implement the **exact same auth flow** as the website:

**Registration:**
1. `POST /api/auth/register` — body: `{ email, password, name, braceletCode }`
2. Server validates input, hashes password (bcrypt, 12 rounds), generates 6-digit OTP, sends email
3. User is created with `isVerified: false`
4. `POST /api/auth/verify-otp` — body: `{ email, otp }` → returns JWT token on success

**Login:**
1. `POST /api/auth/login` — body: `{ email, password }` → returns `{ token, user }` on success
2. If user is unverified (403 response with `isVerified: false`), redirect to OTP verification screen

**Guest Login:**
1. `POST /api/auth/guest-login` — body: `{ braceletCode }` → returns `{ token, user }` with `role: 'guest'`
2. Guests can only view medical profile (read-only)

**Password Reset:**
1. `POST /api/auth/forgot-password` — body: `{ email }` → sends reset email
2. `POST /api/auth/reset-password` — body: `{ token, password }` → resets password

**Token Management:**
- JWT tokens are sent as `Authorization: Bearer <token>` header on all protected requests
- Token expires in 2 days
- On 401 response, clear stored token and redirect to login
- Store token securely using `flutter_secure_storage`

**User Roles:**
- `user` — Full access to all features
- `admin` — Full access (same as user currently)
- `guest` — Read-only access to medical profile only

### API Endpoints

**Auth Routes** (`/api/auth`):
| Method | Path | Auth | Body |
|--------|------|------|------|
| POST | `/api/auth/register` | Public | `{ email, password, name, braceletCode }` |
| POST | `/api/auth/verify-otp` | Public | `{ email, otp }` |
| POST | `/api/auth/login` | Public | `{ email, password }` |
| POST | `/api/auth/guest-login` | Public | `{ braceletCode }` |
| POST | `/api/auth/resend-otp` | Public | `{ email }` |
| POST | `/api/auth/forgot-password` | Public | `{ email }` |
| POST | `/api/auth/reset-password` | Public | `{ token, password }` |
| GET | `/api/auth/me` | Protected | — |

**User Routes** (`/api/users`):
| Method | Path | Auth | Body |
|--------|------|------|------|
| GET | `/api/users/me` | Protected | — |
| PUT | `/api/users/me` | Protected | `{ name, bio, profilePic }` |

**Health/Medical Routes** (`/api/health`):
| Method | Path | Auth | Body |
|--------|------|------|------|
| GET | `/api/health` | Protected | — |
| PUT | `/api/health` | Protected | `{ bloodType, allergies, medications, medicalConditions, insuranceProvider, insuranceId, emergencyNotes }` |

**Contact Routes** (`/api/contacts`):
| Method | Path | Auth | Body |
|--------|------|------|------|
| GET | `/api/contacts` | Protected | — |
| POST | `/api/contacts` | Protected | `{ name, relationship, phone, email, priority, notificationPreferences }` |
| PUT | `/api/contacts/:id` | Protected | Same as create |
| DELETE | `/api/contacts/:id` | Protected | — |

**Incident Routes** (`/api/incidents`):
| Method | Path | Auth | Body |
|--------|------|------|------|
| GET | `/api/incidents` | Protected | — |
| GET | `/api/incidents/community/incidents` | Public | — |
| POST | `/api/incidents` | Protected | `{ type, severity, description, location, witnesses, communityShared }` |
| PUT | `/api/incidents/:id` | Protected | Same as create |
| DELETE | `/api/incidents/:id` | Protected | — |

**Settings Routes** (`/api/settings`):
| Method | Path | Auth | Body |
|--------|------|------|------|
| GET | `/api/settings` | Protected | — |
| PUT | `/api/settings` | Protected | `{ usageMode, notifications, privacy, safety, darkMode }` |

**SOS Routes** (`/api/sos`):
| Method | Path | Auth | Body |
|--------|------|------|------|
| POST | `/api/sos/trigger` | Protected | `{ location, heartRate }` |
| GET | `/api/sos` | Protected | — |
| POST | `/api/sos/:id/acknowledge` | Protected | — |
| POST | `/api/sos/:id/resolve` | Protected | `{ notes }` |
| GET | `/api/sos/public/:braceletCode` | Public | — |

### Data Models

**User:**
```json
{
  "email": "string (unique, lowercase)",
  "name": "string",
  "password": "string (hashed)",
  "role": "user | admin | guest",
  "braceletCode": "string (unique, alphanumeric, 6-20 chars)",
  "isVerified": "boolean",
  "profilePic": "string (URL)",
  "bio": "string"
}
```

**Health (Medical Profile):**
```json
{
  "userId": "ObjectId (ref User)",
  "bloodType": "string (A+, A-, B+, B-, AB+, AB-, O+, O-)",
  "allergies": ["string"],
  "medications": ["string"],
  "medicalConditions": ["string"],
  "insuranceProvider": "string",
  "insuranceId": "string",
  "emergencyNotes": "string"
}
```

**Contact (Emergency Contact):**
```json
{
  "userId": "ObjectId (ref User)",
  "name": "string",
  "relationship": "string",
  "phone": "string",
  "email": "string",
  "priority": "Primary | Secondary | Tertiary",
  "notificationPreferences": {
    "call": "boolean",
    "sms": "boolean",
    "email": "boolean"
  }
}
```

**Incident:**
```json
{
  "userId": "ObjectId (ref User)",
  "type": "Fall | Accident | Medical Emergency | Other",
  "severity": "Low | Medium | High | Critical",
  "description": "string",
  "location": { "latitude": "number", "longitude": "number" },
  "witnesses": ["string"],
  "communityShared": "boolean",
  "timestamp": "Date"
}
```

**Settings:**
```json
{
  "userId": "ObjectId (ref User, unique)",
  "usageMode": "Individual | Family | Professional",
  "notifications": {
    "emergencyAlerts": "boolean",
    "healthAlerts": "boolean",
    "frequency": "string"
  },
  "privacy": {
    "profileVisible": "boolean",
    "locationSharing": "boolean",
    "dataRetention": "string"
  },
  "safety": {
    "heartRateHighThreshold": "number (default 120)",
    "heartRateLowThreshold": "number (default 50)",
    "geofenceRadius": "number (default 1000)",
    "inactivityTimeout": "number (default 3600)"
  },
  "darkMode": "boolean"
}
```

**EmergencyEvent (SOS):**
```json
{
  "userId": "ObjectId (ref User)",
  "status": "created | acknowledged | resolved",
  "triggeredAt": "Date",
  "acknowledgedAt": "Date",
  "resolvedAt": "Date",
  "notificationsSent": ["ObjectId (ref Contact)"],
  "location": { "latitude": "number", "longitude": "number" },
  "heartRate": "number",
  "notes": "string"
}
```

---

## APP DESIGN SPECIFICATION

The Flutter app must **exactly replicate** the design from the `Reviewprojectdetails-main/` folder. Here is the complete design specification:

### Brand Identity & Colors

**Primary:** Crimson `#DC143C`
**Accent:** `#FF3333`

**Full red palette:**
- red-950: `#330000`
- red-900: `#660000`
- red-800: `#8B0000`
- red-700: `#B22222`
- red-600: `#DC143C`
- red-500: `#FF0000`
- red-400: `#FF3333`
- red-300: `#FF6B6B`
- red-200: `#FFB3B3`
- red-100: `#FFCCCC`

**Dark Mode (default):**
- Background: `#1f1f1f`
- Surface: `#2a2a2a`
- Inset: `#0f0f0f`
- Elevated: `#3a3a3a`
- Foreground: `#ffffff`
- Foreground secondary: `rgba(255,255,255,0.8)`
- Foreground muted: `rgba(255,255,255,0.6)`
- Foreground faint: `rgba(255,255,255,0.4)`
- Border default: `rgba(255,255,255,0.06)`
- Border accent: `rgba(220,20,60,0.3)`

**Light Mode:**
- Background: `#f8f9fa`
- Surface: `#ffffff`
- Inset: `#f1f3f5`
- Elevated: `#e9ecef`
- Foreground: `#1a1a2e`
- Foreground secondary: `#343a40`
- Foreground muted: `#6c757d`
- Foreground faint: `#adb5bd`
- Border default: `rgba(0,0,0,0.08)`
- Border accent: `rgba(220,20,60,0.25)`

**Supplementary colors:**
- Green (positive states): `#10b981`
- Blue (informational): `#3b82f6`
- Red (destructive): `#ef4444`

### Typography

- **Font:** Inter (from Google Fonts) — use `google_fonts` package
- **Weights:** 300 (light), 400 (regular), 500 (medium), 600 (semibold), 700 (bold), 800 (extrabold)
- **Base size:** 16px
- Headings: bold/extrabold
- Body: regular (400)
- Labels/buttons: medium (500)
- Special: gradient text for headlines, monospace for bracelet codes and OTP inputs

### Design Style — Glassmorphism

**Glass Card:**
- Semi-transparent surface background
- `BackdropFilter` with blur sigma 12
- 1px border in `border-default` color
- 16px border radius
- 300ms transition on transform/shadow

**Auth Card (login, register, OTP, forgot/reset password):**
- Stronger blur (sigma 16)
- 20px border radius
- Crimson accent border
- Crimson shadow: `0 4px 15px rgba(220,20,60,0.15)`

**Navbar Glass:**
- 16px blur sigma
- Crimson-tinted bottom border

**Buttons (Crimson Gradient):**
- `LinearGradient` from `#DC143C` to `#FF3333` at 135 degrees
- Shadow: `0 4px 15px rgba(220,20,60,0.3)`
- White text, no border
- On press: gradient reverses, shadow intensifies

**Input Fields:**
- Background: inset color (dark: `rgba(31,31,31,0.8)`)
- 1px crimson accent border
- 12px border radius
- On focus: crimson border + 3px ring at `rgba(220,20,60,0.15)`
- Placeholder: faint color

**Hover/Press Lift:** Cards translate up 4px with spring curve

**Red Shadows:**
- Small: `0 2px 8px rgba(220,20,60,0.2)`
- Medium: `0 4px 15px rgba(220,20,60,0.3)`
- Large: `0 8px 25px rgba(220,20,60,0.4)`

### Icon System

Use the `lucide_icons` Flutter package (or equivalent). Key icons:
- Heart (health/vitals), Shield (security/bracelet), Users (contacts), Zap (SOS), Activity (dashboard)
- Mail (email), Lock (password), Phone (phone/call), MapPin (location)
- AlertTriangle (emergency), Battery (battery), Wifi/WifiOff (connectivity)
- FileText (incidents), Menu/X (hamburger), LogOut (logout), Sun/Moon (theme)
- ArrowRight/ArrowLeft (navigation), Plus (add), Trash2 (delete), Edit2 (edit)
- Filter (filter), Search (search), Copy/Share2 (share), CheckCircle (success)
- AlertCircle (errors), XCircle (close), Bell (notifications), Eye (view-only)
- TrendingUp (quick actions), Send (contact form), Pill (medications)

---

## APP SCREENS (11 Screens + 404)

### Navigation Structure

**Top App Bar (all screens):**
- ORBIT logo (left)
- Theme toggle Sun/Moon button (right)
- User name + logout button (when authenticated)
- "Guest" badge in crimson (for guest users)

**Bottom Navigation Bar (authenticated screens):**
- **Regular users (5 tabs):** Dashboard (Activity), Medical (Heart), Contacts (Phone), Incidents (FileText), Settings (Settings/Shield)
- **Guest users (1 tab):** Medical (Heart) only
- Active tab: crimson color + 2px gradient underline
- Glassmorphism style (blurred, crimson bottom border)

### Screen 1 — Home / Landing (unauthenticated)
Route: `/`

- Hero section with ORBIT logo image
- Badge pill: "Wearable Safety and Health Platform" with Shield icon (crimson bg 10% opacity)
- Headline: "Always around you" — "around you" uses gradient red text
- Subheadline in muted text about ORBIT features
- "Get Started" button (crimson gradient, ArrowRight icon)
- 5 feature cards (vertical scrollable list):
  1. Real-Time Vitals (Heart icon, `#DC143C`)
  2. Guest Access (Users icon, `#FF3333`)
  3. Secure and Private (Shield icon, `#B22222`)
  4. One-Tap SOS (Zap icon, `#FF6B6B`)
  5. Smart Dashboard (Activity icon, `#DC143C`)
- Each card: glass-card style, icon in colored circle, title, description
- Contact form section: "Get in Touch" with name, email, message fields
- Decorative blurred crimson circles in background (100-120px blur, 8-10% opacity)

### Screen 2 — Login
Route: `/login`

- Centered auth-card layout
- ORBIT logo at top
- Two tabs: "User Login" | "Guest Login"
  - Active: crimson gradient bg, white text
  - Inactive: inset bg, muted text

**User Login tab:**
- Email input (Mail icon)
- Password input (Lock icon)
- "Forgot Password?" link (crimson text, right-aligned)
- "Sign In" button (crimson gradient, full width)
- "Don't have an account? Register" link

**Guest Login tab:**
- Info banner: glass bg, crimson border — "Enter the bracelet code for emergency access to medical profile (read-only)"
- Bracelet Code input (Shield icon, uppercase, monospace, tracking-wider)
- Helper: "Alphanumeric, minimum 6 characters"
- "Access Medical Profile" button (crimson gradient)

- Link to "Emergency Response Portal" (Shield icon)
- Error banner: red-950 bg at 50%, red-600 border, AlertCircle icon, error text in `#FFB3B3`

### Screen 3 — Register
Route: `/register`

**Step 1 — Registration Form:**
- "Create Account" title, subtitle
- First Name + Last Name (side by side, User icon)
- Username (User icon)
- Email (Mail icon)
- Bracelet Code (Shield icon, monospace uppercase, required marker, helper text)
- Password (Lock icon, helper "Min. 8 characters")
- Confirm Password (Lock icon, show/hide toggle)
- "Create Account" button
- "Already have an account? Sign In" link

**Step 2 — OTP Verification:**
- Circular crimson gradient icon with Shield
- "Verify Your Email" title
- "We've sent a 6-digit code to (email bold)" subtitle
- Large OTP input (2xl, centered, monospace, wide letter-spacing)
- "Verify Email" button
- "Didn't receive a code?" + "Resend Code" link (crimson)
- Info: "Code expires in 10 minutes"
- "Back to Registration" link

### Screen 4 — Forgot Password
Route: `/forgot-password`

- Auth card with "Forgot Password" heading
- Subtitle about email link
- Email input (Mail icon)
- "Send Reset Link" button
- "Back to Login" link (ArrowLeft icon)
- **Success state:** Mail icon in crimson gradient circle, "Check your email" heading, confirmation with email bold, 1-hour expiry note, "Back to Login" button

### Screen 5 — Reset Password
Route: `/reset-password/:token`

- Auth card with "Reset Password" heading
- New Password input (Lock icon, show/hide)
- Confirm Password input (Lock icon)
- Password strength indicator: "Weak" (< 8 chars) / "Strong" in inset box
- "Reset Password" button
- "Back to Login" link
- **Success state:** Check icon in crimson gradient circle, "Password Reset!" heading, "Go to Login" button

### Screen 6 — Dashboard (main authenticated screen)
Route: `/dashboard`

- "Welcome back, (firstName)" heading
- "Your real-time health monitoring dashboard" subtitle

**Emergency Banner (conditional):**
- Pulsing glass-card, thick crimson border
- Animated bouncing AlertTriangle icon
- "EMERGENCY ACTIVE" heading + timestamp

**SOS Button:**
- 160x160px circular button, centered
- Solid crimson `#DC143C` background
- Shadow: `0 6px 25px rgba(220,20,60,0.3)`
- Large bold white "SOS" text
- Continuous subtle pulse animation when idle
- Ping/ripple animation when triggered, changes to orange

**Bracelet Code Card:**
- Glass-card, centered
- "Your Emergency Bracelet Code" muted label
- Code in 3xl bold gradient-red-text, wide letter spacing
- Helper text about sharing with emergency personnel

**Health Metrics Grid (2x2):**
1. Heart Rate: Heart icon, status badge (Normal=green, Low/Elevated=red), BPM number
2. Battery: Battery icon, percentage, progress bar with crimson gradient fill
3. Device Status: Wifi/WifiOff icon, Online (green) or Offline (red)
4. Emergency Contacts: Users icon, count "of 5 maximum" (tappable → contacts screen)

**Location Card:** MapPin icon, "Current Location", lat/lng values

**Quick Actions (2x2 grid):** Update Profile, Report Incident, Add Contact, Settings

**Emergency Contacts Preview:** First 3 contacts with name, relationship, "Call" button. "Manage Contacts" button.

### Screen 7 — Emergency Response Portal (public)
Route: `/emergency`

- ORBIT logo, Shield icon in crimson circle
- "Emergency Response Portal" heading
- Bracelet code search input (uppercase, monospace)
- "Access Patient Information" button
- Error state: AlertTriangle, "Patient not found" in red
- **Patient Info Card:** UserCheck icon, patient name, bracelet code, Call/Email/Share buttons, phone/email display, "Copy Shareable Link" button

### Screen 8 — Medical Profile
Route: `/medical`

- Page header with back button, "Medical Profile" title
- Guest banner (if guest): Eye icon, "Guest Access", read-only notice. All fields disabled at 50% opacity.

**6 sections (each in glass-card):**
1. Blood Type (Heart icon): Dropdown (A+, A-, B+, B-, AB+, AB-, O+, O-)
2. Allergies (AlertCircle icon): Textarea + tag chips (crimson bg 10%, `#FF6B6B` text)
3. Medications (Pill icon): Textarea + inset-bg pills
4. Medical Conditions (FileText icon): Textarea + inset-bg pills
5. Insurance (Shield icon): Provider + ID inputs
6. Emergency Notes (FileText icon): Large textarea

- Save/Cancel buttons (hidden for guests)

### Screen 9 — Emergency Contacts
Route: `/contacts`

- Header with "Emergency Contacts" title, count "(X/5)"
- "Add Contact" button (hidden at 5 contacts)

**Add/Edit Modal:**
- Name + Relationship (side by side)
- Phone + Email (side by side)
- Priority dropdown (Primary, Secondary, Tertiary)
- Notification Preferences: checkboxes for Call, SMS, Email (crimson accent)
- Add/Update + Cancel buttons

**Contact Cards (glass-card, hover-lift):**
- Users icon in crimson circle
- Priority badge (Primary=red-500, Secondary=red-200, Tertiary=white)
- Name, relationship, phone (tappable), email (tappable)
- Notification pills (Call, SMS, Email with CheckCircle)
- Edit (Edit2) + Delete (Trash2, red hover) buttons

**Empty state:** Users icon, "No Emergency Contacts" heading, "Add Your First Contact" button

### Screen 10 — Incident Reports
Route: `/incidents`

- Header with "Incident Reports" title, "Report Incident" button (Plus icon)

**Report Form (full-screen modal):**
- Type dropdown (Fall, Accident, Medical Emergency, Other)
- Severity dropdown (Low, Medium, High, Critical) — side by side with type
- Description textarea
- Lat/Lng inputs (pre-filled from device location)
- Witnesses input (comma-separated)
- Community share checkbox
- Report + Cancel buttons

**Filter Bar:** Filter icon, type dropdown, severity dropdown, result count

**Incident Cards (glass-card, hover-lift):**
- FileText icon, type heading, severity badge (color-coded)
- "Shared" badge (blue) if community-shared
- Timestamp, location (MapPin), description, witnesses
- Delete button (Trash2)

**Empty state:** FileText icon, "No Incidents Reported", "Report Incident" button

### Screen 11 — Settings
Route: `/settings`

**Appearance (Moon/Sun icon):** Dark Mode toggle switch (crimson gradient when active)

**Privacy (Shield icon):** Profile Visible toggle, Location Sharing toggle

**Safety Thresholds (Heart icon, 2x2 grid):**
- High Heart Rate (default 120 bpm)
- Low Heart Rate (default 50 bpm)
- Geofence Radius (default 1000 meters)
- Inactivity Timeout (default 3600 seconds)

- "Save Settings" + "Reset" buttons

### Screen 12 — 404 Not Found
- ORBIT logo, AlertCircle icon, giant "404" gradient text, "Page Not Found" heading, "Return to Home" button

---

## LOADING & ERROR STATES

**Loading Spinner:** 48x48 circle, 4px crimson border, transparent top, spinning. Button loading: 16x16 spinner + text like "Signing in...", disabled at 50% opacity.

**Toast Notifications:** Top-center, surface bg, primary text, 12px radius. Success with check icon. Error with warning icon. SOS: red emergency toast.

**Error Banners:** red-950 bg at 50% opacity, red-600 border, AlertCircle icon in `#FF6B6B`, text in `#FFB3B3`.

---

## ANIMATIONS

- All transitions: 300ms ease-in-out
- Cards: hover-lift (4px translateY with spring curve)
- SOS button: continuous pulse when idle, outward ping ripple when triggered
- Theme toggle: rotation + scale on Sun/Moon icon
- Feature cards: staggered fade-up (100ms delay each)
- Emergency banner: continuous pulse
- Toggle switches: smooth thumb translation (300ms)

---

## FLUTTER TECHNICAL REQUIREMENTS

### Recommended Packages
```yaml
dependencies:
  flutter:
    sdk: flutter
  # HTTP & API
  dio: ^5.4.0                      # HTTP client (like Axios)
  # State Management
  flutter_riverpod: ^2.4.9         # Or provider/bloc — state management
  # Storage
  flutter_secure_storage: ^9.0.0   # Secure token storage
  shared_preferences: ^2.2.2       # Settings persistence
  # UI
  google_fonts: ^6.1.0             # Inter font
  lucide_icons: ^0.257.0           # Icon set (or flutter_lucide)
  # Navigation
  go_router: ^13.0.0               # Declarative routing
  # Location
  geolocator: ^11.0.0              # GPS location
  # Utilities
  intl: ^0.19.0                    # Date formatting
  url_launcher: ^6.2.2             # Phone calls, emails
  flutter_animate: ^4.3.0          # Animations helper
```

### Project Structure (Clean Architecture)
```
orbit-app/
  lib/
    core/
      config/
        api_config.dart             # Base URL, endpoints
        app_theme.dart              # Theme data (dark/light)
        app_colors.dart             # Color constants
        app_routes.dart             # Route definitions
      constants/
        app_constants.dart          # String constants
      utils/
        validators.dart             # Input validation
        api_interceptor.dart        # Dio interceptor (attach JWT, handle 401)
    data/
      models/
        user_model.dart
        health_model.dart
        contact_model.dart
        incident_model.dart
        settings_model.dart
        emergency_event_model.dart
      repositories/
        auth_repository.dart
        user_repository.dart
        health_repository.dart
        contact_repository.dart
        incident_repository.dart
        settings_repository.dart
        sos_repository.dart
      services/
        api_service.dart            # Dio HTTP client setup
        storage_service.dart        # Secure storage wrapper
    presentation/
      providers/                    # Riverpod providers (or BLoC/Cubit)
        auth_provider.dart
        health_provider.dart
        contact_provider.dart
        incident_provider.dart
        settings_provider.dart
        sos_provider.dart
        theme_provider.dart
      widgets/
        glass_card.dart             # Reusable glassmorphism card
        auth_card.dart              # Auth screen card variant
        gradient_button.dart        # Crimson gradient button
        orbit_input.dart            # Styled input field
        loading_spinner.dart        # Loading indicator
        error_banner.dart           # Error display
        gradient_text.dart          # Gradient text widget
        bottom_nav_bar.dart         # Bottom navigation
        top_app_bar.dart            # Top app bar
        badge_pill.dart             # Badge/pill widget
        tag_chip.dart               # Tag chip widget
        toggle_switch.dart          # Crimson toggle
      screens/
        home_screen.dart            # Landing page
        login_screen.dart           # Login (user + guest tabs)
        register_screen.dart        # Register (2-step)
        verify_otp_screen.dart      # OTP verification
        forgot_password_screen.dart
        reset_password_screen.dart
        dashboard_screen.dart       # Main dashboard
        emergency_portal_screen.dart# Public emergency portal
        medical_profile_screen.dart # Medical profile
        contacts_screen.dart        # Emergency contacts
        incidents_screen.dart       # Incident reports
        settings_screen.dart        # Settings
        not_found_screen.dart       # 404 page
    main.dart                       # App entry point
  assets/
    images/
      orbit_logo.png                # ORBIT logo
  pubspec.yaml
```

### Key Implementation Notes

1. **API Service (Dio):** Configure a Dio instance with:
   - Base URL from config
   - Request interceptor that attaches `Authorization: Bearer <token>` header
   - Response interceptor that handles 401 → clear token → navigate to login
   - Proper error handling for network failures

2. **Auth Flow:** Store JWT token in `flutter_secure_storage`. On app launch, check for existing valid token and auto-login if present. Route guards redirect unauthenticated users to login and restrict guests to medical profile only.

3. **Theme:** Implement both dark and light themes using Flutter's `ThemeData`. Default to dark mode. Theme preference persisted to local storage and synced with the backend settings (`darkMode` field).

4. **Glassmorphism:** Use `BackdropFilter` with `ImageFilter.blur()` and semi-transparent containers for the glass effect. Create reusable `GlassCard` and `AuthCard` widgets.

5. **State Management:** Use Riverpod (or Provider/BLoC) for:
   - Auth state (token, user, isAuthenticated, isGuest)
   - Health metrics (heart rate simulation, battery, device status, GPS)
   - Medical profile, contacts, incidents, settings data
   - Theme mode

6. **Navigation:** Use `go_router` with route guards for protected and guest-restricted routes.

7. **Form Validation:** Replicate the same validation rules as the backend:
   - Email: valid format
   - Password: minimum 8 characters
   - Name: 3-30 characters
   - Bracelet code: alphanumeric, 6-20 characters

8. **Responsive Design:** Full-width cards, bottom nav with safe area, scrollable forms, SOS button prominent without scrolling, 44x44px minimum touch targets.

---

## API RESPONSE SHAPES

The backend returns responses in these exact shapes. Parse them accordingly:

**Login / Verify OTP / Guest Login success:**
```json
{
  "message": "Login successful",
  "token": "eyJhbGciOiJIUzI1NiIs...",
  "user": {
    "id": "665f...",
    "email": "user@example.com",
    "name": "John Doe",
    "role": "user",
    "isVerified": true,
    "braceletCode": "ORBIT-001"
  }
}
```

**Register success (201):**
```json
{ "message": "Registration successful. Check your email for OTP." }
```

**Login with unverified user (403):**
```json
{
  "message": "Please verify your email first",
  "isVerified": false,
  "email": "user@example.com"
}
```

**Validation error (400):**
```json
{
  "message": "Validation failed",
  "errors": { "email": "Invalid email", "password": "Min 8 characters" }
}
```

**GET /api/auth/me success:**
```json
{
  "success": true,
  "user": {
    "id": "665f...",
    "email": "user@example.com",
    "name": "John Doe",
    "role": "user",
    "isVerified": true,
    "profilePic": "",
    "bio": "",
    "braceletCode": "ORBIT-001"
  }
}
```

**Auth error (401):**
```json
{ "error": "No token provided" }
```
or
```json
{ "error": "Invalid token" }
```

---

## LOGO COMPONENT DETAIL

The ORBIT logo is **text-only** (no image). It renders the word "ORBIT" in extrabold font with the `gradient-red-text` style (gradient from `#FF6B6B` to `#DC143C`). Sizes:
- `sm`: ~20sp (used in navbar)
- `md`: ~24sp
- `lg`: ~36sp (used on auth screens and landing page)

---

## EXACT TEXT CONTENT FROM DESIGN

These are the exact strings used in the design. Replicate them exactly:

**Home Page:**
- Badge: "Wearable Safety and Health Platform"
- Headline: "Always around you" (with "around you" in gradient text)
- Subtext: "ORBIT pairs a smart medical bracelet with a powerful health platform — continuous vitals tracking, one-tap SOS alerts, and instant guest access for first responders."
- Features: "Real-Time Vitals" / "Continuous heart rate monitoring and health tracking through your smart bracelet", "Guest Access" / "Emergency responders can access your medical profile instantly with your bracelet code", "Secure and Private" / "Your health data is encrypted and only accessible to authorized users", "One-Tap SOS" / "Instantly alert emergency contacts and share your location with a single tap", "Smart Dashboard" / "Real-time insights into your health metrics, device status, and safety data"
- Contact section: "Get in Touch" / "Have questions? We'd love to hear from you."

**Login Page:**
- Guest info: "Enter the bracelet code for emergency access to medical profile (read-only)"
- Bracelet helper: "Alphanumeric, minimum 6 characters"

**Register Page:**
- Title: "Create Account" / "Join ORBIT for comprehensive health monitoring"
- Bracelet helper: "Your medical bracelet ID. Alphanumeric + dashes, min 6 characters. Used for guest access."
- Password helper: "Min. 8 characters"
- OTP title: "Verify Your Email" / "We've sent a 6-digit code to {email}"
- OTP expiry note: "Code expires in 10 minutes"

**Dashboard:**
- Bracelet card helper: "Share this code with emergency personnel for instant access to your medical profile"
- Location: "Live tracking active"

**Emergency Portal:**
- Title: "Emergency Response Portal"
- Subtext: "For emergency personnel and authorized responders. Enter the patient's bracelet code for instant access to critical medical information."

**Medical Profile (guest banner):**
- Title: "Guest Access"
- Text: "You are viewing this profile in read-only mode. Only the profile owner can make changes."

---

## ZUSTAND STORE → RIVERPOD STATE MAPPING

The design uses Zustand for state. Map it to Riverpod providers in Flutter:

| Zustand State | Riverpod Provider | Default Value |
|--------------|-------------------|---------------|
| `user` | `authProvider` | `null` |
| `isAuthenticated` | derived from `user != null` | `false` |
| `healthMetrics.heartRate` | `healthMetricsProvider` | `72` |
| `healthMetrics.battery` | `healthMetricsProvider` | `85` |
| `healthMetrics.deviceStatus` | `healthMetricsProvider` | `'online'` |
| `healthMetrics.latitude` | `healthMetricsProvider` | `40.7128` |
| `healthMetrics.longitude` | `healthMetricsProvider` | `-74.0060` |
| `emergencyActive` | `sosProvider` | `false` |
| `emergencyTimestamp` | `sosProvider` | `null` |
| `medicalProfile` | `healthProvider` | all empty/[] |
| `emergencyContacts` | `contactProvider` | `[]` |
| `incidents` | `incidentProvider` | `[]` |
| `settings.darkMode` | `themeProvider` | `true` |
| `settings.profileVisible` | `settingsProvider` | `true` |
| `settings.locationSharing` | `settingsProvider` | `true` |
| `settings.highHeartRate` | `settingsProvider` | `120` |
| `settings.lowHeartRate` | `settingsProvider` | `50` |
| `settings.geofenceRadius` | `settingsProvider` | `1000` |
| `settings.inactivityTimeout` | `settingsProvider` | `3600` |

**Heart rate simulation:** Update every 5 seconds with random value between 65-85. Battery decreases slowly by ~0.1 each tick.

---

## SEVERITY COLOR MAPPING (Incidents)

| Severity | Color |
|----------|-------|
| Low | `#330000` (red-950) |
| Medium | `#B22222` (red-700) |
| High | `#FF3333` (red-400) |
| Critical | `#DC143C` (crimson) |

## PRIORITY COLOR MAPPING (Contacts)

| Priority | Color |
|----------|-------|
| Primary | `#FF0000` (red-500) |
| Secondary | `#FFB3B3` (red-200) |
| Tertiary | `#FFFFFF` (white) |

---

## TOGGLE SWITCH DESIGN

Custom crimson toggle switch used in Settings:
- Track: 56w x 32h, rounded-full
- Active: crimson `#DC143C` background
- Inactive: foreground-muted color background
- Thumb: 24x24 white circle
- Active position: `translateX(2rem)` (right)
- Inactive position: `translateX(0.25rem)` (left)
- 300ms transition

---

## SUMMARY

Build a Flutter mobile app that:
1. **Looks exactly like** the Reviewprojectdetails-main design (glassmorphism, crimson theme, Inter font, all 11+ screens)
2. **Uses the same auth system** (JWT, OTP email verification, guest login via bracelet code)
3. **Connects to the same backend** (`http://<SERVER_IP>:5000`) and MongoDB database (`orbit-safety`)
4. **Has the same features** (dashboard, medical profile, emergency contacts, incident reports, settings, SOS, emergency portal)  
5. **Supports dark/light theme** (dark by default)
6. **Uses clean architecture** with proper state management, API service layer, and secure token storage
7. **Parses API responses** exactly as documented in the response shapes above
8. **Uses text-only ORBIT logo** with gradient-red-text styling (no image needed)
9. **Simulates health metrics** (heart rate 65-85 BPM every 5s, battery drain) like the web design does
10. **Handles all auth edge cases** (unverified user redirect to OTP, guest role restrictions, 401 auto-logout)
