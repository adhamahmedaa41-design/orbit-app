import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../core/config/app_colors.dart';
import '../../data/models/incident_model.dart';
import '../../l10n/app_localizations.dart';
import '../../main.dart';
import '../providers/incident_provider.dart';
import '../providers/health_metrics_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_button.dart';
import '../widgets/orbit_input.dart';
import '../widgets/error_banner.dart';
import '../widgets/loading_spinner.dart';
import '../widgets/toggle_switch.dart';

class IncidentsScreen extends ConsumerStatefulWidget {
  const IncidentsScreen({super.key});

  @override
  ConsumerState<IncidentsScreen> createState() => _IncidentsScreenState();
}

class _IncidentsScreenState extends ConsumerState<IncidentsScreen> {
  String? _filterType;
  String? _filterSeverity;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(incidentProvider.notifier).fetch());
  }

  List<IncidentModel> get _filteredIncidents {
    final all = ref.read(incidentProvider).incidents;
    return all.where((i) {
      if (_filterType != null && i.type != _filterType) return false;
      if (_filterSeverity != null && i.severity != _filterSeverity) return false;
      return true;
    }).toList();
  }

  String _typeLabel(AppLocalizations l, String type) {
    switch (type) {
      case 'Fall': return l.incidentsFall;
      case 'Accident': return l.incidentsAccident;
      case 'Medical Emergency': return l.incidentsMedical;
      case 'Other': return l.incidentsOther;
      default: return type;
    }
  }

  String _severityLabel(AppLocalizations l, String severity) {
    switch (severity) {
      case 'Low': return l.incidentsLow;
      case 'Medium': return l.incidentsMediumSev;
      case 'High': return l.incidentsHigh;
      case 'Critical': return l.incidentsCritical;
      default: return severity;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final state = ref.watch(incidentProvider);
    final filtered = _filteredIncidents;
    final isAr = ref.watch(languageProvider).languageCode == 'ar';

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l.incidentsTitle, style: Theme.of(context).textTheme.displaySmall),
            ],
          ),
          const SizedBox(height: 12),
          GradientButton(
            text: l.incidentsReport,
            icon: Icons.add,
            onPressed: () => _showReportModal(context),
          ),
          const SizedBox(height: 16),

          if (state.error != null) ...[
            ErrorBanner(message: state.error!),
            const SizedBox(height: 12),
          ],

          // Filter Bar
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Icon(Icons.filter_alt, color: AppColors.crimson, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButton<String?>(
                    value: _filterType,
                    hint: Text(l.incidentsType, style: TextStyle(fontSize: 13)),
                    isExpanded: true,
                    underline: SizedBox(),
                    items: [
                      DropdownMenuItem<String?>(value: null, child: Text(l.incidentsAllTypes)),
                      DropdownMenuItem(value: 'Fall', child: Text(l.incidentsFall, style: TextStyle(fontSize: 13))),
                      DropdownMenuItem(value: 'Accident', child: Text(l.incidentsAccident, style: TextStyle(fontSize: 13))),
                      DropdownMenuItem(value: 'Medical Emergency', child: Text(l.incidentsMedical, style: TextStyle(fontSize: 13))),
                      DropdownMenuItem(value: 'Other', child: Text(l.incidentsOther, style: TextStyle(fontSize: 13))),
                    ],
                    onChanged: (v) => setState(() => _filterType = v),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButton<String?>(
                    value: _filterSeverity,
                    hint: Text(l.incidentsSeverity, style: TextStyle(fontSize: 13)),
                    isExpanded: true,
                    underline: SizedBox(),
                    items: [
                      DropdownMenuItem<String?>(value: null, child: Text(l.incidentsAllSeverity)),
                      DropdownMenuItem(value: 'Low', child: Text(l.incidentsLow, style: TextStyle(fontSize: 13))),
                      DropdownMenuItem(value: 'Medium', child: Text(l.incidentsMediumSev, style: TextStyle(fontSize: 13))),
                      DropdownMenuItem(value: 'High', child: Text(l.incidentsHigh, style: TextStyle(fontSize: 13))),
                      DropdownMenuItem(value: 'Critical', child: Text(l.incidentsCritical, style: TextStyle(fontSize: 13))),
                    ],
                    onChanged: (v) => setState(() => _filterSeverity = v),
                  ),
                ),
                const SizedBox(width: 8),
                Text('${filtered.length}', style: TextStyle(color: AppColors.crimson, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (state.isLoading && state.incidents.isEmpty)
            const Center(child: LoadingSpinner())
          else if (filtered.isEmpty)
            _emptyState(l)
          else
            ...filtered.map((i) => _incidentCard(l, i)),

          const SizedBox(height: 24),
        ],
      ),
    ));
  }

  Widget _emptyState(AppLocalizations l) {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 40),
          Icon(Icons.description, color: AppColors.darkForegroundMuted, size: 64),
          const SizedBox(height: 16),
          Text(l.incidentsNoIncidents, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          GradientButton(
            text: l.incidentsReport,
            width: 200,
            onPressed: () => _showReportModal(context),
          ),
        ],
      ),
    );
  }

  Color _severityColor(String severity) {
    switch (severity) {
      case 'Low': return AppColors.red950;
      case 'Medium': return AppColors.red700;
      case 'High': return AppColors.red400;
      case 'Critical': return AppColors.crimson;
      default: return AppColors.crimson;
    }
  }

  Widget _incidentCard(AppLocalizations l, IncidentModel incident) {
    final sevColor = _severityColor(incident.severity);
    final dateStr = incident.timestamp != null
        ? DateFormat('MMM d, yyyy – HH:mm').format(incident.timestamp!)
        : 'Unknown';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.description, color: AppColors.crimson, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(_typeLabel(l, incident.type),
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: sevColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(_severityLabel(l, incident.severity),
                      style: TextStyle(color: sevColor, fontSize: 11, fontWeight: FontWeight.w500)),
                ),
                if (incident.communityShared) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.blue.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(l.incidentsShared,
                        style: TextStyle(color: AppColors.blue, fontSize: 11, fontWeight: FontWeight.w500)),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Text(dateStr,
                style: TextStyle(color: AppColors.darkForegroundMuted, fontSize: 12)),
            const SizedBox(height: 6),
            if (incident.latitude != 0)
              Row(
                children: [
                  Icon(Icons.location_on, color: AppColors.darkForegroundMuted, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    '${incident.latitude.toStringAsFixed(4)}, ${incident.longitude.toStringAsFixed(4)}',
                    style: TextStyle(color: AppColors.darkForegroundMuted, fontSize: 12),
                  ),
                ],
              ),
            const SizedBox(height: 6),
            Text(incident.description, style: TextStyle(fontSize: 14)),
            if (incident.witnesses.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('${l.incidentsWitnessesLabel}: ${incident.witnesses.join(", ")}',
                  style: TextStyle(color: AppColors.darkForegroundMuted, fontSize: 12)),
            ],
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.edit, color: AppColors.crimson, size: 20),
                    onPressed: () => _showReportModal(context, existing: incident),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete, color: AppColors.destructive, size: 20),
                    onPressed: () => _deleteIncident(l, incident),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteIncident(AppLocalizations l, IncidentModel incident) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.incidentsDeleteTitle),
        content: Text(l.incidentsDeleteConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.commonCancel)),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              if (incident.id != null) ref.read(incidentProvider.notifier).delete(incident.id!);
            },
            child: Text(l.commonDelete, style: TextStyle(color: AppColors.destructive)),
          ),
        ],
      ),
    );
  }

  void _showReportModal(BuildContext context, {IncidentModel? existing}) {
    final l = AppLocalizations.of(context)!;
    final isEditing = existing != null;
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final witnessCtrl = TextEditingController(text: existing?.witnesses.join(', ') ?? '');
    final metrics = ref.read(healthMetricsProvider);
    final latCtrl = TextEditingController(
        text: existing != null ? existing.latitude.toStringAsFixed(4) : metrics.latitude.toStringAsFixed(4));
    final lngCtrl = TextEditingController(
        text: existing != null ? existing.longitude.toStringAsFixed(4) : metrics.longitude.toStringAsFixed(4));
    String type = existing?.type ?? 'Fall';
    String severity = existing?.severity ?? 'Low';
    bool communityShared = existing?.communityShared ?? false;
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.darkSurface
          : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(isEditing ? l.incidentsEdit : l.incidentsReport,
                        style: Theme.of(ctx).textTheme.titleLarge),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: type,
                            decoration: InputDecoration(labelText: l.incidentsType),
                            items: [
                              DropdownMenuItem(value: 'Fall', child: Text(l.incidentsFall)),
                              DropdownMenuItem(value: 'Accident', child: Text(l.incidentsAccident)),
                              DropdownMenuItem(value: 'Medical Emergency', child: Text(l.incidentsMedical)),
                              DropdownMenuItem(value: 'Other', child: Text(l.incidentsOther)),
                            ],
                            onChanged: (v) => setModalState(() => type = v ?? 'Fall'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: severity,
                            decoration: InputDecoration(labelText: l.incidentsSeverity),
                            items: [
                              DropdownMenuItem(value: 'Low', child: Text(l.incidentsLow)),
                              DropdownMenuItem(value: 'Medium', child: Text(l.incidentsMediumSev)),
                              DropdownMenuItem(value: 'High', child: Text(l.incidentsHigh)),
                              DropdownMenuItem(value: 'Critical', child: Text(l.incidentsCritical)),
                            ],
                            onChanged: (v) => setModalState(() => severity = v ?? 'Low'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    OrbitInput(controller: descCtrl, hintText: l.incidentsDescription, maxLines: 3),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: OrbitInput(controller: latCtrl, hintText: l.incidentsLatitude, keyboardType: TextInputType.number)),
                        const SizedBox(width: 12),
                        Expanded(child: OrbitInput(controller: lngCtrl, hintText: l.incidentsLongitude, keyboardType: TextInputType.number)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    OrbitInput(controller: witnessCtrl, hintText: l.incidentsWitnesses),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(l.incidentsShareCommunity),
                        CrimsonToggle(
                          value: communityShared,
                          onChanged: (v) => setModalState(() => communityShared = v),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    GradientButton(
                      text: isEditing ? l.incidentsUpdate : l.incidentsReport,
                      isLoading: saving,
                      loadingText: isEditing ? l.incidentsUpdating : l.incidentsReporting,
                      onPressed: () async {
                        setModalState(() => saving = true);
                        try {
                          final incident = IncidentModel(
                            id: existing?.id,
                            type: type,
                            severity: severity,
                            description: descCtrl.text.trim(),
                            latitude: double.tryParse(latCtrl.text) ?? 0,
                            longitude: double.tryParse(lngCtrl.text) ?? 0,
                            witnesses: witnessCtrl.text.trim().isEmpty
                                ? []
                                : witnessCtrl.text.split(',').map((w) => w.trim()).toList(),
                            communityShared: communityShared,
                          );
                          if (isEditing && existing.id != null) {
                            await ref.read(incidentProvider.notifier).update(existing.id!, incident);
                          } else {
                            await ref.read(incidentProvider.notifier).create(incident);
                          }
                          if (ctx.mounted) Navigator.pop(ctx);
                        } catch (_) {
                          setModalState(() => saving = false);
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: AppColors.crimson.withOpacity(0.3)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(l.commonCancel, style: TextStyle(color: AppColors.crimson)),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
