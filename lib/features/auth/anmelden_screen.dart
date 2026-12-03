import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../assets/app_assets.dart';
import '../../motion/app_pressable.dart';
import '../../motion/app_reveal.dart';
import '../../motion/app_status_button.dart';
import '../../providers/access_provider.dart';
import '../../theme/app_chrome.dart';
import '../../theme/app_colors.dart';
import '../../ui/schicht_shell.dart';

class AnmeldenScreen extends ConsumerStatefulWidget {
  const AnmeldenScreen({super.key, this.invitePrefill});

  final String? invitePrefill;

  @override
  ConsumerState<AnmeldenScreen> createState() => _AnmeldenScreenState();
}

class _AnmeldenScreenState extends ConsumerState<AnmeldenScreen> {
  late final TextEditingController _invite;
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool _redeemMode = true;
  String? _error;
  ActionStatus _status = ActionStatus.idle;

  @override
  void initState() {
    super.initState();
    final pre = widget.invitePrefill?.trim() ?? '';
    _invite = TextEditingController(text: pre.isEmpty ? '' : pre.toUpperCase());
    // Prefer Anmelden once an account already exists (invite was redeemed).
    final access = ref.read(accessProvider);
    final hasUsers = access.users.isNotEmpty;
    _redeemMode = pre.isNotEmpty || (!hasUsers && access.builtinDeveloperInviteActive);
  }

  @override
  void dispose() {
    _invite.dispose();
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() {
      _status = ActionStatus.loading;
      _error = null;
    });
    final notifier = ref.read(accessProvider.notifier);
    final err = _redeemMode
        ? notifier.redeemInvite(
            token: _invite.text,
            email: _email.text,
            password: _password.text,
            displayName: _name.text,
          )
        : notifier.signIn(_email.text, _password.text);
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _status = ActionStatus.idle;
        _error = err;
      });
      return;
    }
    setState(() => _status = ActionStatus.done);
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final access = ref.watch(accessProvider);
    final starterOpen = access.builtinDeveloperInviteActive &&
        !access.users.values.any((u) => u.isProtectedDeveloper);
    return ChromeScope(
      top: colors.background,
      bottom: colors.background,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            const Positioned.fill(
              child: ColoredBox(
                color: Color(0xFF020202),
                child: Opacity(opacity: 1, child: _GalaxyOnly()),
              ),
            ),
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 448),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 48),
                        AppReveal(
                          index: 0,
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: colors.primary.withAlpha(38),
                                  border: Border.all(
                                    color: colors.primary.withAlpha(130),
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                alignment: Alignment.center,
                                child: SvgPicture.asset(
                                  AppAssets.iconFactory,
                                  width: 24,
                                  height: 24,
                                  colorFilter: ColorFilter.mode(
                                    colors.primary,
                                    BlendMode.srcIn,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  'SchichtZeit',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        AppReveal(
                          index: 1,
                          child: Text(
                            'Zugang nur mit Einladung',
                            style: TextStyle(color: colors.muted),
                          ),
                        ),
                        const SizedBox(height: 20),
                        AppReveal(
                          index: 2,
                          child: SchichtSegmented(
                            options: const ['Einladung', 'Anmelden'],
                            value: _redeemMode ? 'Einladung' : 'Anmelden',
                            onChanged: (v) => setState(() {
                              _redeemMode = v == 'Einladung';
                              _error = null;
                            }),
                          ),
                        ),
                        const SizedBox(height: 16),
                        AppReveal(
                          index: 3,
                          child: SchichtPanel(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (_redeemMode) ...[
                                  Text(
                                    'Einladungscode',
                                    style: TextStyle(color: colors.muted),
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: _invite,
                                    textCapitalization:
                                        TextCapitalization.characters,
                                    decoration: const InputDecoration(
                                      hintText: 'z. B. SZ-ENTWICKLER',
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Dein Name',
                                    style: TextStyle(color: colors.muted),
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: _name,
                                    decoration: const InputDecoration(
                                      hintText: 'Vor- und Nachname',
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                Text(
                                  'E-Mail',
                                  style: TextStyle(color: colors.muted),
                                ),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _email,
                                  keyboardType: TextInputType.emailAddress,
                                  autofillHints: const [AutofillHints.email],
                                  decoration: const InputDecoration(
                                    hintText: 'name@firma.de',
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  _redeemMode
                                      ? 'Passwort festlegen'
                                      : 'Passwort',
                                  style: TextStyle(color: colors.muted),
                                ),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _password,
                                  obscureText: true,
                                  autofillHints: const [
                                    AutofillHints.password,
                                  ],
                                  decoration: const InputDecoration(
                                    hintText: 'Mindestens 8 Zeichen',
                                  ),
                                  onSubmitted: (_) => _submit(),
                                ),
                                if (_error != null) ...[
                                  const SizedBox(height: 12),
                                  Text(
                                    _error!,
                                    style: TextStyle(color: colors.danger),
                                  ),
                                ],
                                const SizedBox(height: 20),
                                AppStatusButton(
                                  status: _status,
                                  label: _redeemMode
                                      ? 'Einladung einlösen'
                                      : 'Anmelden',
                                  doneLabel: 'Willkommen',
                                  onPressed: _status == ActionStatus.idle
                                      ? _submit
                                      : () {},
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (starterOpen)
                          AppReveal(
                            index: 4,
                            child: SchichtPanel(
                              borderColor: colors.primary,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Einmal einlösen',
                                    style: TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Code $kDeveloperInvite (oder „SZ Entwicklung“) unter Einladung einlösen — nur einmal. Danach Tab Anmelden mit E-Mail und Passwort.',
                                    style: TextStyle(
                                      color: colors.muted,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  AppPressable(
                                    onTap: () {
                                      setState(() {
                                        _redeemMode = true;
                                        _invite.text = kDeveloperInvite;
                                      });
                                    },
                                    child: Text(
                                      'Code einfügen',
                                      style: TextStyle(
                                        color: colors.primaryText,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          AppReveal(
                            index: 4,
                            child: SchichtPanel(
                              child: Text(
                                'Entwickler-Zugang ist eingerichtet. Bitte Tab Anmelden mit deiner E-Mail und deinem Passwort nutzen.',
                                style: TextStyle(
                                  color: colors.muted,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: 32),
                      ],
                    ),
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

class _GalaxyOnly extends StatelessWidget {
  const _GalaxyOnly();

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      AppAssets.galaxy,
      fit: BoxFit.cover,
      alignment: Alignment.center,
      errorBuilder: (_, _, _) => const SizedBox.expand(),
    );
  }
}
