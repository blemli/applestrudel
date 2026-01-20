import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../widgets/welcome_modal.dart';
import '../services/media_controls_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<StrudelWebViewState> _webViewKey = GlobalKey<StrudelWebViewState>();
  final TextEditingController _codeController = TextEditingController();
  final FocusNode _codeFocusNode = FocusNode();
  String _lastSavedCode = '';
  bool _isDirty = false;
  bool _isValid = true;
  String? _validationError;
  Timer? _validationTimer;

  // Default starter recipe
  static const String _starterRecipe = '''stack(
  // Bass
  note("c1 ~ c1 ~ eb1 ~ c1 ~").slow(2).s("sawtooth").lpf(300).gain(0.6),
  // Kick
  s("bd*4").gain(0.8),
  // Chords
  note("<c3 eb3 g3> <bb2 d3 f3>").slow(4).s("sine").room(0.5).gain(0.4)
).cps(120/120/2).play()''';

  bool _welcomeShown = false;

  @override
  void initState() {
    super.initState();
    _codeController.text = _starterRecipe;
    _lastSavedCode = _starterRecipe;
    _codeController.addListener(_onCodeChanged);
    _initMediaControls();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(idleTimerProvider.notifier).start();
      // Load starter recipe
      ref.read(strudelProvider.notifier).setCode(_starterRecipe);
      // Check if we need to show welcome modal
      _checkShowWelcome();
    });
  }

  void _checkShowWelcome() {
    final settings = ref.read(settingsProvider);
    if (settings.isLoaded && !settings.hasApiKey && !_welcomeShown) {
      _welcomeShown = true;
      showWelcomeModal(context);
    } else if (!settings.isLoaded) {
      // Wait for settings to load
      Future.delayed(const Duration(milliseconds: 100), _checkShowWelcome);
    }
  }

  void _initMediaControls() {
    MediaControlsService.onPlay = () {
      final hasCode = _codeController.text.trim().isNotEmpty;
      if (hasCode) {
        _webViewKey.currentState?.play();
        ref.read(strudelProvider.notifier).setPlaying(true);
      }
    };

    MediaControlsService.onPause = () {
      _webViewKey.currentState?.pause();
      ref.read(strudelProvider.notifier).setPlaying(false);
    };

    MediaControlsService.onPlayPause = () {
      final isPlaying = ref.read(strudelProvider).isPlaying;
      final hasCode = _codeController.text.trim().isNotEmpty;
      if (isPlaying) {
        _webViewKey.currentState?.pause();
        ref.read(strudelProvider.notifier).setPlaying(false);
      } else if (hasCode) {
        _webViewKey.currentState?.play();
        ref.read(strudelProvider.notifier).setPlaying(true);
      }
    };

    MediaControlsService.onNext = () {
      _goForwardOrAutoSelect();
    };

    MediaControlsService.onPrevious = () {
      _goBackInHistory();
    };

    // Set up history navigation callback
    ref.read(strudelProvider.notifier).onHistoryNavigate = () {
      // Trigger play when navigating history
      _webViewKey.currentState?.play();
    };

    MediaControlsService.initialize();
  }

  void _goToHistoryIndex(int index) {
    // Discard dirty edits when navigating history
    if (_isDirty) {
      _discardChanges();
    }
    ref.read(strudelProvider.notifier).goToHistoryIndex(index);
  }

  void _goBackInHistory() {
    final notifier = ref.read(strudelProvider.notifier);
    if (notifier.canGoBack) {
      if (_isDirty) {
        _discardChanges();
      }
      notifier.goBack();
    }
  }

  void _goForwardOrAutoSelect() {
    final notifier = ref.read(strudelProvider.notifier);
    if (notifier.canGoForward) {
      if (_isDirty) {
        _discardChanges();
      }
      notifier.goForward();
    } else if (!_isDirty) {
      ref.read(idleTimerProvider.notifier).forceAutoSelect();
    }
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

    // Debounced validation
    _validationTimer?.cancel();
    _validationTimer = Timer(const Duration(milliseconds: 300), _validateCode);
  }

  Future<void> _validateCode() async {
    final code = _codeController.text;
    if (code.trim().isEmpty) {
      setState(() {
        _isValid = false;
        _validationError = 'Code is empty';
      });
      return;
    }

    final result = await _webViewKey.currentState?.validateCode(code) ??
        _localValidate(code);

    setState(() {
      _isValid = result['valid'] == true;
      _validationError = result['error'] as String?;
    });
  }

  Map<String, dynamic> _localValidate(String code) {
    final trimmed = code.trim();
    if (trimmed.isEmpty) {
      return {'valid': false, 'error': 'Code is empty'};
    }
    if (!trimmed.endsWith('.play()')) {
      return {'valid': false, 'error': 'Code should end with .play()'};
    }
    return {'valid': true, 'error': null};
  }

  void _saveCode() {
    final code = _codeController.text;
    if (code.trim().isEmpty || !_isValid) return;
    _lastSavedCode = code;
    setState(() {
      _isDirty = false;
    });
    ref.read(strudelProvider.notifier).setCode(code);
    ref.read(idleTimerProvider.notifier).resume();
  }

  void _discardChanges() {
    _codeController.text = _lastSavedCode;
    setState(() {
      _isDirty = false;
      _isValid = true;
      _validationError = null;
    });
    ref.read(idleTimerProvider.notifier).resume();
  }

  @override
  void dispose() {
    _validationTimer?.cancel();
    _codeController.removeListener(_onCodeChanged);
    _codeController.dispose();
    _codeFocusNode.dispose();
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

    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent) return KeyEventResult.ignored;

        // Handle Cmd+S (macOS) or Ctrl+S (Windows/Linux) to save
        if (event.logicalKey == LogicalKeyboardKey.keyS &&
            (HardwareKeyboard.instance.isMetaPressed ||
             HardwareKeyboard.instance.isControlPressed)) {
          if (_isDirty && _codeController.text.trim().isNotEmpty) {
            _saveCode();
          }
          return KeyEventResult.handled;
        }

        // Handle media keys for play/pause
        if (event.logicalKey == LogicalKeyboardKey.mediaPlayPause ||
            event.logicalKey == LogicalKeyboardKey.mediaPlay ||
            event.logicalKey == LogicalKeyboardKey.mediaPause) {
          final isPlaying = ref.read(strudelProvider).isPlaying;
          final hasCode = _codeController.text.trim().isNotEmpty;
          if (isPlaying) {
            _webViewKey.currentState?.pause();
            ref.read(strudelProvider.notifier).setPlaying(false);
          } else if (hasCode) {
            _webViewKey.currentState?.play();
            ref.read(strudelProvider.notifier).setPlaying(true);
          }
          return KeyEventResult.handled;
        }

        // Handle next track -> go forward or auto-select
        if (event.logicalKey == LogicalKeyboardKey.mediaTrackNext) {
          _goForwardOrAutoSelect();
          return KeyEventResult.handled;
        }

        // Handle previous track -> go back in history
        if (event.logicalKey == LogicalKeyboardKey.mediaTrackPrevious) {
          _goBackInHistory();
          return KeyEventResult.handled;
        }

        // Handle space bar for play/pause (when not in text field)
        if (event.logicalKey == LogicalKeyboardKey.space &&
            !_codeFocusNode.hasFocus) {
          final isPlaying = ref.read(strudelProvider).isPlaying;
          final hasCode = _codeController.text.trim().isNotEmpty;
          if (isPlaying) {
            _webViewKey.currentState?.pause();
            ref.read(strudelProvider.notifier).setPlaying(false);
          } else if (hasCode) {
            _webViewKey.currentState?.play();
            ref.read(strudelProvider.notifier).setPlaying(true);
          }
          return KeyEventResult.handled;
        }

        // Handle Escape to cancel editing and unfocus
        if (event.logicalKey == LogicalKeyboardKey.escape) {
          if (_codeFocusNode.hasFocus) {
            if (_isDirty) {
              _discardChanges();
            }
            _codeFocusNode.unfocus();
            return KeyEventResult.handled;
          }
        }

        return KeyEventResult.ignored;
      },
      child: Scaffold(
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
            child: Padding(
              padding: const EdgeInsets.only(top: 28), // Space for macOS window buttons
              child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Left side - Recipe Steps + Settings at bottom
                SizedBox(
                  width: 280,
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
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
                            history: strudelState.history,
                            currentIndex: strudelState.currentHistoryIndex,
                            isLoading: strudelState.isLoading,
                            onStepTap: _goToHistoryIndex,
                          ),
                        ),
                      ),
                      // Settings button at bottom
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            icon: Stack(
                              children: [
                                Icon(
                                  Icons.settings,
                                  color: CookbookColors.inkBrown.withValues(alpha: 0.6),
                                  size: 24,
                                ),
                                if (!settings.hasApiKey)
                                  Positioned(
                                    right: 0,
                                    top: 0,
                                    child: Container(
                                      width: 8,
                                      height: 8,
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
                        ),
                      ),
                    ],
                  ),
                ),

                // Right side - Visualization and choices
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Visualizer area with play/pause button
                        SizedBox(
                          height: 80,
                          child: _buildVisualizerWithControls(strudelState),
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
                MediaControlsService.setPlayingState(playing);
                if (playing) {
                  MediaControlsService.setNowPlaying(
                    title: 'Live Composition',
                    artist: 'Apple Strudel',
                  );
                }
              },
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildVisualizerWithControls(StrudelState strudelState) {
    final isPlaying = strudelState.isPlaying;
    final hasCode = _codeController.text.trim().isNotEmpty;
    final canInteract = hasCode || isPlaying;

    return Row(
      children: [
        // Visualizer (expanded)
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: CookbookColors.paper,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: CookbookColors.inkBrown.withValues(alpha: 0.2),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: isPlaying
                  ? _WaveformVisualizer()
                  : CustomPaint(
                      painter: _FlatLinePainter(),
                    ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Play/Pause button
        GestureDetector(
          onTap: canInteract ? () {
            if (isPlaying) {
              _webViewKey.currentState?.pause();
              ref.read(strudelProvider.notifier).setPlaying(false);
              MediaControlsService.setPlayingState(false);
              if (!_isDirty) {
                ref.read(idleTimerProvider.notifier).pause();
              }
            } else if (hasCode) {
              _webViewKey.currentState?.play();
              ref.read(strudelProvider.notifier).setPlaying(true);
              MediaControlsService.setPlayingState(true);
              if (!_isDirty) {
                ref.read(idleTimerProvider.notifier).resume();
              }
            }
          } : null,
          child: MouseRegion(
            cursor: canInteract ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: !canInteract
                    ? CookbookColors.paperDark.withValues(alpha: 0.5)
                    : isPlaying
                        ? CookbookColors.pencilGreen.withValues(alpha: 0.15)
                        : CookbookColors.paperDark,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: !canInteract
                      ? CookbookColors.textMuted.withValues(alpha: 0.3)
                      : isPlaying
                          ? CookbookColors.pencilGreen
                          : CookbookColors.inkBrown.withValues(alpha: 0.3),
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: !canInteract
                        ? CookbookColors.textMuted
                        : isPlaying
                            ? CookbookColors.pencilGreen
                            : CookbookColors.inkBrown,
                    size: 36,
                  ),
                  Text(
                    isPlaying ? 'Pause' : 'Play',
                    style: CookbookFonts.handwriting.copyWith(
                      fontSize: 14,
                      color: !canInteract
                          ? CookbookColors.textMuted
                          : isPlaying
                              ? CookbookColors.pencilGreen
                              : CookbookColors.inkBrown,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCodeDisplay(StrudelState strudelState) {
    // Sync controller with generated code (only when NOT dirty)
    if (!_isDirty && strudelState.code != _lastSavedCode && strudelState.code.isNotEmpty) {
      _lastSavedCode = strudelState.code;
      _codeController.text = strudelState.code;
      // Reset validation for AI-generated code
      _isValid = true;
      _validationError = null;
    }

    final bool canSave = _isDirty && _codeController.text.trim().isNotEmpty && _isValid;
    final bool showError = _isDirty && !_isValid;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      decoration: BoxDecoration(
        color: CookbookColors.paper,
        borderRadius: BorderRadius.circular(12),
        border: showError
            ? Border.all(color: CookbookColors.inkRed, width: 2)
            : null,
        boxShadow: [
          BoxShadow(
            color: showError
                ? CookbookColors.inkRed.withValues(alpha: 0.3)
                : CookbookColors.inkSmudge,
            blurRadius: showError ? 8 : 4,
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
                  showError ? '⚠ $_validationError' : '(edited)',
                  style: CookbookFonts.body.copyWith(
                    fontSize: 11,
                    color: showError ? CookbookColors.inkRed : CookbookColors.pencilOrange,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
              const Spacer(),
              // Cancel button (only when dirty)
              if (_isDirty) ...[
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: _discardChanges,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: CookbookColors.textMuted.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: CookbookColors.textMuted),
                      ),
                      child: Text(
                        'Cancel',
                        style: CookbookFonts.body.copyWith(
                          fontSize: 12,
                          color: CookbookColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Save button (only when dirty and not empty)
                MouseRegion(
                  cursor: canSave ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
                  child: GestureDetector(
                    onTap: canSave ? _saveCode : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: canSave
                            ? CookbookColors.pencilGreen.withValues(alpha: 0.15)
                            : CookbookColors.textMuted.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: canSave ? CookbookColors.pencilGreen : CookbookColors.textMuted,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.save,
                            size: 16,
                            color: canSave ? CookbookColors.pencilGreen : CookbookColors.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Save',
                            style: CookbookFonts.body.copyWith(
                              fontSize: 12,
                              color: canSave ? CookbookColors.pencilGreen : CookbookColors.textMuted,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: TextField(
              controller: _codeController,
              focusNode: _codeFocusNode,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              style: CookbookFonts.typewriter.copyWith(
                fontSize: 11,
                height: 1.5,
                color: CookbookColors.inkBlack.withValues(alpha: 0.8),
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
                hintText: 'Enter your Strudel code here...',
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

    return Padding(
      padding: const EdgeInsets.all(16),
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
