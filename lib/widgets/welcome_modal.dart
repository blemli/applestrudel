import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/theme.dart';
import '../providers/settings_provider.dart';

class WelcomeModal extends ConsumerStatefulWidget {
  const WelcomeModal({super.key});

  @override
  ConsumerState<WelcomeModal> createState() => _WelcomeModalState();
}

class _WelcomeModalState extends ConsumerState<WelcomeModal> {
  final TextEditingController _apiKeyController = TextEditingController();
  final FocusNode _apiKeyFocusNode = FocusNode();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _apiKeyController.dispose();
    _apiKeyFocusNode.dispose();
    super.dispose();
  }

  Future<void> _openAnthropicConsole() async {
    final uri = Uri.parse('https://console.anthropic.com');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _saveApiKey() async {
    final apiKey = _apiKeyController.text.trim();
    if (apiKey.isEmpty) {
      setState(() => _error = 'Please enter your API key');
      return;
    }

    if (!apiKey.startsWith('sk-ant-')) {
      setState(() => _error = 'Invalid API key format. Should start with sk-ant-');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    await ref.read(settingsProvider.notifier).setApiKey(apiKey);

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 500,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: CookbookColors.paper,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: CookbookColors.inkSmudge.withValues(alpha: 0.5),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Logo
            Image.asset(
              'assets/images/logo.png',
              height: 180,
              filterQuality: FilterQuality.high,
            ),
            const SizedBox(height: 24),

            // Title
            Text(
              'Welcome to Apple Strudel',
              style: CookbookFonts.display.copyWith(
                fontSize: 32,
                color: CookbookColors.inkBrown,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'AI-powered live coding music',
              style: CookbookFonts.cursive.copyWith(
                fontSize: 18,
                color: CookbookColors.textMuted,
              ),
            ),
            const SizedBox(height: 32),

            // API Key input
            Text(
              'Enter your Claude API key to get started',
              style: CookbookFonts.body.copyWith(
                fontSize: 14,
                color: CookbookColors.inkBrown,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _apiKeyController,
              focusNode: _apiKeyFocusNode,
              autofocus: true,
              obscureText: true,
              enableInteractiveSelection: true,
              style: CookbookFonts.typewriter.copyWith(fontSize: 14),
              decoration: InputDecoration(
                hintText: 'sk-ant-...',
                hintStyle: CookbookFonts.typewriter.copyWith(
                  color: CookbookColors.textMuted,
                  fontSize: 14,
                ),
                filled: true,
                fillColor: CookbookColors.paperDark,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: CookbookColors.inkBrown.withValues(alpha: 0.3),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: CookbookColors.inkBrown.withValues(alpha: 0.3),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: CookbookColors.pencilOrange,
                    width: 2,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              onSubmitted: (_) => _saveApiKey(),
            ),

            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: CookbookFonts.body.copyWith(
                  color: CookbookColors.inkRed,
                  fontSize: 12,
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Start button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveApiKey,
                style: ElevatedButton.styleFrom(
                  backgroundColor: CookbookColors.pencilOrange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        'Start Cooking',
                        style: CookbookFonts.handwriting.copyWith(
                          fontSize: 20,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 16),
            GestureDetector(
              onTap: _openAnthropicConsole,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Get your API key at ',
                        style: CookbookFonts.body.copyWith(
                          fontSize: 12,
                          color: CookbookColors.textMuted,
                        ),
                      ),
                      TextSpan(
                        text: 'console.anthropic.com',
                        style: CookbookFonts.body.copyWith(
                          fontSize: 12,
                          color: CookbookColors.pencilOrange,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Show the welcome modal
Future<void> showWelcomeModal(BuildContext context) {
  return showDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: CookbookColors.inkBrown.withValues(alpha: 0.7),
    builder: (context) => const WelcomeModal(),
  );
}
