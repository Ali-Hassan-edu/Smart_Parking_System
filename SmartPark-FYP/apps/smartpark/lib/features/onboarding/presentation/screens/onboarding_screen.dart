import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/brand/smartpark_logo.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';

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
      title: 'Find parking before you arrive.',
      body: 'Discover parking facilities and explore available spaces in real time.',
      icon: Icons.local_parking_outlined,
    ),
    (
      title: 'Your space, reserved.',
      body: 'Choose your vehicle, select a parking space and receive your digital parking ticket.',
      icon: Icons.qr_code_2,
    ),
    (
      title: 'A smarter way to park.',
      body: 'Follow parking guidance, manage your session and pay using the SmartPark Demo Wallet.',
      icon: Icons.receipt_long_outlined,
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

  @override
  Widget build(BuildContext context) {
    final last = _page == _pages.length - 1;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Row(
                children: [
                  const SmartParkLogo(compact: true),
                  const Spacer(),
                  TextButton(onPressed: _finish, child: const Text('Skip')),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _pages.length,
                  onPageChanged: (index) => setState(() => _page = index),
                  itemBuilder: (context, index) {
                    final page = _pages[index];
                    return LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(minHeight: constraints.maxHeight),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 120,
                                  height: 120,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(28),
                                  ),
                                  child: Icon(page.icon, size: 56, color: AppColors.secondaryContainer),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  page.title,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppColors.onSurface),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(page.body, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.secondaryText)),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var index = 0; index < _pages.length; index++)
                    Container(
                      width: index == _page ? 22 : 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: index == _page ? AppColors.secondary : AppColors.outlineVariant,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  if (_page > 0)
                    TextButton(
                      onPressed: () => _controller.previousPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut),
                      child: const Text('Back'),
                    ),
                  const Spacer(),
                  SizedBox(
                    width: 160,
                    child: PrimaryButton(
                      label: last ? 'Get Started' : 'Next',
                      onPressed: last
                          ? _finish
                          : () => _controller.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
