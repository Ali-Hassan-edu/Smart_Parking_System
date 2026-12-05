import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/shared/widgets/brand/smartpark_logo.dart';
import 'package:smartpark/shared/widgets/motion/motion_kit.dart';
import 'package:smartpark/shared/widgets/motion/screen_entrance.dart';

class AuthWorkspace extends StatelessWidget {
  const AuthWorkspace({
    required this.title,
    required this.description,
    required this.eyebrow,
    required this.icon,
    required this.formKey,
    required this.fields,
    this.brandTitle,
    this.brandDescription,
    super.key,
  });

  final String title;
  final String description;
  final String eyebrow;
  final IconData icon;
  final GlobalKey<FormState> formKey;
  final List<Widget> fields;
  final String? brandTitle;
  final String? brandDescription;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _Backdrop(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 820;
                final inset = wide ? 32.0 : 16.0;
                final brand = _BrandPanel(
                  icon: icon,
                  eyebrow: eyebrow,
                  wide: wide,
                  title: brandTitle,
                  description: brandDescription,
                );
                final form = Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.97),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x55000000),
                        blurRadius: 40,
                        offset: Offset(0, 18),
                      ),
                    ],
                  ),
                  padding: EdgeInsets.all(wide ? 32 : 22),
                  child: AutofillGroup(
                    child: Form(
                      key: formKey,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      AppColors.primary,
                                      AppColors.accent,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  icon,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  title,
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.6,
                                        color: AppColors.primary,
                                      ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            description,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 22),
                          for (final (index, field) in fields.indexed)
                            StaggeredEntrance(
                              index: index + 2,
                              step: const Duration(milliseconds: 40),
                              child: field,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.all(inset),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (constraints.maxHeight - 2 * inset).clamp(
                        0,
                        double.infinity,
                      ),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: wide ? 1080 : 480,
                        ),
                        child: ScreenEntrance(
                          token: title,
                          child: wide
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(child: brand),
                                    const SizedBox(width: 48),
                                    SizedBox(width: 440, child: form),
                                  ],
                                )
                              : Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    brand,
                                    const SizedBox(height: 20),
                                    form,
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// The SmartPark Central photo, slowly drifting under a dark brand gradient.
class _Backdrop extends StatefulWidget {
  const _Backdrop();

  @override
  State<_Backdrop> createState() => _BackdropState();
}

class _BackdropState extends State<_Backdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _drift.stop();
    } else if (!_drift.isAnimating && _drift.value == 0) {
      _drift.forward();
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedBuilder(
          animation: _drift,
          builder: (context, child) {
            final t = Curves.easeInOut.transform(_drift.value);
            return Transform.scale(
              scale: 1.08 + 0.07 * t,
              alignment: Alignment(-0.3 + 0.6 * t, -0.2),
              child: child,
            );
          },
          child: Image.asset(
            'assets/images/facilities/smartpark_central.png',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xB3021625), Color(0xD9021625), Color(0xF2021625)],
              stops: [0, 0.55, 1],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(-0.9, -0.9),
              radius: 1.2,
              colors: [
                AppColors.accent.withValues(alpha: 0.35),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel({
    required this.icon,
    required this.eyebrow,
    required this.wide,
    this.title,
    this.description,
  });

  final IconData icon;
  final String eyebrow;
  final bool wide;
  final String? title;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final staff = eyebrow == 'STAFF ACCESS';
    final headline =
        title ?? (staff ? 'Run the yard.' : 'Find a bay.\nArrive with a pass.');
    final features = staff
        ? const [
            (Icons.sensors, 'Live sensors'),
            (Icons.qr_code_scanner, 'Gate approvals'),
            (Icons.insights_outlined, 'Analytics'),
          ]
        : const [
            (Icons.local_parking, 'Live bays'),
            (Icons.qr_code_2, 'QR gate pass'),
            (Icons.account_balance_wallet_outlined, 'Demo wallet'),
          ];
    return Column(
      crossAxisAlignment: wide
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        const SmartParkLogo(onDark: true),
        SizedBox(height: wide ? 56 : 22),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: AppColors.secondaryContainer.withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _PulseDot(),
              const SizedBox(width: 8),
              Text(
                eyebrow,
                style: const TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.6,
                  fontWeight: FontWeight.w800,
                  color: AppColors.secondaryContainer,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          headline,
          textAlign: wide ? TextAlign.start : TextAlign.center,
          style:
              (wide
                      ? Theme.of(context).textTheme.displaySmall
                      : Theme.of(context).textTheme.headlineMedium)
                  ?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    height: 1.12,
                    letterSpacing: -1,
                  ),
        ),
        if (description != null || wide) ...[
          const SizedBox(height: 12),
          Text(
            description ??
                (staff
                    ? 'Approve arrivals, watch every bay and keep the gate moving.'
                    : 'Reserve ahead, scan in at the barrier and pay when you leave.'),
            textAlign: wide ? TextAlign.start : TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
        ],
        const SizedBox(height: 20),
        Wrap(
          alignment: wide ? WrapAlignment.start : WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (index, (featureIcon, label)) in features.indexed)
              StaggeredEntrance(
                index: index + 1,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        featureIcon,
                        size: 16,
                        color: AppColors.secondaryContainer,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _PulseDot extends StatefulWidget {
  const _PulseDot();

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.value = 1;
    } else if (!_pulse.isAnimating && _pulse.value == 0) {
      _pulse.repeat(count: 4);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 14,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, _) => Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 6 + 8 * _pulse.value,
              height: 6 + 8 * _pulse.value,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.available.withValues(
                  alpha: 0.5 * (1 - _pulse.value),
                ),
              ),
            ),
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF4ADE80),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthFeedback extends StatelessWidget {
  const AuthFeedback({required this.message, super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedSize(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      alignment: Alignment.topCenter,
      child: message == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Semantics(
                liveRegion: true,
                child: Container(
                  decoration: BoxDecoration(
                    color: scheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: scheme.onErrorContainer,
                        size: 19,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          message!,
                          style: TextStyle(color: scheme.onErrorContainer),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
