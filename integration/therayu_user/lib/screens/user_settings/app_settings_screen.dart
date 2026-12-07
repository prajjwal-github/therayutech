import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:therayu_user/auth/auth_apis.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/l10n/locale_controller.dart';
import 'package:therayu_user/blocs/user_settings/user_settings_bloc.dart';
import 'package:therayu_user/blocs/user_settings/user_settings_event.dart';
import 'package:therayu_user/blocs/user_settings/user_settings_state.dart';
import 'package:therayu_user/screens/about_app_page.dart';
import 'package:therayu_user/services/user_settings_service.dart';
import 'package:therayu_user/utils/colors.dart';

class AppSettingsScreen extends StatelessWidget {
  const AppSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => UserSettingsBloc()..add(LoadUserSettings()),
      child: const _AppSettingsView(),
    );
  }
}

class _AppSettingsView extends StatelessWidget {
  const _AppSettingsView();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        title: Text(
          t.settingsTitle,
          style: const TextStyle(
            fontFamily: 'PoppinsRegular',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Color(primaryColor),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocConsumer<UserSettingsBloc, UserSettingsState>(
        listener: (context, state) {
          if (state is UserSettingsSaved) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(t.settingsSaved),
                backgroundColor: const Color(secondaryColor),
                duration: const Duration(seconds: 2),
              ),
            );
          } else if (state is UserSettingsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(t.settingsSaveFailed),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is UserSettingsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          UserSettingsModel settings;
          if (state is UserSettingsLoaded) {
            settings = state.settings;
          } else if (state is UserSettingsSaving) {
            settings = state.settings;
          } else if (state is UserSettingsSaved) {
            settings = state.settings;
          } else {
            settings = const UserSettingsModel();
          }

          final isSaving = state is UserSettingsSaving;

          return ListView(
            children: [
              // ── NOTIFICATIONS ──────────────────────────────
              _SectionHeader(t.secNotifications),
              _ToggleRow(
                title: t.toggleEnableNotif,
                subtitle: t.toggleEnableNotifSub,
                value: settings.notificationsEnabled,
                enabled: !isSaving,
                onChanged: (v) => context.read<UserSettingsBloc>().add(
                      SaveUserSettings(
                          settings.copyWith(notificationsEnabled: v)),
                    ),
              ),
              _Divider(),
              _ToggleRow(
                title: t.toggleApptReminders,
                subtitle: t.toggleApptRemindersSub,
                value: settings.appointmentReminders,
                enabled: !isSaving,
                onChanged: (v) => context.read<UserSettingsBloc>().add(
                      SaveUserSettings(
                          settings.copyWith(appointmentReminders: v)),
                    ),
              ),
              _Divider(),
              _ToggleRow(
                title: t.toggleSessionReminders,
                subtitle: t.toggleSessionRemindersSub,
                value: settings.sessionReminders,
                enabled: !isSaving,
                onChanged: (v) => context.read<UserSettingsBloc>().add(
                      SaveUserSettings(
                          settings.copyWith(sessionReminders: v)),
                    ),
              ),

              // ── LANGUAGE ───────────────────────────────────
              _SectionHeader(t.language),
              _Card(
                child: Column(
                  children: ['English', 'Hindi', 'Marathi'].map((lang) {
                    final selected = settings.language == lang;
                    const localeCodes = {
                      'English': 'en',
                      'Hindi': 'hi',
                      'Marathi': 'mr',
                    };
                    final label = lang == 'English'
                        ? t.languageEnglish
                        : lang == 'Hindi'
                            ? t.languageHindi
                            : t.languageMarathi;
                    return InkWell(
                      onTap: isSaving
                          ? null
                          : () {
                              // Persist the choice to the backend AND switch the
                              // app's locale immediately (whole app re-renders).
                              context.read<UserSettingsBloc>().add(
                                    SaveUserSettings(
                                        settings.copyWith(language: lang)),
                                  );
                              final code = localeCodes[lang];
                              if (code != null) {
                                ProviderScope.containerOf(context, listen: false)
                                    .read(localeProvider.notifier)
                                    .setLocale(Locale(code));
                              }
                            },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                label,
                                style: TextStyle(
                                  fontFamily: 'PoppinsRegular',
                                  fontSize: 14,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: selected
                                      ? const Color(secondaryColor)
                                      : const Color(primaryColor),
                                ),
                              ),
                            ),
                            if (selected)
                              const Icon(Icons.check,
                                  color: Color(secondaryColor), size: 20),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              // ── ACCOUNT ────────────────────────────────────
              _SectionHeader(t.secAccount),
              _Card(
                child: Column(
                  children: [
                    _ActionRow(
                      icon: Icons.info_outline,
                      label: t.rowAboutApp,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const AboutAppPage()),
                      ),
                    ),
                    const _InnerDivider(),
                    _ActionRow(
                      icon: Icons.privacy_tip_outlined,
                      label: t.rowPrivacyPolicy,
                      onTap: () => _showTextDialog(
                        context,
                        title: t.rowPrivacyPolicy,
                        body: t.privacyPolicyBody,
                      ),
                    ),
                    const _InnerDivider(),
                    _ActionRow(
                      icon: Icons.description_outlined,
                      label: t.rowTerms,
                      onTap: () => _showTextDialog(
                        context,
                        title: t.rowTerms,
                        body: t.termsBody,
                      ),
                    ),
                    const _InnerDivider(),
                    _ActionRow(
                      icon: Icons.logout,
                      label: t.logout,
                      color: Colors.red,
                      onTap: () => _confirmLogout(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }

  void _showTextDialog(BuildContext context,
      {required String title, required String body}) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          title,
          style: const TextStyle(
              fontFamily: 'PoppinsRegular',
              fontWeight: FontWeight.w700,
              color: Color(primaryColor)),
        ),
        content: SingleChildScrollView(
          child: Text(body,
              style: const TextStyle(
                  fontFamily: 'PoppinsRegular', fontSize: 13, height: 1.6)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppLocalizations.of(context).actionClose,
                style: const TextStyle(color: Color(secondaryColor))),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    final t = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          t.logout,
          style: const TextStyle(
              fontFamily: 'PoppinsRegular',
              fontWeight: FontWeight.w700,
              color: Color(primaryColor)),
        ),
        content: Text(t.logoutConfirm,
            style: const TextStyle(fontFamily: 'PoppinsRegular')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t.actionCancel,
                style: const TextStyle(color: Colors.grey)),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await AuthApis().logout(context: context);
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: Text(t.logout),
          ),
        ],
      ),
    );
  }
}

// ── Shared widgets ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: 'PoppinsRegular',
          fontWeight: FontWeight.w600,
          fontSize: 12,
          color: Colors.grey.shade500,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(primaryColor).withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: child,
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.title,
    this.subtitle,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'PoppinsRegular',
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      color: Color(primaryColor),
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontFamily: 'PoppinsRegular',
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: enabled ? onChanged : null,
              activeThumbColor: const Color(secondaryColor),
              trackColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? const Color(secondaryColor).withValues(alpha: 0.3)
                    : Colors.grey.shade200,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 1,
      color: Colors.grey.shade100,
    );
  }
}

class _InnerDivider extends StatelessWidget {
  const _InnerDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 16,
      color: Colors.grey.shade100,
    );
  }
}

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const _ActionRow({
    required this.icon,
    required this.label,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? const Color(primaryColor);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: c),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'PoppinsRegular',
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  color: c,
                ),
              ),
            ),
            Icon(Icons.chevron_right,
                color: Colors.grey.shade400, size: 20),
          ],
        ),
      ),
    );
  }
}
