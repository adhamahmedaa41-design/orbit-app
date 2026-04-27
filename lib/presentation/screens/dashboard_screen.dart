import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:orbit_app/core/config/app_colors.dart';
import 'package:orbit_app/l10n/app_localizations.dart';
import 'package:orbit_app/main.dart';
import 'package:orbit_app/presentation/providers/auth_provider.dart';
import 'package:orbit_app/presentation/providers/health_metrics_provider.dart';
import 'package:orbit_app/presentation/providers/health_provider.dart';
import 'package:orbit_app/presentation/providers/contact_provider.dart';
import 'package:orbit_app/presentation/providers/settings_provider.dart';
import 'package:orbit_app/presentation/providers/sos_provider.dart';
import 'package:orbit_app/presentation/widgets/glass_card.dart';
import 'package:orbit_app/presentation/widgets/gradient_button.dart';
import 'package:orbit_app/presentation/widgets/gradient_text.dart';
import 'package:orbit_app/presentation/widgets/loading_spinner.dart';
import 'package:orbit_app/presentation/widgets/error_banner.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _sosPulseController;
  late AnimationController _emergencyPulseController;
  late Animation<double> _sosPulseAnimation;
  late Animation<double> _emergencyPulseAnimation;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();

    _sosPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _sosPulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _sosPulseController, curve: Curves.easeInOut),
    );

    _emergencyPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _emergencyPulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(
          parent: _emergencyPulseController, curve: Curves.easeInOut),
    );

    Future.microtask(() {
      ref.read(healthProvider.notifier).fetch();
      ref.read(contactProvider.notifier).fetch();
      ref.read(sosProvider.notifier).fetchEvents();
      ref.read(settingsProvider.notifier).fetch();

      ref.read(healthMetricsProvider.notifier).onAlert =
          (message, {bool isEmergency = false}) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              message,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w600),
            ),
            backgroundColor:
                isEmergency ? AppColors.crimson : Colors.orange.shade800,
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: isEmergency ? 6 : 4),
            margin: const EdgeInsets.all(12),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      };
    });
  }

  @override
  void dispose() {
    _sosPulseController.dispose();
    _emergencyPulseController.dispose();
    super.dispose();
  }

  void _triggerSos() {
    final metrics = ref.read(healthMetricsProvider);
    ref.read(sosProvider.notifier).trigger(
          latitude: metrics.latitude,
          longitude: metrics.longitude,
          heartRate: metrics.heartRate,
        );
  }

  String _welcomeName(String? fullName) {
    final resolvedFullName = (fullName ?? '').trim();
    if (resolvedFullName.isEmpty) return 'User';
    return resolvedFullName.split(RegExp(r'\s+')).first;
  }

  String _hrStatusLabel(AppLocalizations l, String status) {
    switch (status) {
      case 'Low':
        return l.dashboardHrLow;
      case 'Elevated':
        return l.dashboardHrElevated;
      case 'High Normal':
        return l.dashboardHrHighNormal;
      case 'Normal':
        return l.dashboardHrNormal;
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final auth = ref.watch(authProvider);
    final metrics = ref.watch(healthMetricsProvider);
    final sos = ref.watch(sosProvider);
    final contacts = ref.watch(contactProvider);
    final settings = ref.watch(settingsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isAr = ref.watch(languageProvider).languageCode == 'ar';
    final mutedColor =
        isDark ? AppColors.darkForegroundMuted : AppColors.lightForegroundMuted;
    final fgColor =
        isDark ? AppColors.darkForeground : AppColors.lightForeground;

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---------- Header ----------
              Text(
                '${l.dashboardWelcome}, ${_welcomeName(auth.user?.name)}',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: fgColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l.dashboardSubtitle,
                style: TextStyle(fontSize: 14, color: mutedColor),
              ),
              const SizedBox(height: 24),

              // ---------- Waiting for Data Banner ----------
              if (metrics.waitingForData) ...[
                _buildWaitingBanner(l, isDark, mutedColor),
                const SizedBox(height: 16),
              ],

              // ---------- Sensor Emergency Banner ----------
              if (metrics.emergency && !metrics.waitingForData) ...[
                _buildSensorEmergencyBanner(l, fgColor),
                const SizedBox(height: 16),
              ],

              // ---------- SOS Emergency Banner ----------
              if (sos.emergencyActive) _buildEmergencyBanner(l, sos, fgColor),

              // ---------- Error Banner ----------
              if (sos.error != null) ...[
                ErrorBanner(
                  message: sos.error!,
                  onDismiss: () {},
                ),
                const SizedBox(height: 16),
              ],

              // ---------- SOS Button ----------
              Center(child: _buildSosButton(l, sos.emergencyActive)),
              const SizedBox(height: 28),

              // ---------- Bracelet Code Card ----------
              _buildBraceletCodeCard(l, auth.user?.braceletCode ?? '', mutedColor),
              const SizedBox(height: 20),

              // ---------- Health Metrics Grid ----------
              _buildHealthMetricsGrid(l, metrics, contacts, settings, isDark, mutedColor),
              const SizedBox(height: 20),

              // ---------- Live Map ----------
              _buildLiveMap(l, metrics, isDark, mutedColor, fgColor),
              const SizedBox(height: 20),

              // ---------- Location & Timestamp Card ----------
              _buildLocationCard(l, metrics, isDark, mutedColor),
              const SizedBox(height: 20),

              // ---------- Quick Actions ----------
              _buildQuickActions(l, isDark, mutedColor),
              const SizedBox(height: 20),

              // ---------- Emergency Contacts Preview ----------
              _buildContactsPreview(l, contacts, isDark, fgColor, mutedColor),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    ));
  }

  Widget _buildWaitingBanner(AppLocalizations l, bool isDark, Color mutedColor) {
    return GlassCard(
      borderColor: AppColors.crimson.withOpacity(0.3),
      child: Column(
        children: [
          Icon(
            Icons.sensors,
            color: AppColors.crimson.withOpacity(0.7),
            size: 36,
          ),
          const SizedBox(height: 12),
          Text(
            l.dashboardWaitingForData,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.darkForeground
                  : AppColors.lightForeground,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l.dashboardWaitingDesc,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: mutedColor),
          ),
          const SizedBox(height: 12),
          const LoadingSpinner(size: 24),
        ],
      ),
    );
  }

  Widget _buildSensorEmergencyBanner(AppLocalizations l, Color fgColor) {
    return AnimatedBuilder(
      animation: _emergencyPulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _emergencyPulseAnimation.value,
          child: child,
        );
      },
      child: GlassCard(
        borderColor: AppColors.crimson,
        margin: const EdgeInsets.only(bottom: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.crimson.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.warning_amber_rounded,
                  color: AppColors.crimson, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.dashboardEmergencySignal,
                    style: TextStyle(
                      color: AppColors.crimson,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l.dashboardEmergencySignalDesc,
                    style: TextStyle(
                      color: fgColor.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyBanner(AppLocalizations l, SosState sos, Color fgColor) {
    final ts = sos.emergencyTimestamp != null
        ? DateFormat('MMM d, yyyy – h:mm a').format(sos.emergencyTimestamp!)
        : 'Just now';

    return AnimatedBuilder(
      animation: _emergencyPulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _emergencyPulseAnimation.value,
          child: child,
        );
      },
      child: GlassCard(
        borderColor: AppColors.crimson,
        margin: const EdgeInsets.only(bottom: 20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.crimson.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.warning_amber_rounded,
                  color: AppColors.crimson, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.dashboardEmergencyActive,
                    style: TextStyle(
                      color: AppColors.crimson,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${l.dashboardTriggered}: $ts',
                    style: TextStyle(
                      color: fgColor.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () =>
                  ref.read(sosProvider.notifier).cancelEmergency(),
              icon: const Icon(Icons.close, color: AppColors.crimson),
              tooltip: l.dashboardCancelEmergency,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSosButton(AppLocalizations l, bool active) {
    final bgColor = active ? Colors.orange : AppColors.crimson;

    return GestureDetector(
      onTap: active ? null : _triggerSos,
      child: AnimatedBuilder(
        animation: _sosPulseAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: active ? 1.0 : _sosPulseAnimation.value,
            child: child,
          );
        },
        child: Container(
          width: 160,
          height: 160,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: bgColor,
            boxShadow: [
              BoxShadow(
                color: bgColor.withOpacity(0.5),
                blurRadius: 30,
                spreadRadius: 4,
              ),
            ],
          ),
          child: Center(
            child: Text(
              active ? l.dashboardSosActive : 'SOS',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.w900,
                letterSpacing: 4,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBraceletCodeCard(AppLocalizations l, String code, Color mutedColor) {
    return GlassCard(
      child: Column(
        children: [
          Text(
            l.dashboardBraceletCode,
            style: TextStyle(fontSize: 13, color: mutedColor),
          ),
          const SizedBox(height: 10),
          GradientText(
            text: code.isNotEmpty ? code : '------',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              letterSpacing: 6,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            ref.watch(languageProvider).languageCode == 'ar'
                ? 'شارك هذا الرمز مع فريق الطوارئ للوصول الفوري إلى ملفك الطبي'
                : 'Share this code with emergency personnel for instant access to your medical profile',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: mutedColor),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthMetricsGrid(AppLocalizations l, HealthMetrics metrics,
      ContactState contacts, SettingsState settingsState, bool isDark, Color muted) {
    final safety = settingsState.settings?.safety;
    final hrStatus = metrics.heartRateStatusWith(safety);

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.15,
      children: [
        // Heart Rate
        _metricCard(
          icon: Icons.favorite,
          iconColor: AppColors.crimson,
          title: l.dashboardHeartRate,
          isDark: isDark,
          muted: muted,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    metrics.waitingForData ? '--' : '${metrics.heartRate}',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.darkForeground
                          : AppColors.lightForeground,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(l.dashboardBpm, style: TextStyle(fontSize: 12, color: muted)),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: hrStatus == 'Normal'
                      ? AppColors.green.withOpacity(0.15)
                      : AppColors.crimson.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _hrStatusLabel(l, hrStatus),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: hrStatus == 'Normal'
                        ? AppColors.green
                        : AppColors.crimson,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Battery
        _metricCard(
          icon: Icons.battery_full,
          iconColor:
              metrics.battery > 20 ? AppColors.green : AppColors.crimson,
          title: l.dashboardBattery,
          isDark: isDark,
          muted: muted,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                metrics.waitingForData
                    ? '--'
                    : '${metrics.battery.toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? AppColors.darkForeground
                      : AppColors.lightForeground,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: metrics.waitingForData ? 0 : metrics.battery / 100,
                  minHeight: 6,
                  backgroundColor: isDark
                      ? AppColors.darkInset
                      : AppColors.lightInset,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    metrics.battery > 20 ? AppColors.crimson : AppColors.red500,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Device Status
        _metricCard(
          icon: metrics.deviceStatus == 'online'
              ? Icons.wifi
              : Icons.wifi_off,
          iconColor: metrics.deviceStatus == 'online'
              ? AppColors.green
              : AppColors.crimson,
          title: l.dashboardStatus,
          isDark: isDark,
          muted: muted,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: metrics.deviceStatus == 'online'
                          ? AppColors.green
                          : AppColors.crimson,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    metrics.deviceStatus == 'online'
                        ? l.dashboardOnline
                        : l.dashboardOffline,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: metrics.deviceStatus == 'online'
                          ? AppColors.green
                          : AppColors.crimson,
                    ),
                  ),
                ],
              ),
              if (!metrics.waitingForData && metrics.signalStrength > 0) ...[
                const SizedBox(height: 4),
                Text(
                  '${l.dashboardSignal}: ${metrics.signalStrength}',
                  style: TextStyle(fontSize: 11, color: muted),
                ),
              ],
            ],
          ),
        ),

        // Emergency Contacts
        GestureDetector(
          onTap: () => context.push('/contacts'),
          child: _metricCard(
            icon: Icons.people,
            iconColor: AppColors.blue,
            title: l.navContacts,
            isDark: isDark,
            muted: muted,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${contacts.contacts.length}',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.darkForeground
                        : AppColors.lightForeground,
                  ),
                ),
                Text(
                  l.dashboardMaxContacts,
                  style: TextStyle(fontSize: 12, color: muted),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _metricCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required bool isDark,
    required Color muted,
    required Widget child,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: muted,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _buildLiveMap(AppLocalizations l,
      HealthMetrics metrics, bool isDark, Color muted, Color fgColor) {
    final hasData = metrics.latitude != 0 || metrics.longitude != 0;
    final lat = hasData ? metrics.latitude : 30.0444;
    final lng = hasData ? metrics.longitude : 31.2357;
    final latLng = LatLng(lat, lng);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.crimson.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.map,
                    color: AppColors.crimson, size: 22),
              ),
              const SizedBox(width: 12),
              Text(
                l.dashboardLocationTracking,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: fgColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 250,
              child: FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: latLng,
                  initialZoom: 13,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.orbit.app',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: latLng,
                        width: 40,
                        height: 40,
                        child: Icon(
                          Icons.location_on,
                          color: AppColors.crimson,
                          size: 40,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationCard(AppLocalizations l,
      HealthMetrics metrics, bool isDark, Color muted) {
    final formattedTime = metrics.timestamp != null
        ? DateFormat('MMM d, yyyy – h:mm:ss a').format(metrics.timestamp!)
        : '--';

    return GlassCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.crimson.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.location_on,
                color: AppColors.crimson, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.dashboardCurrentLocation,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.darkForeground
                        : AppColors.lightForeground,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  metrics.waitingForData
                      ? l.dashboardWaitingForLocation
                      : 'Lat: ${metrics.latitude.toStringAsFixed(4)}, Lng: ${metrics.longitude.toStringAsFixed(4)}',
                  style: TextStyle(fontSize: 13, color: muted),
                ),
                const SizedBox(height: 2),
                Text(
                  formattedTime,
                  style: TextStyle(fontSize: 11, color: muted),
                ),
                const SizedBox(height: 2),
                Text(
                  metrics.deviceStatus == 'online'
                      ? (ref.watch(languageProvider).languageCode == 'ar' ? 'التتبع المباشر نشط' : 'Live tracking active')
                      : l.dashboardDeviceOffline,
                  style: TextStyle(
                    fontSize: 11,
                    color: metrics.deviceStatus == 'online'
                        ? AppColors.green
                        : AppColors.crimson,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(AppLocalizations l, bool isDark, Color muted) {
    final fgColor =
        isDark ? AppColors.darkForeground : AppColors.lightForeground;

    final actions = [
      {
        'icon': Icons.medical_information,
        'label': l.dashboardUpdateProfile,
        'route': '/medical',
      },
      {
        'icon': Icons.report,
        'label': l.dashboardReportIncident,
        'route': '/incidents',
      },
      {
        'icon': Icons.person_add,
        'label': l.dashboardAddContact,
        'route': '/contacts',
      },
      {
        'icon': Icons.settings,
        'label': l.dashboardSettings,
        'route': '/settings',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.dashboardQuickActions,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: fgColor,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.6,
          children: actions.map((action) {
            return GestureDetector(
              onTap: () => context.push(action['route'] as String),
              child: GlassCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(action['icon'] as IconData,
                        color: AppColors.crimson, size: 26),
                    const SizedBox(height: 8),
                    Text(
                      action['label'] as String,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: fgColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildContactsPreview(AppLocalizations l,
      ContactState contactState, bool isDark, Color fgColor, Color muted) {
    final previewContacts = contactState.contacts.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l.dashboardEmergencyContacts,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: fgColor,
              ),
            ),
            GestureDetector(
              onTap: () => context.push('/contacts'),
              child: Text(
                l.dashboardManageContacts,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.crimson,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (contactState.isLoading)
          const Center(child: LoadingSpinner(size: 28))
        else if (previewContacts.isEmpty)
          GlassCard(
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.people, size: 36, color: muted),
                  const SizedBox(height: 8),
                  Text(
                    l.dashboardNoContactsYet,
                    style: TextStyle(color: muted, fontSize: 14),
                  ),
                  const SizedBox(height: 10),
                  GradientButton(
                    text: l.dashboardAddContact,
                    icon: Icons.add,
                    width: 160,
                    onPressed: () => context.push('/contacts'),
                  ),
                ],
              ),
            ),
          )
        else
          ...previewContacts.map((contact) {
            return GlassCard(
              margin: const EdgeInsets.only(bottom: 10),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.crimson.withOpacity(0.15),
                    child: const Icon(Icons.person,
                        color: AppColors.crimson, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          contact.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: fgColor,
                          ),
                        ),
                        Text(
                          contact.relationship,
                          style: TextStyle(fontSize: 12, color: muted),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.phone, size: 16),
                    label: Text(l.dashboardCall),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.crimson,
                      side: const BorderSide(color: AppColors.crimson),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      textStyle: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}
