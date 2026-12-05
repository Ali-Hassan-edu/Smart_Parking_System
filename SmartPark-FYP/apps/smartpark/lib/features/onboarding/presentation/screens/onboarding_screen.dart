import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/onboarding/presentation/widgets/onboarding_scenes.dart';
import 'package:smartpark/shared/widgets/brand/smartpark_mark.dart';
import 'package:smartpark/shared/widgets/motion/motion_kit.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  var _page = 0;

  static const _pages = [
    (
      scene: OnboardingScene.city,
      tag: 'LIVE AVAILABILITY',
      title: 'Find parking before you arrive.',
      body: 'Discover parking facilities and explore available spaces in real time.',
      icon: Icons.travel_explore_rounded,
    ),
    (
      scene: OnboardingScene.lot,
      tag: 'RESERVED FOR YOU',
      title: 'Your space, reserved.',
      body: 'Choose your vehicle, select a parking space and receive your digital parking ticket.',
      icon: Icons.event_available_rounded,
    ),
    (
      scene: OnboardingScene.gate,
      tag: 'SCAN & GO',
      title: 'A smarter way to park.',
      body: 'Follow parking guidance, manage your session and pay using the SmartPark Demo Wallet.',
      icon: Icons.qr_code_scanner_rounded,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('smartpark.onboarding.complete', true);
    if (mounted) {
      context.go(RoutePaths.login);
    }
  }

  void _next() => _controller.nextPage(
    duration: const Duration(milliseconds: 420),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final last = _page == _pages.length - 1;
    final page = _pages[_page];
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF071C29),
        body: Stack(
          children: [
            Positioned.fill(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (index) => setState(() => _page = index),
                itemBuilder: (context, index) => _SceneLayer(
                  scene: _pages[index].scene,
                  active: index == _page,
                  reduceMotion: reduceMotion,
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
                child: Row(
                  children: [
                    const SmartParkMark(size: 34),
                    const SizedBox(width: 10),
                    const Text(
                      'SmartPark',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const Spacer(),
                    AnimatedOpacity(
                      opacity: last ? 0 : 1,
                      duration: const Duration(milliseconds: 200),
                      child: TextButton(
                        onPressed: last ? null : _finish,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.white.withValues(alpha: 0.14),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                        ),
                        child: const Text('Skip', style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                  boxShadow: [BoxShadow(color: Color(0x55000000), blurRadius: 30, offset: Offset(0, -6))],
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SlideSwitcher(
                          child: Column(
                            key: ValueKey(_page),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppColors.secondaryContainer.withValues(alpha: 0.45),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(page.icon, size: 15, color: AppColors.secondary),
                                    const SizedBox(width: 6),
                                    Text(
                                      page.tag,
                                      style: const TextStyle(
                                        color: AppColors.secondary,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.1,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                page.title,
                                style: const TextStyle(
                                  color: AppColors.onSurface,
                                  fontSize: 25,
                                  height: 1.15,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.6,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                page.body,
                                style: const TextStyle(
                                  color: AppColors.secondaryText,
                                  fontSize: 14.5,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          children: [
                            for (var index = 0; index < _pages.length; index++)
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 280),
                                curve: Curves.easeOutCubic,
                                width: index == _page ? 26 : 8,
                                height: 8,
                                margin: const EdgeInsets.only(right: 6),
                                decoration: BoxDecoration(
                                  color: index == _page ? AppColors.accent : AppColors.outlineVariant,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            const Spacer(),
                            if (_page > 0)
                              IconButton(
                                tooltip: 'Back',
                                onPressed: () => _controller.previousPage(
                                  duration: const Duration(milliseconds: 380),
                                  curve: Curves.easeOutCubic,
                                ),
                                style: IconButton.styleFrom(
                                  side: const BorderSide(color: AppColors.border),
                                ),
                                icon: const Icon(Icons.arrow_back_rounded),
                              ),
                            const SizedBox(width: 8),
                            PressableScale(
                              child: FilledButton.icon(
                                onPressed: last ? _finish : _next,
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(0, 50),
                                  padding: const EdgeInsets.symmetric(horizontal: 22),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                                iconAlignment: IconAlignment.end,
                                icon: Icon(last ? Icons.check_rounded : Icons.arrow_forward_rounded),
                                label: Text(
                                  last ? 'Get Started' : 'Next',
                                  style: const TextStyle(fontWeight: FontWeight.w800),
                                ),
                              ),
                            ),
                          ],
                        ),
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

/// Plays a scene's entrance each time its page becomes the current one.
class _SceneLayer extends StatefulWidget {
  const _SceneLayer({required this.scene, required this.active, required this.reduceMotion});

  final OnboardingScene scene;
  final bool active;
  final bool reduceMotion;

  @override
  State<_SceneLayer> createState() => _SceneLayerState();
}

class _SceneLayerState extends State<_SceneLayer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void initState() {
    super.initState();
    _play();
  }

  @override
  void didUpdateWidget(_SceneLayer old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _play();
  }

  void _play() {
    if (widget.reduceMotion) {
      _controller.value = 1;
    } else if (widget.active) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: OnboardingScenePainter(widget.scene, _controller.value),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}
