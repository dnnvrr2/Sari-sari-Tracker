import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/theme/app_theme.dart';
import '../../state/app_providers.dart';

/// First-launch language selector shown before the user picks Bisaya or English.
///
/// Displays clear bilingual labels so store owners can choose immediately
/// without needing to read a language they don't prefer.
class LanguageWelcomeScreen extends ConsumerStatefulWidget {
  const LanguageWelcomeScreen({super.key});

  @override
  ConsumerState<LanguageWelcomeScreen> createState() =>
      _LanguageWelcomeScreenState();
}

class _LanguageWelcomeScreenState extends ConsumerState<LanguageWelcomeScreen> {
  String _selectedCode = 'ceb';
  bool _saving = false;

  Future<void> _confirm() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref.read(settingsRepositoryProvider).updateLanguage(_selectedCode);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isBisaya = _selectedCode == 'ceb';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        PhosphorIconsRegular.storefront,
                        color: AppColors.background,
                        size: 36,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Sari-Sari Tracker',
                    style: textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isBisaya
                        ? 'Pilia ang imong pinulongan'
                        : 'Choose your language',
                    style: textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isBisaya
                        ? 'Pwede kini usbon bisan kanus-a sa Settings.'
                        : 'You can change this anytime in Settings.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  _LanguageOptionCard(
                    key: const ValueKey('lang_option_ceb'),
                    title: 'Bisaya (Cebuano)',
                    subtitle: 'Ibaligya · Mga Paninda · Report · Settings',
                    selected: _selectedCode == 'ceb',
                    onTap: () => setState(() => _selectedCode = 'ceb'),
                  ),
                  const SizedBox(height: 12),
                  _LanguageOptionCard(
                    key: const ValueKey('lang_option_en'),
                    title: 'English',
                    subtitle: 'Sell · Items · Report · Settings',
                    selected: _selectedCode == 'en',
                    onTap: () => setState(() => _selectedCode = 'en'),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    key: const ValueKey('lang_continue_btn'),
                    onPressed: _saving ? null : _confirm,
                    child: Text(isBisaya ? 'Padayon' : 'Continue'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageOptionCard extends StatelessWidget {
  const _LanguageOptionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: selected ? AppColors.primaryTint : AppColors.surface,
      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.borderRadius),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.borderStrong,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? PhosphorIconsFill.checkCircle
                    : PhosphorIconsRegular.circle,
                color: selected ? AppColors.primary : AppColors.textSecondary,
                size: 26,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.titleMedium?.copyWith(
                        color: selected
                            ? AppColors.primaryDark
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
