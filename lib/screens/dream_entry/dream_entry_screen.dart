import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_app/modules/dreams/providers/dream_provider.dart';
import 'package:flutter_app/router/app_router.dart';
import 'package:flutter_app/utils/res/app_colors.dart';
import 'package:flutter_app/utils/res/app_strings.dart';
import 'package:flutter_app/widgets/lumen_app_bar.dart';
import 'package:flutter_app/widgets/lumen_button.dart';
import 'package:flutter_app/widgets/lumen_card.dart';
import 'package:flutter_app/widgets/lumen_chip.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

class DreamEntryScreen extends StatefulWidget {
  const DreamEntryScreen({super.key});

  @override
  State<DreamEntryScreen> createState() => _DreamEntryScreenState();
}

class _DreamEntryScreenState extends State<DreamEntryScreen>
    with SingleTickerProviderStateMixin {
  bool _recording = false;
  int _seconds = 0;
  Timer? _timer;
  late final AnimationController _pulse;
  final _transcriptCtrl = TextEditingController();

  final _speech = SpeechToText();
  bool _speechAvailable = false;
  String _baseTranscript = '';

  final Set<int> _typeTags = {1, 3}; // Recurring, Vivid pre-selected
  final Set<int> _emotionTags = {0}; // Peaceful pre-selected

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulse.dispose();
    _speech.cancel();
    _transcriptCtrl.dispose();
    super.dispose();
  }

  Future<void> _initSpeech() async {
    try {
      _speechAvailable = await _speech.initialize(
        onStatus: _onSpeechStatus,
        onError: (e) {
          debugPrint('[STT] error: ${e.errorMsg} permanent=${e.permanent}');
          if (!mounted) return;
          _showSnack('Speech error: ${e.errorMsg}');
          if (_recording) _stopRecording();
        },
        debugLogging: true,
      );
      debugPrint('[STT] initialize -> available=$_speechAvailable');
    } catch (e) {
      debugPrint('[STT] initialize threw: $e');
      _speechAvailable = false;
    }
  }

  void _onSpeechStatus(String status) {
    debugPrint('[STT] status: $status');
    if (!mounted) return;
    // Auto-stop on silence: native engine reports 'notListening' / 'done'.
    if (_recording && (status == 'notListening' || status == 'done')) {
      _stopRecording();
    }
  }

  Future<void> _toggleRecord() async {
    if (_recording) {
      await _stopRecording();
    } else {
      await _startRecording();
    }
  }

  Future<void> _startRecording() async {
    if (!_speechAvailable) {
      await _initSpeech();
      if (!_speechAvailable) {
        if (!mounted) return;
        _showSnack('Microphone or speech recognition is unavailable.');
        return;
      }
    }

    final existing = _transcriptCtrl.text;
    _baseTranscript =
        existing.isEmpty || existing.endsWith(' ') ? existing : '$existing ';

    try {
      await _speech.listen(
        onResult: _onSpeechResult,
        listenFor: const Duration(minutes: 5),
        pauseFor: const Duration(seconds: 30),
        listenOptions: SpeechListenOptions(
          partialResults: true,
          listenMode: ListenMode.dictation,
          cancelOnError: true,
        ),
      );
    } catch (_) {
      _showSnack('Could not start recording.');
      return;
    }

    setState(() {
      _recording = true;
      _seconds = 0;
    });
    _pulse.repeat(reverse: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _seconds++);
    });
  }

  Future<void> _stopRecording() async {
    await _speech.stop();
    _timer?.cancel();
    _pulse.stop();
    if (!mounted) return;
    setState(() => _recording = false);
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    debugPrint(
        '[STT] result final=${result.finalResult} words="${result.recognizedWords}"');
    final combined = _baseTranscript + result.recognizedWords;
    _transcriptCtrl.value = TextEditingValue(
      text: combined,
      selection: TextSelection.collapsed(offset: combined.length),
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AppColors.bgCard,
          behavior: SnackBarBehavior.floating,
          content: Text(
            message,
            style: const TextStyle(color: AppColors.textPrimary),
          ),
        ),
      );
  }

  String _timerLabel() {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _interpret(DreamProvider dreams) async {
    FocusScope.of(context).unfocus();
    final content = _transcriptCtrl.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            backgroundColor: AppColors.bgCard,
            behavior: SnackBarBehavior.floating,
            content: Text(
              'Add a few words about your dream first.',
              style: TextStyle(color: AppColors.textPrimary),
            ),
          ),
        );
      return;
    }

    final typeTags = _typeTags
        .map((i) => AppStrings.entryTypeTags[i])
        .toList();
    final emotionTags = _emotionTags
        .map((i) => AppStrings.entryEmotionTags[i])
        .toList();

    final created = await dreams.create(
      content: content,
      typeTags: typeTags,
      emotionTags: emotionTags,
    );

    if (!mounted) return;
    if (created != null) {
      context.pushReplacement('${AppRoutes.dreamInterpretation}/${created.id}');
    } else if (dreams.errorMessage != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.bgCard,
            behavior: SnackBarBehavior.floating,
            content: Text(
              dreams.errorMessage!,
              style: const TextStyle(color: AppColors.textPrimary),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DreamProvider(),
      child: Consumer<DreamProvider>(
        builder: (context, dreams, _) => Scaffold(
          backgroundColor: AppColors.bgDeep,
          body: SafeArea(
            child: Column(
              children: [
                LumenAppBar(
                  showBack: true,
                  titleWidget: Text(
                    'New dream',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    children: [
                      const SizedBox(height: 16),
                      Center(child: _micRing()),
                      const SizedBox(height: 18),
                      Center(
                        child: Text(
                          _timerLabel(),
                          style: Theme.of(context)
                              .textTheme
                              .displayMedium
                              ?.copyWith(
                                fontSize: 36,
                                color: AppColors.textPrimary,
                              ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Center(
                        child: Text(
                          _recording
                              ? AppStrings.entryRecording
                              : 'Tap the mic, or type below',
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(
                                color: _recording
                                    ? AppColors.accentPurple
                                    : AppColors.textTertiary,
                              ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      LumenCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'TRANSCRIPT',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _transcriptCtrl,
                              maxLines: null,
                              minLines: 4,
                              keyboardType: TextInputType.multiline,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                    color: AppColors.textPrimary,
                                    fontSize: 15,
                                    height: 1.55,
                                  ),
                              decoration: InputDecoration(
                                isCollapsed: true,
                                border: InputBorder.none,
                                hintText: AppStrings.entryTranscriptHint,
                                hintStyle: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      color: AppColors.textTertiary,
                                      fontSize: 15,
                                      height: 1.55,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: List.generate(
                          AppStrings.entryTypeTags.length,
                          (i) => LumenChip(
                            label: AppStrings.entryTypeTags[i],
                            selected: _typeTags.contains(i),
                            tone: LumenChipTone.purple,
                            onTap: () => setState(() {
                              _typeTags.contains(i)
                                  ? _typeTags.remove(i)
                                  : _typeTags.add(i);
                            }),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: List.generate(
                          AppStrings.entryEmotionTags.length,
                          (i) => LumenChip(
                            label: AppStrings.entryEmotionTags[i],
                            selected: _emotionTags.contains(i),
                            tone: LumenChipTone.gold,
                            onTap: () => setState(() {
                              _emotionTags.contains(i)
                                  ? _emotionTags.remove(i)
                                  : _emotionTags.add(i);
                            }),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                  child: LumenButton(
                    label: AppStrings.entryInterpret,
                    leadingIcon: Icons.auto_awesome,
                    isLoading: dreams.isCreating,
                    onPressed: () => _interpret(dreams),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _micRing() {
    return GestureDetector(
      onTap: _toggleRecord,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (_, __) {
          final scale = 1 + (_recording ? _pulse.value * 0.08 : 0.0);
          return Transform.scale(
            scale: scale,
            child: Container(
              width: 128,
              height: 128,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.accentPurple.withValues(
                      alpha: 0.35 + (_recording ? _pulse.value * 0.25 : 0)),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentPurple.withValues(
                        alpha: 0.25 + (_recording ? _pulse.value * 0.25 : 0)),
                    blurRadius: 40,
                    spreadRadius: 6,
                  ),
                ],
              ),
              child: Container(
                width: 96,
                height: 96,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.avatarGradient,
                ),
                child: Icon(
                  _recording ? Icons.stop : Icons.mic,
                  color: AppColors.bgDeep,
                  size: 32,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
