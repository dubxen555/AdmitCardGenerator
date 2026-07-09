import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../utils/app_routes.dart';
import '../utils/constants.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _panelFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _subtitleFade;
  late final Animation<double> _versionFade;

  Timer? _timer;
  String _versionLabel = 'Version';

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    );
    _panelFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic),
    );
    _titleSlide = Tween<Offset>(begin: const Offset(0, 0.24), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.15, 0.7, curve: Curves.easeOutCubic),
          ),
        );
    _subtitleFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.35, 0.82, curve: Curves.easeOut),
    );
    _versionFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.55, 1, curve: Curves.easeOut),
    );

    _controller.forward();
    _loadVersion();
    _timer = Timer(const Duration(milliseconds: 3200), _goNext);
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() {
      _versionLabel = 'Version ${info.version}+${info.buildNumber}';
    });
  }

  void _goNext() {
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF7FBFF), Color(0xFFEAF2FB), Color(0xFFDCE9F7)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -120,
              right: -80,
              child: _GlowOrb(
                size: 280,
                colors: const [Color(0x662E8B99), Color(0x001C4E80)],
              ),
            ),
            Positioned(
              left: -110,
              bottom: -110,
              child: _GlowOrb(
                size: 320,
                colors: const [Color(0x55F0B56B), Color(0x001C4E80)],
              ),
            ),
            SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 24,
                  ),
                  child: FadeTransition(
                    opacity: _panelFade,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 28,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(36),
                          border: Border.all(color: const Color(0xFFDCE6F1)),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFF102A43,
                              ).withValues(alpha: 0.08),
                              blurRadius: 40,
                              offset: const Offset(0, 18),
                            ),
                          ],
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final compact = constraints.maxWidth < 720;
                            Widget buildCopy({required bool centered}) {
                              return Padding(
                                padding: EdgeInsets.only(
                                  left: centered ? 0 : 10,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: centered
                                      ? CrossAxisAlignment.center
                                      : CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xFF1C4E80,
                                        ).withValues(alpha: 0.08),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        'Professional Admit Card Workspace',
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                              color: const Color(0xFF1C4E80),
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: 0.4,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    SlideTransition(
                                      position: _titleSlide,
                                      child: Text(
                                        AppConstants.appName,
                                        textAlign: centered
                                            ? TextAlign.center
                                            : TextAlign.left,
                                        style: theme.textTheme.displaySmall
                                            ?.copyWith(
                                              color: const Color(0xFF102A43),
                                              fontWeight: FontWeight.w900,
                                              height: 0.96,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    FadeTransition(
                                      opacity: _subtitleFade,
                                      child: Text(
                                        'Design, verify, and generate polished admit cards with a calmer workflow and sharper print output.',
                                        textAlign: centered
                                            ? TextAlign.center
                                            : TextAlign.left,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                              color: const Color(0xFF5B7087),
                                              height: 1.45,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    FadeTransition(
                                      opacity: _versionFade,
                                      child: Wrap(
                                        spacing: 12,
                                        runSpacing: 12,
                                        alignment: centered
                                            ? WrapAlignment.center
                                            : WrapAlignment.start,
                                        children: [
                                          _InfoPill(
                                            icon: Icons.verified_outlined,
                                            label: _versionLabel,
                                          ),
                                          const _InfoPill(
                                            icon: Icons.auto_awesome_rounded,
                                            label: 'Desktop Edition',
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 28),
                                    FadeTransition(
                                      opacity: _versionFade,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment: centered
                                            ? MainAxisAlignment.center
                                            : MainAxisAlignment.start,
                                        children: [
                                          const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.4,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Text(
                                            'Preparing workspace...',
                                            style: theme.textTheme.bodyLarge
                                                ?.copyWith(
                                                  color: const Color(
                                                    0xFF1C4E80,
                                                  ),
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            if (compact) {
                              final compactLottieHeight =
                                  constraints.maxHeight.clamp(140.0, 220.0) *
                                  0.38;
                              return SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      height: compactLottieHeight,
                                      child: Lottie.asset(
                                        'assets/splash.json',
                                        fit: BoxFit.contain,
                                        repeat: true,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    buildCopy(centered: true),
                                  ],
                                ),
                              );
                            }

                            return Row(
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 10),
                                    child: AspectRatio(
                                      aspectRatio: 1,
                                      child: Lottie.asset(
                                        'assets/splash.json',
                                        fit: BoxFit.contain,
                                        repeat: true,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(child: buildCopy(centered: false)),
                              ],
                            );
                          },
                        ),
                      ),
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

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.colors});

  final double size;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: colors),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFD8E3EE)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF1C4E80)),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: const Color(0xFF102A43),
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
