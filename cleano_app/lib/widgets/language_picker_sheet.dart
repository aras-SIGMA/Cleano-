import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import '../services/locale_service.dart';

/// Helper aman pembaca terjemahan BuildContext dengan fallback bahasa Indonesia.
extension CleanoL10n on BuildContext {
  AppLocalizations get l10n =>
      AppLocalizations.of(this) ?? lookupAppLocalizations(LocaleService.instance.locale.value);
}

/// Tombol toggle ringkas ID/EN untuk ganti bahasa langsung tanpa modal.
class LanguageToggleSwitch extends StatelessWidget {
  const LanguageToggleSwitch({super.key, this.onDark = false});

  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: LocaleService.instance.locale,
      builder: (context, locale, _) {
        final isEn = locale.languageCode == 'en';
        final trackBg = onDark
            ? Colors.white.withValues(alpha: 0.16)
            : AppTheme.primary.withValues(alpha: 0.08);
        final trackBorder = onDark
            ? Colors.white.withValues(alpha: 0.32)
            : AppTheme.primary.withValues(alpha: 0.22);

        return Semantics(
          toggled: isEn,
          label: context.l10n.languageSettingTitle,
          child: InkWell(
            onTap: () => LocaleService.instance.setLocale(isEn ? 'id' : 'en'),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: trackBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: trackBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _segment('ID', !isEn),
                  _segment('EN', isEn),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _segment(String label, bool active) {
    final activeBg = onDark ? Colors.white : AppTheme.primary;
    final activeFg = onDark ? AppTheme.primary : Colors.white;
    final inactiveFg = onDark ? Colors.white.withValues(alpha: 0.85) : AppTheme.textSecondary;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: active ? activeBg : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: active ? activeFg : inactiveFg,
        ),
      ),
    );
  }
}

/// Tombol pill ringkas untuk membuka pemilih bahasa sistem.
class LanguageChipButton extends StatelessWidget {
  const LanguageChipButton({super.key, this.onDark = false});

  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: LocaleService.instance.locale,
      builder: (context, locale, _) {
        final code = locale.languageCode.toUpperCase();
        final fg = onDark ? Colors.white : AppTheme.primary;
        final bg = onDark
            ? Colors.white.withValues(alpha: 0.16)
            : AppTheme.primary.withValues(alpha: 0.08);
        final border = onDark
            ? Colors.white.withValues(alpha: 0.32)
            : AppTheme.primary.withValues(alpha: 0.22);

        return Semantics(
          button: true,
          label: context.l10n.languageSettingTitle,
          child: InkWell(
            onTap: () => showLanguagePickerSheet(context),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.language_rounded, size: 15, color: fg),
                  const SizedBox(width: 5),
                  Text(
                    code,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Menampilkan modal bottom-sheet pemilih bahasa sistem (Indonesia / English).
Future<void> showLanguagePickerSheet(BuildContext context) {
  final l10n = context.l10n;
  final currentCode = LocaleService.instance.locale.value.languageCode;

  return showModalBottomSheet<void>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppTheme.border,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.language_rounded, color: AppTheme.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.languageSettingTitle,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      l10n.languageSettingSubtitle,
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _LanguageOptionTile(
            label: l10n.languageIndonesian,
            badge: 'ID',
            selected: currentCode == 'id',
            onTap: () => _applyLanguage(ctx, context, 'id', (u) => u.languageIndonesian),
          ),
          const SizedBox(height: 10),
          _LanguageOptionTile(
            label: l10n.languageEnglish,
            badge: 'EN',
            selected: currentCode == 'en',
            onTap: () => _applyLanguage(ctx, context, 'en', (u) => u.languageEnglish),
          ),
        ],
      ),
    ),
  );
}

Future<void> _applyLanguage(
  BuildContext sheetCtx,
  BuildContext parentCtx,
  String code,
  String Function(AppLocalizations) labelOf,
) async {
  await LocaleService.instance.setLocale(code);
  if (!sheetCtx.mounted) return;
  Navigator.pop(sheetCtx);
  if (!parentCtx.mounted) return;
  final updated = lookupAppLocalizations(Locale(code));
  ScaffoldMessenger.of(parentCtx).showSnackBar(
    SnackBar(
      content: Text(updated.languageChanged(labelOf(updated))),
      backgroundColor: AppTheme.primary,
      behavior: SnackBarBehavior.floating,
    ),
  );
}

class _LanguageOptionTile extends StatelessWidget {
  const _LanguageOptionTile({
    required this.label,
    required this.badge,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String badge;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary.withValues(alpha: 0.08) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppTheme.primary : AppTheme.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: selected ? AppTheme.primary : const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : AppTheme.textPrimary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            if (selected) const Icon(Icons.check_circle_rounded, color: AppTheme.primary, size: 22),
          ],
        ),
      ),
    );
  }
}
