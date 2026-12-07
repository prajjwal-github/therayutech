import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:therayu_user/l10n/app_localizations.dart';
import 'package:therayu_user/l10n/locale_controller.dart';
import 'package:therayu_user/utils/colors.dart';

/// Language picker — English / हिंदी / मराठी. Selecting one switches the whole
/// app immediately (via [localeProvider]) and persists the choice on-device.
class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final current = ref.watch(localeProvider).languageCode;

    final options = <_LangOption>[
      _LangOption('en', t.languageNativeEnglish, t.languageEnglish),
      _LangOption('hi', t.languageNativeHindi, t.languageHindi),
      _LangOption('mr', t.languageNativeMarathi, t.languageMarathi),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          t.language,
          style: const TextStyle(
            fontFamily: 'PoppinsRegular',
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: Color(primaryColor),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
            child: Text(
              t.chooseLanguage,
              style: TextStyle(
                fontFamily: 'PoppinsRegular',
                fontSize: 13,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          ...options.map((o) {
            final selected = o.code == current;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected
                      ? const Color(secondaryColor)
                      : const Color(0xFFE5E5E5),
                  width: selected ? 1.5 : 1,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () async {
                  await ref
                      .read(localeProvider.notifier)
                      .setLocale(Locale(o.code));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content:
                            Text(AppLocalizations.of(context).languageApplied),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  }
                },
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Icon(
                        selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: selected
                            ? const Color(secondaryColor)
                            : const Color(0xFF939393),
                        size: 22,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              o.native,
                              style: const TextStyle(
                                fontFamily: 'PoppinsRegular',
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                                color: Color(primaryColor),
                              ),
                            ),
                            Text(
                              o.english,
                              style: TextStyle(
                                fontFamily: 'PoppinsRegular',
                                fontSize: 12,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _LangOption {
  final String code;
  final String native;
  final String english;
  const _LangOption(this.code, this.native, this.english);
}
