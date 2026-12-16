import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';

import '../../assets/app_assets.dart';
import '../../motion/app_motion.dart';
import '../../motion/app_pressable.dart';
import '../../motion/app_reveal.dart';
import '../../providers/access_provider.dart';
import '../../providers/tour_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_chrome.dart';
import '../../ui/schicht_shell.dart';

class _TourStep {
  const _TourStep({
    required this.title,
    required this.body,
    required this.speak,
    required this.icon,
    required this.accent,
  });

  final String title;
  final String body;
  final String speak;
  final IconData icon;
  final Color accent;
}

const _steps = <_TourStep>[
  _TourStep(
    title: 'Willkommen bei SchichtZeit',
    body:
        'Kurz erklärt: So stempelst du Zeit, siehst deinen Plan und meldest Störungen oder Krank.',
    speak:
        'Willkommen bei SchichtZeit. Ich zeige dir kurz, wie du Zeit stempelst, deinen Schichtplan findest und Störungen oder Krank meldest.',
    icon: Icons.waving_hand_outlined,
    accent: Color(0xFF2582F5),
  ),
  _TourStep(
    title: 'Zeiterfassung',
    body:
        'Auf der Startseite startest du die Arbeit. Unter Zeiterfassung siehst du Laufzeit, Zuschläge und kannst stempeln.',
    speak:
        'Zeiterfassung: Auf der Startseite tippst du auf Arbeit beginnen. Unter Zeiterfassung siehst du deine Laufzeit und Zuschläge.',
    icon: Icons.timer_outlined,
    accent: Color(0xFF2582F5),
  ),
  _TourStep(
    title: 'Schichtplan',
    body:
        'Im Schichtplan erkennst du Früh, Spät, Nacht, Frei, Urlaub und Krank — auch in der Monatsansicht.',
    speak:
        'Im Schichtplan siehst du deine Schichten. Farben zeigen Früh, Spät, Nacht, Frei, Urlaub und Krank. Die Leitung kann Schichten vergeben.',
    icon: Icons.calendar_month_outlined,
    accent: Color(0xFF61DB69),
  ),
  _TourStep(
    title: 'Störungsmeldung',
    body:
        'Maschine wählen, Priorität setzen, kurz beschreiben — fertig. Die Leitung sieht offene Störungen.',
    speak:
        'Störungsmeldung: Wähle die Maschine, setze die Priorität und beschreibe kurz das Problem. Die Leitung sieht alle offenen Störungen.',
    icon: Icons.warning_amber_outlined,
    accent: Color(0xFFDE4350),
  ),
  _TourStep(
    title: 'Krank und Urlaub',
    body:
        'Krankmeldung mit Zeitraum und optionalem Attest. Urlaub beantragen — die Leitung gibt frei.',
    speak:
        'Unter Krankmeldung trägst du den Zeitraum ein und kannst ein Attest hochladen. Urlaub beantragst du ebenso. Die Leitung gibt Anträge frei.',
    icon: Icons.medical_services_outlined,
    accent: Color(0xFFDE4350),
  ),
  _TourStep(
    title: 'Fertig — los geht’s',
    body:
        'Die Tour kannst du später unter Einstellungen noch einmal starten. Viel Erfolg in der Schicht.',
    speak:
        'Fertig. Du landest jetzt auf der Startseite. Die Tour findest du später auch unter Einstellungen. Viel Erfolg in der Schicht.',
    icon: Icons.check_circle_outline,
    accent: Color(0xFF61DB69),
  ),
];

class ErklaerTourScreen extends ConsumerStatefulWidget {
  const ErklaerTourScreen({super.key});

  @override
  ConsumerState<ErklaerTourScreen> createState() => _ErklaerTourScreenState();
}

class _ErklaerTourScreenState extends ConsumerState<ErklaerTourScreen> {
  final _page = PageController();
  final _tts = FlutterTts();
  int _index = 0;
  bool _speaking = false;
  bool _muted = false;
  bool _ttsReady = false;

  @override
  void initState() {
    super.initState();
    _prepareTts();
  }

  Future<void> _prepareTts() async {
    try {
      await _tts.setLanguage('de-DE');
      await _tts.setSpeechRate(0.48);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      _tts.setCompletionHandler(() {
        if (mounted) setState(() => _speaking = false);
      });
      _tts.setCancelHandler(() {
        if (mounted) setState(() => _speaking = false);
      });
      _tts.setErrorHandler((_) {
        if (mounted) setState(() => _speaking = false);
      });
      if (!mounted) return;
      setState(() => _ttsReady = true);
      await _speakCurrent();
    } catch (_) {
      if (mounted) setState(() => _ttsReady = false);
    }
  }

  Future<void> _stopSpeak() async {
    try {
      await _tts.stop();
    } catch (_) {}
    if (mounted) setState(() => _speaking = false);
  }

  Future<void> _speakCurrent() async {
    if (_muted || !_ttsReady) return;
    final text = _steps[_index].speak;
    setState(() => _speaking = true);
    try {
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {
      if (mounted) setState(() => _speaking = false);
    }
  }

  Future<void> _goHome({required bool markDone}) async {
    // TTS darf den Wechsel zur Startseite nicht blockieren.
    // ignore: unawaited_futures
    _stopSpeak();
    final email = ref.read(accessAccountProvider)?.email;
    if (markDone) {
      if (email != null) {
        await ref.read(tourProvider.notifier).markDone(email);
      } else {
        await ref.read(tourProvider.notifier).markDone('local');
      }
    }
    if (!mounted) return;
    context.go('/');
  }

  Future<void> _next() async {
    if (_index >= _steps.length - 1) {
      await _goHome(markDone: true);
      return;
    }
    await _stopSpeak();
    await _page.nextPage(
      duration: AppMotion.md,
      curve: AppMotion.enter,
    );
  }

  Future<void> _prev() async {
    if (_index <= 0) return;
    await _stopSpeak();
    await _page.previousPage(
      duration: AppMotion.md,
      curve: AppMotion.enter,
    );
  }

  @override
  void dispose() {
    _page.dispose();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final last = _index == _steps.length - 1;

    return ChromeScope(
      top: colors.background,
      bottom: colors.background,
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      'Erklär-Tour',
                      style: TextStyle(
                        color: colors.ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    const Spacer(),
                    AppPressable(
                      onTap: () async {
                        final next = !_muted;
                        setState(() => _muted = next);
                        if (next) {
                          await _stopSpeak();
                        } else {
                          await _speakCurrent();
                        }
                      },
                      child: Icon(
                        _muted ? Icons.volume_off_outlined : Icons.volume_up_outlined,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () => _goHome(markDone: true),
                      child: const Text('Überspringen'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (var i = 0; i < _steps.length; i++)
                      Expanded(
                        child: Container(
                          height: 4,
                          margin: EdgeInsets.only(
                            right: i == _steps.length - 1 ? 0 : 4,
                          ),
                          decoration: BoxDecoration(
                            color: i <= _index
                                ? colors.primary
                                : colors.line,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: PageView.builder(
                    controller: _page,
                    itemCount: _steps.length,
                    onPageChanged: (i) async {
                      setState(() => _index = i);
                      await _speakCurrent();
                    },
                    itemBuilder: (context, i) {
                      final s = _steps[i];
                      return AppReveal(
                        index: 0,
                        child: SchichtPanel(
                          borderColor: s.accent.withAlpha(100),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: SizedBox(
                                  height: 140,
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.asset(
                                        AppAssets.kbaPress,
                                        fit: BoxFit.cover,
                                        alignment: const Alignment(0, -0.2),
                                        errorBuilder: (_, _, _) => ColoredBox(
                                          color: colors.surface,
                                        ),
                                      ),
                                      ColoredBox(
                                        color: Colors.black.withAlpha(110),
                                      ),
                                      Center(
                                        child: Container(
                                          width: 64,
                                          height: 64,
                                          decoration: BoxDecoration(
                                            color: s.accent.withAlpha(220),
                                            borderRadius:
                                                BorderRadius.circular(18),
                                          ),
                                          child: Icon(
                                            s.icon,
                                            color: Colors.white,
                                            size: 32,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),
                              Text(
                                s.title,
                                style: TextStyle(
                                  color: colors.ink,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 22,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                s.body,
                                style: TextStyle(
                                  color: colors.muted,
                                  fontSize: 15,
                                  height: 1.4,
                                ),
                              ),
                              const Spacer(),
                              Row(
                                children: [
                                  Icon(
                                    _speaking && !_muted
                                        ? Icons.record_voice_over_outlined
                                        : Icons.graphic_eq,
                                    size: 18,
                                    color: _speaking && !_muted
                                        ? colors.primary
                                        : colors.muted,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _muted
                                          ? 'Ton aus — Text lesen'
                                          : _speaking
                                              ? 'Erklärung wird vorgelesen…'
                                              : _ttsReady
                                                  ? 'Ton bereit — tippe erneut auf Lautsprecher'
                                                  : 'Ton auf diesem Gerät nicht verfügbar',
                                      style: TextStyle(
                                        color: colors.muted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  if (!_muted)
                                    TextButton(
                                      onPressed: _speakCurrent,
                                      child: const Text('Nochmal'),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    if (_index > 0)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _prev,
                          child: const Text('Zurück'),
                        ),
                      ),
                    if (_index > 0) const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: _next,
                        child: Text(last ? 'Zur Startseite' : 'Weiter'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Schritt ${_index + 1} von ${_steps.length}',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
