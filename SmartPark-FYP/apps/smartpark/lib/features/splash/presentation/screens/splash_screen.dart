import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smartpark/core/routing/auth_guard.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/shared/widgets/art/vehicle_art.dart';
import 'package:smartpark/shared/widgets/brand/smartpark_mark.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  static const _onboardingKey = 'smartpark.onboarding.complete';
  late final AnimationController _controller;
  Timer? _timeout;
  var _left = false;
  var _failed = false;
  String? _failure;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      // The web portal is for staff: no branded splash, just wait for the session.
      if (kIsWeb) {
        _controller.value = 1;
        _tryLeave();
        return;
      }
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = 1;
        Future<void>.delayed(const Duration(milliseconds: 600), _tryLeave);
        return;
      }
      _controller.forward();
    });
    _timeout = Timer(const Duration(seconds: 12), () {
      if (!mounted || _left) {
        return;
      }
      final auth = ref.read(authSessionControllerProvider);
      if (auth.isLoading) {
        setState(() {
          _failed = true;
          _failure = 'Startup is taking longer than expected. Check the connection and try again.';
        });
      }
    });
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _tryLeave();
      }
    });
  }

  @override
  void dispose() {
    _timeout?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _tryLeave() async {
    if (!mounted || _left || _failed || _controller.value < 1) {
      return;
    }
    final auth = ref.read(authSessionControllerProvider);
    if (auth.isLoading) {
      return;
    }
    _left = true;
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) {
      return;
    }
    if (auth.signedIn) {
      context.go(returnPathFrom(GoRouterState.of(context).uri) ?? AuthGuard.homeFor(auth.session?.role));
      return;
    }
    if (kIsWeb) {
      context.go(RoutePaths.adminLogin);
      return;
    }
    final seen = preferences.getBool(_onboardingKey) ?? false;
    context.go(seen ? RoutePaths.login : RoutePaths.onboarding);
  }

  Future<void> _retry() async {
    setState(() {
      _failed = false;
      _failure = null;
      _left = false;
    });
    await ref.read(authSessionControllerProvider.notifier).restore();
    if (mounted) {
      await _tryLeave();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authSessionControllerProvider, (previous, next) {
      if (!next.isLoading) {
        _tryLeave();
      }
    });
    if (kIsWeb) {
      return Scaffold(
        backgroundColor: AppColors.primary,
        body: Center(
          child: _failed
              ? _FailurePanel(message: _failure, onRetry: _retry)
              : const SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.secondaryContainer),
                ),
        ),
      );
    }
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.primary,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value;
            double seg(double from, double to) => ((t - from) / (to - from)).clamp(0.0, 1.0);
            final titleIn = seg(0.42, 0.72);
            final taglineIn = Curves.easeOut.transform(seg(0.62, 0.85));
            return Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(
                  child: RepaintBoundary(child: CustomPaint(painter: _SplashBackdropPainter(t))),
                ),
                SafeArea(
                  child: Column(
                    children: [
                      const Spacer(flex: 5),
                      SizedBox.square(
                        dimension: 220,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            for (var i = 0; i < 2; i++)
                              _Ripple(progress: seg(0.3 + i * 0.18, 0.85 + i * 0.15)),
                            Container(
                              width: 132,
                              height: 132,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(32),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF14C8B0).withValues(alpha: 0.35 * seg(0.1, 0.5)),
                                    blurRadius: 40,
                                    spreadRadius: 4,
                                  ),
                                ],
                              ),
                              child: Transform.scale(
                                scale: Curves.easeOutBack.transform(seg(0, 0.3)),
                                child: CustomPaint(
                                  painter: SmartParkMarkPainter(progress: seg(0.08, 0.7)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      _StaggeredTitle(text: 'SmartPark', progress: titleIn),
                      const SizedBox(height: 10),
                      Opacity(
                        opacity: taglineIn,
                        child: Transform.translate(
                          offset: Offset(0, 10 * (1 - taglineIn)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(width: 18, height: 1.5, color: AppColors.secondaryContainer),
                              const SizedBox(width: 10),
                              const Text(
                                'INTELLIGENT PARKING MANAGEMENT',
                                style: TextStyle(
                                  color: AppColors.secondaryContainer,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 2.2,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(width: 18, height: 1.5, color: AppColors.secondaryContainer),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(flex: 6),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(40, 0, 40, 28),
                        child: _failed
                            ? _FailurePanel(message: _failure, onRetry: _retry)
                            : Opacity(
                                opacity: seg(0.2, 0.4),
                                child: Column(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: SizedBox(
                                        height: 4,
                                        width: 160,
                                        child: LinearProgressIndicator(
                                          value: Curves.easeInOut.transform(t),
                                          backgroundColor: Colors.white.withValues(alpha: 0.12),
                                          color: AppColors.secondaryContainer,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      t < 0.5 ? 'Connecting to live bays…' : 'Getting your spaces ready…',
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.6),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FailurePanel extends StatelessWidget {
  const _FailurePanel({required this.message, required this.onRetry});

  final String? message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message ?? 'Startup failed.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ),
          TextButton(
            onPressed: () => context.go(kIsWeb ? RoutePaths.adminLogin : RoutePaths.login),
            child: const Text('Continue to sign in'),
          ),
        ],
      ),
    );
  }
}

class _Ripple extends StatelessWidget {
  const _Ripple({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    if (progress <= 0 || progress >= 1) return const SizedBox.shrink();
    final eased = Curves.easeOut.transform(progress);
    return Container(
      width: 132 + 88 * eased,
      height: 132 + 88 * eased,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32 + 30 * eased),
        border: Border.all(
          color: AppColors.secondaryContainer.withValues(alpha: 0.5 * (1 - eased)),
          width: 2,
        ),
      ),
    );
  }
}

class _StaggeredTitle extends StatelessWidget {
  const _StaggeredTitle({required this.text, required this.progress});

  final String text;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final letters = text.characters.toList();
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < letters.length; i++)
            Builder(
              builder: (context) {
                final start = i / (letters.length + 3);
                final local = ((progress - start) / (1 - start) * 2.2).clamp(0.0, 1.0);
                final eased = Curves.easeOutCubic.transform(local);
                return Opacity(
                  opacity: eased,
                  child: Transform.translate(
                    offset: Offset(0, 16 * (1 - eased)),
                    child: Text(
                      letters[i],
                      style: TextStyle(
                        color: i < 5 ? Colors.white : AppColors.secondaryContainer,
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.8,
                        height: 1.1,
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

/// Night-time garage floor in perspective with a car driving past.
class _SplashBackdropPainter extends CustomPainter {
  _SplashBackdropPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.25),
          radius: 1.1,
          colors: const [Color(0xFF0E4A55), Color(0xFF062433), Color(0xFF021625)],
          stops: const [0, 0.45, 1],
        ).createShader(Offset.zero & size),
    );

    // Perspective floor with bay lines moving toward the viewer.
    final horizon = h * 0.66;
    final vanish = Offset(w / 2, horizon - h * 0.12);
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(0, horizon, w, h));
    canvas.drawRect(
      Rect.fromLTRB(0, horizon, w, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [const Color(0xFF021625).withValues(alpha: 0), const Color(0xFF041A27)],
        ).createShader(Rect.fromLTRB(0, horizon, w, h)),
    );
    final lineFade = ((t - 0.05) / 0.3).clamp(0.0, 1.0);
    final radial = Paint()
      ..color = const Color(0xFF9EEBD7).withValues(alpha: 0.16 * lineFade)
      ..strokeWidth = 1.2;
    for (var i = -8; i <= 8; i++) {
      canvas.drawLine(vanish, Offset(w / 2 + i * w * 0.24, h), radial);
    }
    const rows = 7;
    for (var j = 0; j < rows; j++) {
      final k = ((j + t * 1.6) % rows) / rows;
      final y = horizon + (h - horizon) * k * k;
      canvas.drawLine(
        Offset(0, y),
        Offset(w, y),
        Paint()
          ..color = const Color(0xFF9EEBD7).withValues(alpha: 0.2 * k * lineFade)
          ..strokeWidth = 1 + k,
      );
    }
    canvas.restore();

    // Car driving across in front of the floor.
    final drive = ((t - 0.15) / 0.85).clamp(0.0, 1.0);
    if (drive > 0 && drive < 1) {
      final carW = math.min(w * 0.36, 170.0);
      final x = lerpDouble(-carW * 1.8, w + carW, Curves.easeInOutSine.transform(drive))!;
      final y = h * 0.84;
      VehicleArt.side(
        canvas,
        Rect.fromLTWH(x, y - carW * 0.4, carW, carW * 0.4),
        body: const Color(0xFF14A38B),
        headlights: true,
        wheelTurn: drive * 30,
      );
    }

    // Light sweep across the screen.
    final sweep = ((t - 0.5) / 0.4).clamp(0.0, 1.0);
    if (sweep > 0 && sweep < 1) {
      final cx = lerpDouble(-w * 0.5, w * 1.5, sweep)!;
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Colors.white.withValues(alpha: 0),
              Colors.white.withValues(alpha: 0.05),
              Colors.white.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromLTWH(cx - w * 0.3, 0, w * 0.6, h)),
      );
    }
  }

  @override
  bool shouldRepaint(_SplashBackdropPainter old) => old.t != t;
}
