import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smartpark/core/routing/auth_guard.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';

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
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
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
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final reveal = Curves.easeOutCubic.transform(_controller.value);
            return Stack(
              alignment: Alignment.center,
              children: [
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Transform.scale(
                          scale: 0.92 + (0.08 * reveal),
                          child: Container(
                            width: 96,
                            height: 96,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.primaryContainer,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: AppColors.accent, width: 2),
                            ),
                            child: const Text(
                              'P',
                              style: TextStyle(
                                color: AppColors.secondaryContainer,
                                fontSize: 48,
                                fontWeight: FontWeight.w700,
                                height: 1,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Opacity(
                          opacity: ((reveal - 0.35) / 0.4).clamp(0, 1),
                          child: const Text(
                            'SmartPark',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Opacity(
                          opacity: ((reveal - 0.6) / 0.3).clamp(0, 1),
                          child: const Text(
                            'Intelligent Parking Management',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.secondaryContainer, fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 28,
                  child: _failed
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _failure ?? 'Startup failed.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(onPressed: _retry, child: const Text('Retry')),
                            ),
                            TextButton(
                              onPressed: () => context.go(RoutePaths.login),
                              child: const Text('Continue to sign in'),
                            ),
                          ],
                        )
                      : const Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.secondaryContainer,
                            ),
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
      ),
    );
  }
}

