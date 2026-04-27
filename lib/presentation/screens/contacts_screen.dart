import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/app_colors.dart';
import '../../data/models/contact_model.dart';
import '../../l10n/app_localizations.dart';
import '../../main.dart';
import '../providers/contact_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_button.dart';
import '../widgets/orbit_input.dart';
import '../widgets/error_banner.dart';
import '../widgets/loading_spinner.dart';
import '../widgets/toggle_switch.dart';

class ContactsScreen extends ConsumerStatefulWidget {
  const ContactsScreen({super.key});

  @override
  ConsumerState<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends ConsumerState<ContactsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(contactProvider.notifier).fetch());
  }

  String _priorityLabel(AppLocalizations l, String priority) {
    switch (priority) {
      case 'Primary':
        return l.contactsPrimary;
      case 'Secondary':
        return l.contactsSecondary;
      case 'Tertiary':
        return l.contactsTertiary;
      default:
        return priority;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final state = ref.watch(contactProvider);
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
              Text(l.contactsCount(state.contacts.length),
                  style: Theme.of(context).textTheme.displaySmall),
            ],
          ),
          const SizedBox(height: 16),

          if (state.contacts.length < 5)
            GradientButton(
              text: l.contactsAdd,
              icon: Icons.person_add,
              onPressed: () => _showContactModal(context),
            ),
          const SizedBox(height: 16),

          if (state.error != null) ...[
            ErrorBanner(message: state.error!),
            const SizedBox(height: 16),
          ],

          if (state.isLoading && state.contacts.isEmpty)
            const Center(child: LoadingSpinner())
          else if (state.contacts.isEmpty)
            _emptyState(l)
          else
            ...state.contacts.map((c) => _contactCard(l, c)),

          const SizedBox(height: 24),
        ],
      ),
    ));
  }

  Widget _emptyState(AppLocalizations l) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          Icon(Icons.people, color: AppColors.darkForegroundMuted, size: 64),
          const SizedBox(height: 16),
          Text(l.contactsNoContacts,
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          GradientButton(
            text: l.contactsAddFirst,
            width: 220,
            onPressed: () => _showContactModal(context),
          ),
        ],
      ),
    );
  }

  Widget _contactCard(AppLocalizations l, ContactModel contact) {
    Color priorityColor;
    switch (contact.priority) {
      case 'Primary':
        priorityColor = AppColors.red500;
        break;
      case 'Secondary':
        priorityColor = AppColors.red200;
        break;
      default:
        priorityColor = Colors.white;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.crimson.withOpacity(0.2),
                  child: Icon(Icons.people, color: AppColors.crimson, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(contact.name,
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      Text(contact.relationship,
                          style: TextStyle(
                              color: AppColors.darkForegroundMuted, fontSize: 13)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: priorityColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(_priorityLabel(l, contact.priority),
                      style: TextStyle(color: priorityColor, fontSize: 11, fontWeight: FontWeight.w500)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => _launchPhone(contact.phone),
              child: Row(
                children: [
                  Icon(Icons.phone, color: AppColors.darkForegroundMuted, size: 16),
                  const SizedBox(width: 6),
                  Text(contact.phone,
                      style: TextStyle(color: AppColors.crimson, fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 4),
            GestureDetector(
              onTap: () => _launchEmail(contact.email),
              child: Row(
                children: [
                  Icon(Icons.email, color: AppColors.darkForegroundMuted, size: 16),
                  const SizedBox(width: 6),
                  Text(contact.email,
                      style: TextStyle(color: AppColors.crimson, fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              children: [
                if (contact.notificationPreferences.call)
                  _notifPill(l.contactsCall),
                if (contact.notificationPreferences.sms)
                  _notifPill(l.contactsSms),
                if (contact.notificationPreferences.email)
                  _notifPill(l.contactsEmailNotif),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: Icon(Icons.edit, color: AppColors.crimson, size: 20),
                  onPressed: () => _showContactModal(context, contact: contact),
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: AppColors.destructive, size: 20),
                  onPressed: () => _deleteContact(l, contact),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _notifPill(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.crimson.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle, color: AppColors.green, size: 12),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 11, color: AppColors.crimson)),
        ],
      ),
    );
  }

  void _showContactModal(BuildContext context, {ContactModel? contact}) {
    final l = AppLocalizations.of(context)!;
    final nameCtrl = TextEditingController(text: contact?.name ?? '');
    final relCtrl = TextEditingController(text: contact?.relationship ?? '');
    final phoneCtrl = TextEditingController(text: contact?.phone ?? '');
    final emailCtrl = TextEditingController(text: contact?.email ?? '');
    String priority = contact?.priority ?? 'Primary';
    bool callPref = contact?.notificationPreferences.call ?? true;
    bool smsPref = contact?.notificationPreferences.sms ?? true;
    bool emailPref = contact?.notificationPreferences.email ?? true;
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
                    Text(
                      contact != null ? l.contactsEdit : l.contactsAdd,
                      style: Theme.of(ctx).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: OrbitInput(controller: nameCtrl, hintText: l.contactsName, prefixIcon: Icons.person)),
                        const SizedBox(width: 12),
                        Expanded(child: OrbitInput(controller: relCtrl, hintText: l.contactsRelationship, prefixIcon: Icons.people)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: OrbitInput(controller: phoneCtrl, hintText: l.contactsPhone, prefixIcon: Icons.phone, keyboardType: TextInputType.phone)),
                        const SizedBox(width: 12),
                        Expanded(child: OrbitInput(controller: emailCtrl, hintText: l.contactsEmail, prefixIcon: Icons.email, keyboardType: TextInputType.emailAddress)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: priority,
                      decoration: InputDecoration(labelText: l.contactsPriority),
                      items: [
                        DropdownMenuItem(value: 'Primary', child: Text(l.contactsPrimary)),
                        DropdownMenuItem(value: 'Secondary', child: Text(l.contactsSecondary)),
                        DropdownMenuItem(value: 'Tertiary', child: Text(l.contactsTertiary)),
                      ],
                      onChanged: (v) => setModalState(() => priority = v ?? 'Primary'),
                    ),
                    const SizedBox(height: 16),
                    Text(l.contactsNotifPrefs,
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    _prefRow(l.contactsCall, callPref, (v) => setModalState(() => callPref = v)),
                    _prefRow(l.contactsSms, smsPref, (v) => setModalState(() => smsPref = v)),
                    _prefRow(l.contactsEmailNotif, emailPref, (v) => setModalState(() => emailPref = v)),
                    const SizedBox(height: 20),
                    GradientButton(
                      text: contact != null ? l.contactsUpdate : l.contactsAdd,
                      isLoading: saving,
                      loadingText: l.contactsSaving,
                      onPressed: () async {
                        setModalState(() => saving = true);
                        final newContact = ContactModel(
                          name: nameCtrl.text.trim(),
                          relationship: relCtrl.text.trim(),
                          phone: phoneCtrl.text.trim(),
                          email: emailCtrl.text.trim(),
                          priority: priority,
                          notificationPreferences: NotificationPreferences(
                            call: callPref,
                            sms: smsPref,
                            email: emailPref,
                          ),
                        );
                        try {
                          if (contact != null && contact.id != null) {
                            await ref.read(contactProvider.notifier).update(contact.id!, newContact);
                          } else {
                            await ref.read(contactProvider.notifier).create(newContact);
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

  Widget _prefRow(String label, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          CrimsonToggle(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  void _deleteContact(AppLocalizations l, ContactModel contact) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.contactsDeleteTitle),
        content: Text(l.contactsDeleteConfirm(contact.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.commonCancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              if (contact.id != null) {
                ref.read(contactProvider.notifier).delete(contact.id!);
              }
            },
            child: Text(l.commonDelete, style: TextStyle(color: AppColors.destructive)),
          ),
        ],
      ),
    );
  }

  Future<void> _launchPhone(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _launchEmail(String email) async {
    final uri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }
}
