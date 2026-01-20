import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/theme.dart';
import '../providers/settings_provider.dart';
import '../providers/idle_timer_provider.dart';

class SettingsDrawer extends ConsumerStatefulWidget {
  const SettingsDrawer({super.key});

  @override
  ConsumerState<SettingsDrawer> createState() => _SettingsDrawerState();
}

class _SettingsDrawerState extends ConsumerState<SettingsDrawer> {
  late TextEditingController _apiKeyController;
  bool _obscureApiKey = true;

  @override
  void initState() {
    super.initState();
    _apiKeyController = TextEditingController();
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    if (settings.hasApiKey && _apiKeyController.text.isEmpty) {
      _apiKeyController.text = settings.apiKey!;
    }

    return Drawer(
      backgroundColor: CookbookColors.paper,
      child: SafeArea(
        child: Stack(
          children: [
            // Background ruled lines
            Positioned.fill(
              child: CookbookDecorations.ruledLines(spacing: 28),
            ),

            // Decorative elements
            Positioned(
              top: 120,
              right: 20,
              child: CookbookDecorations.coffeeRing(size: 60, opacity: 0.06),
            ),
            Positioned(
              bottom: 200,
              left: 30,
              child: CookbookDecorations.greaseSpot(size: 50, opacity: 0.08),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Icon(
                        Icons.settings,
                        color: CookbookColors.inkBrown,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Kitchen Notes',
                        style: CookbookFonts.handwriting.copyWith(
                          fontSize: 28,
                          color: CookbookColors.inkBrown,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  CookbookDecorations.handDrawnUnderline(width: 160),
                  const SizedBox(height: 32),

                  // API Key Section
                  _buildSection(
                    title: 'Secret Ingredient',
                    subtitle: 'Claude API Key for AI-powered recipes',
                    icon: Icons.vpn_key,
                    accentColor: CookbookColors.pencilOrange,
                    child: Column(
                      children: [
                        TextField(
                          controller: _apiKeyController,
                          obscureText: _obscureApiKey,
                          style: CookbookFonts.typewriter.copyWith(
                            fontSize: 14,
                          ),
                          decoration: InputDecoration(
                            hintText: 'sk-ant-...',
                            suffixIcon: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    _obscureApiKey
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: CookbookColors.textMuted,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscureApiKey = !_obscureApiKey;
                                    });
                                  },
                                ),
                                if (_apiKeyController.text.isNotEmpty)
                                  IconButton(
                                    icon: Icon(
                                      Icons.clear,
                                      color: CookbookColors.textMuted,
                                    ),
                                    onPressed: () {
                                      _apiKeyController.clear();
                                      ref.read(settingsProvider.notifier).clearApiKey();
                                    },
                                  ),
                              ],
                            ),
                          ),
                          onSubmitted: (value) => _saveApiKey(value),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _saveApiKey(_apiKeyController.text),
                            icon: const Icon(Icons.save, size: 18),
                            label: Text(
                              'Save Key',
                              style: CookbookFonts.handwriting.copyWith(
                                fontSize: 18,
                                color: CookbookColors.inkBrown,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Auto-select timeout Section
                  _buildSection(
                    title: 'Cooking Timer',
                    subtitle: 'Auto-select after idle time',
                    icon: Icons.timer,
                    accentColor: CookbookColors.pencilGreen,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Text(
                              '1m',
                              style: CookbookFonts.body.copyWith(
                                color: CookbookColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                            Expanded(
                              child: Slider(
                                value: settings.autoSelectMinutes.toDouble(),
                                min: 1,
                                max: 5,
                                divisions: 4,
                                label: '${settings.autoSelectMinutes} min',
                                onChanged: (value) {
                                  ref.read(settingsProvider.notifier)
                                      .setAutoSelectMinutes(value.round());
                                  ref.read(idleTimerProvider.notifier)
                                      .updateDuration(value.round() * 60);
                                },
                              ),
                            ),
                            Text(
                              '5m',
                              style: CookbookFonts.body.copyWith(
                                color: CookbookColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${settings.autoSelectMinutes} minute${settings.autoSelectMinutes > 1 ? 's' : ''}',
                          style: CookbookFonts.handwriting.copyWith(
                            color: CookbookColors.pencilGreen,
                            fontSize: 22,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Credit Usage Section
                  _buildSection(
                    title: 'Credit Usage',
                    subtitle: 'Today\'s API costs',
                    icon: Icons.attach_money,
                    accentColor: CookbookColors.pencilPurple,
                    child: Column(
                      children: [
                        // Usage bar
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (settings.creditsUsedToday / settings.dailyLimit).clamp(0.0, 1.0),
                            backgroundColor: CookbookColors.paperLines.withValues(alpha: 0.5),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              settings.isOverLimit
                                  ? CookbookColors.inkRed
                                  : CookbookColors.pencilPurple,
                            ),
                            minHeight: 8,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '\$${settings.creditsUsedToday.toStringAsFixed(4)}',
                              style: CookbookFonts.handwriting.copyWith(
                                color: settings.isOverLimit
                                    ? CookbookColors.inkRed
                                    : CookbookColors.pencilPurple,
                                fontSize: 24,
                              ),
                            ),
                            Text(
                              'of \$${settings.dailyLimit.toStringAsFixed(2)} limit',
                              style: CookbookFonts.body.copyWith(
                                color: CookbookColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Daily limit slider
                        Row(
                          children: [
                            Text(
                              '\$0.50',
                              style: CookbookFonts.body.copyWith(
                                color: CookbookColors.textMuted,
                                fontSize: 10,
                              ),
                            ),
                            Expanded(
                              child: Slider(
                                value: settings.dailyLimit,
                                min: 0.50,
                                max: 10.0,
                                divisions: 19,
                                label: '\$${settings.dailyLimit.toStringAsFixed(2)}',
                                onChanged: (value) {
                                  ref.read(settingsProvider.notifier)
                                      .setDailyLimit(value);
                                },
                              ),
                            ),
                            Text(
                              '\$10',
                              style: CookbookFonts.body.copyWith(
                                color: CookbookColors.textMuted,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Daily limit: \$${settings.dailyLimit.toStringAsFixed(2)}',
                          style: CookbookFonts.body.copyWith(
                            color: CookbookColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // About Section
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: CookbookColors.paperDark,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: CookbookColors.inkBrown.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: CookbookColors.inkBrown,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'About This Recipe Book',
                              style: CookbookFonts.handwriting.copyWith(
                                color: CookbookColors.inkBrown,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'AI-powered live coding music.\n'
                          'Built with Flutter & Strudel.cc\n'
                          'Powered by Claude AI',
                          style: CookbookFonts.body.copyWith(
                            color: CookbookColors.textMuted,
                            fontSize: 11,
                            height: 1.5,
                          ),
                        ),
                      ],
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

  Widget _buildSection({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CookbookColors.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: CookbookColors.inkSmudge,
            blurRadius: 4,
            offset: const Offset(1, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accentColor, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: CookbookFonts.handwriting.copyWith(
                  color: CookbookColors.inkBlue,
                  fontSize: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: CookbookFonts.body.copyWith(
              color: CookbookColors.textMuted,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  void _saveApiKey(String value) {
    if (value.isNotEmpty) {
      ref.read(settingsProvider.notifier).setApiKey(value);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Secret ingredient saved!',
            style: CookbookFonts.body.copyWith(color: CookbookColors.paper),
          ),
          backgroundColor: CookbookColors.pencilGreen,
        ),
      );
      Navigator.pop(context);
    }
  }
}
