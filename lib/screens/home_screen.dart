import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/theme.dart';
import '../models/strudel_state.dart';
import '../providers/category_provider.dart';
import '../providers/strudel_provider.dart';
import '../providers/idle_timer_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/choice_button.dart';
import '../widgets/recipe_steps.dart';
import '../widgets/idle_timer_bar.dart';
import '../widgets/settings_drawer.dart';
import '../widgets/strudel_webview.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<StrudelWebViewState> _webViewKey = GlobalKey<StrudelWebViewState>();
  final TextEditingController _codeController = TextEditingController();
  String _lastSavedCode = '';
  bool _isDirty = false;

  @override
  void initState() {
    super.initState();
    _codeController.addListener(_onCodeChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(idleTimerProvider.notifier).start();
    });
  }

  void _onCodeChanged() {
    final isDirty = _codeController.text != _lastSavedCode;
    if (isDirty != _isDirty) {
      setState(() {
        _isDirty = isDirty;
      });
      // Pause auto-selection while dirty
      if (_isDirty) {
        ref.read(idleTimerProvider.notifier).pause();
      } else {
        ref.read(idleTimerProvider.notifier).resume();
      }
    }
  }

  void _saveCode() {
    final code = _codeController.text;
    _lastSavedCode = code;
    setState(() {
      _isDirty = false;
    });
    ref.read(strudelProvider.notifier).setCode(code);
    ref.read(idleTimerProvider.notifier).resume();
  }

  @override
  void dispose() {
    _codeController.removeListener(_onCodeChanged);
    _codeController.dispose();
    super.dispose();
  }

  void _onChoiceSelected(String choice) {
    ref.read(idleTimerProvider.notifier).onUserInteraction();

    final categoryState = ref.read(categoryProvider);
    ref.read(strudelProvider.notifier).makeChoice(
      categoryState.currentType,
      choice,
    );

    ref.read(categoryProvider.notifier).advanceToNext();
  }

  @override
  Widget build(BuildContext context) {
    final categoryState = ref.watch(categoryProvider);
    final strudelState = ref.watch(strudelProvider);
    final settings = ref.watch(settingsProvider);

    final buttonColors = [
      CookbookColors.pencilOrange,
      CookbookColors.pencilGreen,
      CookbookColors.pencilPurple,
    ];

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: CookbookColors.paper,
      drawer: const SettingsDrawer(),
      body: Stack(
        children: [
          // Background ruled lines
          Positioned.fill(
            child: CookbookDecorations.ruledLines(spacing: 28),
          ),

          // Main content
          SafeArea(
            child: Column(
              children: [
                // Header with logo and settings
                _buildHeader(settings.hasApiKey, strudelState.isPlaying),

                // Main content area - split layout
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Left side - Recipe Steps
                      SizedBox(
                        width: 280,
                        child: Container(
                          margin: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: CookbookColors.paper,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: CookbookColors.inkBrown.withValues(alpha: 0.2),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: CookbookColors.inkSmudge,
                                blurRadius: 8,
                                offset: const Offset(2, 2),
                              ),
                            ],
                          ),
                          child: RecipeSteps(
                            musicContext: strudelState.context,
                            isLoading: strudelState.isLoading,
                          ),
                        ),
                      ),

                      // Right side - Visualization and choices
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              // Visualizer area (compact bar)
                              SizedBox(
                                height: 80,
                                child: _buildVisualizerArea(strudelState),
                              ),

                              const SizedBox(height: 12),

                              // Code display (expanded)
                              Expanded(
                                child: _buildCodeDisplay(strudelState),
                              ),

                              const SizedBox(height: 24),

                              // Choice buttons with integrated title
                              _buildChoiceSection(
                                categoryState,
                                buttonColors,
                                strudelState.isLoading,
                              ),

                              const SizedBox(height: 12),

                              // Timer bar
                              const IdleTimerBar(),

                              // Error display
                              if (strudelState.error != null)
                                _buildErrorDisplay(strudelState.error!),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Strudel WebView for audio engine (hidden)
          Positioned(
            bottom: 0,
            right: 0,
            child: StrudelWebView(
              key: _webViewKey,
              code: strudelState.code,
              onPlayingChanged: (playing) {
                ref.read(strudelProvider.notifier).setPlaying(playing);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool hasApiKey, bool isPlaying) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          // Settings button
          IconButton(
            icon: Stack(
              children: [
                Icon(
                  Icons.menu_book,
                  color: CookbookColors.inkBrown,
                  size: 28,
                ),
                if (!hasApiKey)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: CookbookColors.inkRed,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () {
              _scaffoldKey.currentState?.openDrawer();
            },
          ),

          const Spacer(),

          // Logo/Title
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Logo image
              Image.asset(
                'assets/images/logo.png',
                height: 64,
                filterQuality: FilterQuality.high,
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Apple Strudel',
                    style: CookbookFonts.display.copyWith(
                      fontSize: 28,
                      color: CookbookColors.inkBrown,
                    ),
                  ),
                  Text(
                    'a musical recipe',
                    style: CookbookFonts.cursive.copyWith(
                      fontSize: 14,
                      color: CookbookColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const Spacer(),

          // Play/pause button - big and prominent
          GestureDetector(
            onTap: () {
              if (isPlaying) {
                _webViewKey.currentState?.pause();
                ref.read(idleTimerProvider.notifier).pause();
              } else {
                _webViewKey.currentState?.play();
                ref.read(idleTimerProvider.notifier).resume();
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: isPlaying
                    ? CookbookColors.pencilGreen.withValues(alpha: 0.15)
                    : CookbookColors.paperDark,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: isPlaying
                      ? CookbookColors.pencilGreen
                      : CookbookColors.inkBrown.withValues(alpha: 0.3),
                  width: 2,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: isPlaying ? CookbookColors.pencilGreen : CookbookColors.inkBrown,
                    size: 32,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isPlaying ? 'Pause' : 'Play',
                    style: CookbookFonts.handwriting.copyWith(
                      fontSize: 20,
                      color: isPlaying ? CookbookColors.pencilGreen : CookbookColors.inkBrown,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientPrompt(CategoryState categoryState) {
    final categoryName = _formatCategoryName(categoryState.currentType.name);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: CookbookColors.paperDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: CookbookColors.inkBrown.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getCategoryIcon(categoryState.currentType.name),
            color: CookbookColors.pencilOrange,
            size: 24,
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Next ingredient:',
                style: CookbookFonts.body.copyWith(
                  fontSize: 12,
                  color: CookbookColors.textMuted,
                ),
              ),
              Text(
                categoryName,
                style: CookbookFonts.handwriting.copyWith(
                  fontSize: 24,
                  color: CookbookColors.inkBlue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVisualizerArea(StrudelState strudelState) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: CookbookColors.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: CookbookColors.inkBrown.withValues(alpha: 0.2),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            // Waveform visualizer or flat line
            Positioned.fill(
              child: strudelState.isPlaying
                  ? _WaveformVisualizer()
                  : CustomPaint(
                      painter: _FlatLinePainter(),
                    ),
            ),
            // Playing indicator
            if (strudelState.isPlaying)
              Positioned(
                top: 8,
                right: 12,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: CookbookColors.pencilGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'cooking...',
                      style: CookbookFonts.cursive.copyWith(
                        fontSize: 12,
                        color: CookbookColors.pencilGreen,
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

  Widget _buildCodeDisplay(StrudelState strudelState) {
    // Sync controller with generated code (only when NOT dirty)
    if (!_isDirty && strudelState.code != _lastSavedCode && strudelState.code.isNotEmpty) {
      _lastSavedCode = strudelState.code;
      _codeController.text = strudelState.code;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CookbookColors.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isDirty
              ? CookbookColors.pencilOrange.withValues(alpha: 0.5)
              : CookbookColors.inkBrown.withValues(alpha: 0.2),
          width: _isDirty ? 2 : 1,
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
              Icon(
                Icons.restaurant_menu,
                color: CookbookColors.pencilOrange,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'The Recipe',
                style: CookbookFonts.handwriting.copyWith(
                  fontSize: 18,
                  color: CookbookColors.inkBrown,
                ),
              ),
              if (_isDirty) ...[
                const SizedBox(width: 8),
                Text(
                  '(edited)',
                  style: CookbookFonts.body.copyWith(
                    fontSize: 11,
                    color: CookbookColors.pencilOrange,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
              const Spacer(),
              // Save button (only when dirty)
              if (_isDirty)
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: _saveCode,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: CookbookColors.pencilOrange.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: CookbookColors.pencilOrange),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.save,
                            size: 16,
                            color: CookbookColors.pencilOrange,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Save',
                            style: CookbookFonts.body.copyWith(
                              fontSize: 12,
                              color: CookbookColors.pencilOrange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(color: CookbookColors.paperLines, height: 1),
          const SizedBox(height: 8),
          Expanded(
            child: strudelState.code.isEmpty && _codeController.text.isEmpty
                ? Center(
                    child: Text(
                      'Your musical recipe will appear here...',
                      style: CookbookFonts.cursive.copyWith(
                        fontSize: 16,
                        color: CookbookColors.textMuted,
                      ),
                    ),
                  )
                : TextField(
                    controller: _codeController,
                    maxLines: null,
                    expands: true,
                    style: CookbookFonts.typewriter.copyWith(
                      fontSize: 11,
                      height: 1.5,
                      color: CookbookColors.inkBlack.withValues(alpha: 0.8),
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildChoiceSection(
    CategoryState categoryState,
    List<Color> colors,
    bool isLoading,
  ) {
    final categoryName = _formatCategoryName(categoryState.currentType.name);
    final options = categoryState.currentOptions;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CookbookColors.paperDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: CookbookColors.inkBrown.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          // Title row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _getCategoryIcon(categoryState.currentType.name),
                color: CookbookColors.pencilOrange,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                categoryName,
                style: CookbookFonts.handwriting.copyWith(
                  fontSize: 22,
                  color: CookbookColors.inkBrown,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Buttons row
          Row(
            children: options.asMap().entries.map((entry) {
              final index = entry.key;
              final option = entry.value;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: index == 0 ? 0 : 6,
                    right: index == options.length - 1 ? 0 : 6,
                  ),
                  child: ChoiceButton(
                    label: option,
                    onPressed: () => _onChoiceSelected(option),
                    isDisabled: isLoading,
                    accentColor: colors[index % colors.length],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorDisplay(String error) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: CookbookColors.inkRed.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: CookbookColors.inkRed),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber, color: CookbookColors.inkRed),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              error,
              style: CookbookFonts.body.copyWith(
                color: CookbookColors.inkRed,
                fontSize: 12,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: CookbookColors.inkRed, size: 18),
            onPressed: () {
              ref.read(strudelProvider.notifier).clearError();
            },
          ),
        ],
      ),
    );
  }

  String _formatCategoryName(String name) {
    switch (name.toLowerCase()) {
      case 'genre':
        return 'Choose a Style';
      case 'tempo':
        return 'Set the Pace';
      case 'mood':
        return 'Add Some Feeling';
      case 'instruments':
        return 'Pick Your Sounds';
      case 'texture':
        return 'Layer It Up';
      case 'energy':
        return 'Turn Up the Heat';
      default:
        return name;
    }
  }

  IconData _getCategoryIcon(String name) {
    switch (name.toLowerCase()) {
      case 'genre':
        return Icons.category;
      case 'tempo':
        return Icons.speed;
      case 'mood':
        return Icons.emoji_emotions;
      case 'instruments':
        return Icons.piano;
      case 'texture':
        return Icons.layers;
      case 'energy':
        return Icons.bolt;
      default:
        return Icons.music_note;
    }
  }
}

// Animated waveform visualizer
class _WaveformVisualizer extends StatefulWidget {
  @override
  State<_WaveformVisualizer> createState() => _WaveformVisualizerState();
}

class _WaveformVisualizerState extends State<_WaveformVisualizer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _WaveformPainter(
            animationValue: _controller.value,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class _WaveformPainter extends CustomPainter {
  final double animationValue;

  _WaveformPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = CookbookColors.pencilOrange.withValues(alpha: 0.6)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path();
    final centerY = size.height / 2;
    final waveCount = 3;

    for (int wave = 0; wave < waveCount; wave++) {
      final waveOffset = wave * 0.3;
      final amplitude = (size.height * 0.3) * (1 - wave * 0.25);
      final frequency = 2 + wave;

      path.reset();

      for (double x = 0; x <= size.width; x += 2) {
        final progress = x / size.width;
        final phase = (animationValue + waveOffset) * 2 * 3.14159;
        final y = centerY +
            amplitude *
                _smoothNoise(progress * frequency + phase) *
                _envelope(progress);

        if (x == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }

      paint.color = [
        CookbookColors.pencilOrange,
        CookbookColors.pencilGreen,
        CookbookColors.pencilPurple,
      ][wave]
          .withValues(alpha: 0.4 - wave * 0.1);

      canvas.drawPath(path, paint);
    }
  }

  double _smoothNoise(double x) {
    // Simple smooth wave using sine combinations
    return (
      0.5 * _sin(x * 2.1) +
      0.3 * _sin(x * 3.7 + 0.5) +
      0.2 * _sin(x * 5.3 + 1.2)
    );
  }

  double _sin(double x) => (x * 3.14159 * 2).remainder(6.28318) < 3.14159
      ? _fastSin((x * 3.14159 * 2).remainder(3.14159))
      : -_fastSin((x * 3.14159 * 2).remainder(3.14159));

  double _fastSin(double x) {
    // Approximation of sine
    final x2 = x * x;
    return x * (1 - x2 / 6 * (1 - x2 / 20));
  }

  double _envelope(double x) {
    // Fade in and out at edges
    if (x < 0.1) return x / 0.1;
    if (x > 0.9) return (1 - x) / 0.1;
    return 1.0;
  }

  @override
  bool shouldRepaint(covariant _WaveformPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

class _FlatLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = CookbookColors.inkBrown.withValues(alpha: 0.2)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final centerY = size.height / 2;
    canvas.drawLine(
      Offset(20, centerY),
      Offset(size.width - 20, centerY),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
