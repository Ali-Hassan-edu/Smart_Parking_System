import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/brand/smartpark_logo.dart';
import 'package:smartpark/shared/widgets/motion/motion_kit.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/receipts/data/parking_receipt_document.dart';
import 'package:smartpark/features/receipts/presentation/providers/receipt_provider.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';

class ParkingReceiptScreen extends ConsumerStatefulWidget {
  const ParkingReceiptScreen({this.receiptId, super.key});

  final String? receiptId;

  @override
  ConsumerState<ParkingReceiptScreen> createState() =>
      _ParkingReceiptScreenState();
}

class _ParkingReceiptScreenState extends ConsumerState<ParkingReceiptScreen> {
  bool? _sharing;

  @override
  Widget build(BuildContext context) {
    final id = widget.receiptId;
    final receipt = id == null
        ? null
        : ref.watch(parkingReceiptDocumentProvider(id));
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Receipt'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: id == null || receipt == null
              ? _missing()
              : receipt.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) => _missing(
                    message: error is ApiException
                        ? error.message
                        : 'Could not load the receipt.',
                    retry: () =>
                        ref.invalidate(parkingReceiptDocumentProvider(id)),
                  ),
                  data: (document) =>
                      document == null ? _missing() : _details(document),
                ),
        ),
      ),
    );
  }

  Widget _missing({
    String message = 'Receipt not found.',
    VoidCallback? retry,
  }) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        SectionCard(
          child: Column(
            children: [
              const CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.surfaceLow,
                child: Icon(
                  Icons.receipt_long_outlined,
                  size: 30,
                  color: AppColors.outline,
                ),
              ),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  if (retry != null)
                    OutlinedButton(
                      onPressed: retry,
                      child: const Text('Retry'),
                    ),
                  TextButton(
                    onPressed: () => context.go(RoutePaths.parkingHistory),
                    child: const Text('Parking history'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _details(ParkingReceiptDocument document) {
    final exporter = ref.watch(receiptExportProvider);
    final total = document.payload['totalMinor'];
    final totalMinor = total is num ? total : num.tryParse('$total');
    final currency = '${document.payload['currency'] ?? 'PKR'}';
    final sections = document.sections;
    final issued = document.details
        .firstWhere((item) => item.$1 == 'Issued')
        .$2;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.lg * 2,
      ),
      children: [
        StaggeredEntrance(
          index: 0,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1A0B1C30),
                  blurRadius: 30,
                  offset: Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.primary,
                        Color(0xFF0E3B47),
                        AppColors.accent,
                      ],
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const SmartParkLogo(onDark: true),
                          const Spacer(),
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: 1),
                            duration: const Duration(milliseconds: 700),
                            curve: Curves.elasticOut,
                            builder: (context, value, child) =>
                                Transform.rotate(
                                  angle: -0.12,
                                  child: Transform.scale(
                                    scale: value,
                                    child: child,
                                  ),
                                ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFF4ADE80),
                                  width: 2,
                                ),
                              ),
                              child: const Text(
                                'PAID',
                                style: TextStyle(
                                  color: Color(0xFF4ADE80),
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        'TOTAL PAID',
                        style: TextStyle(
                          color: AppColors.secondaryContainer,
                          fontSize: 11,
                          letterSpacing: 1.6,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      totalMinor == null
                          ? Text(document.totalLabel, style: _totalStyle)
                          : AnimatedNumber(
                              value: totalMinor / 100,
                              format: (v) =>
                                  '$currency ${v.toStringAsFixed(2)}',
                              style: _totalStyle,
                            ),
                      const SizedBox(height: 8),
                      Text(
                        '${document.reference}  ·  $issued',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                for (final (index, (heading, rows)) in sections.indexed) ...[
                  if (index > 0) const _Perforation(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                    child: StaggeredEntrance(
                      index: index + 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Heading(
                            text: heading,
                            icon: switch (heading) {
                              'Visit' => Icons.local_parking_rounded,
                              'Timeline' => Icons.schedule_rounded,
                              _ => Icons.account_balance_wallet_outlined,
                            },
                          ),
                          const SizedBox(height: 10),
                          if (heading == 'Timeline')
                            for (final (step, (label, value)) in rows.indexed)
                              _TimelineRow(
                                label: label,
                                value: value,
                                last: step == rows.length - 1,
                              )
                          else
                            for (final (label, value) in rows)
                              label == 'Total'
                                  ? _TotalRow(label: label, value: value)
                                  : _Row(label: label, value: value),
                        ],
                      ),
                    ),
                  ),
                ],
                Container(
                  color: AppColors.surfaceLow,
                  padding: const EdgeInsets.all(14),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 16,
                        color: AppColors.secondaryText,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          ParkingReceiptDocument.disclaimer,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        StaggeredEntrance(
          index: 4,
          child: Row(
            children: [
              if (exporter.canSave)
                Expanded(
                  child: PressableScale(
                    onTap: _sharing == null ? () {} : null,
                    child: PrimaryButton(
                      label: _sharing == false
                          ? 'Preparing…'
                          : kIsWeb
                          ? 'Download PDF'
                          : 'Save PDF',
                      icon: Icons.download_outlined,
                      isLoading: _sharing == false,
                      onPressed: _sharing == null
                          ? () => _export(document, share: false)
                          : null,
                    ),
                  ),
                ),
              if (exporter.canSave && exporter.canShare)
                const SizedBox(width: 10),
              if (exporter.canShare)
                Expanded(
                  child: Builder(
                    builder: (buttonContext) => PressableScale(
                      onTap: _sharing == null ? () {} : null,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: _sharing == null
                            ? () {
                                final box = buttonContext.findRenderObject();
                                final bounds = box is RenderBox
                                    ? box.localToGlobal(Offset.zero) & box.size
                                    : null;
                                _export(document, share: true, bounds: bounds);
                              }
                            : null,
                        icon: const Icon(Icons.share_outlined),
                        label: Text(
                          _sharing == true ? 'Preparing…' : 'Share PDF',
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  static const _totalStyle = TextStyle(
    color: Colors.white,
    fontSize: 34,
    fontWeight: FontWeight.w900,
    letterSpacing: -0.5,
  );

  Future<void> _export(
    ParkingReceiptDocument document, {
    required bool share,
    Rect? bounds,
  }) async {
    if (_sharing != null) return;
    setState(() => _sharing = share);
    final exporter = ref.read(receiptExportProvider);
    try {
      final bytes = await document.toPdf();
      if (!mounted) return;
      final done = share
          ? await exporter.share(bytes, document.filename, bounds: bounds)
          : await exporter.save(bytes, document.filename);
      if (!mounted) return;
      if (done && !share) {
        _tell(kIsWeb ? 'PDF download requested.' : 'Receipt saved.');
      } else if (!done && share) {
        _tell('Could not open sharing for this PDF.');
      }
    } catch (_) {
      if (mounted) {
        _tell(
          share
              ? 'Could not share the receipt.'
              : 'Could not save the receipt.',
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = null);
    }
  }

  void _tell(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.text, required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.secondaryContainer.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: AppColors.secondary),
        ),
        const SizedBox(width: 10),
        Text(
          text.toUpperCase(),
          style: const TextStyle(
            fontSize: 12,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w900,
            color: AppColors.secondary,
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: AppColors.primaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.secondaryContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 16,
              color: AppColors.primary,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 18,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.label,
    required this.value,
    required this.last,
  });

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 20,
            child: Column(
              children: [
                const SizedBox(height: 4),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: last ? AppColors.accent : AppColors.surface,
                    border: Border.all(color: AppColors.accent, width: 2.5),
                  ),
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: AppColors.accent.withValues(alpha: 0.3),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 4 : 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Text(
                    value,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: AppColors.primaryText,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A dashed tear line with notches, like a paper ticket.
class _Perforation extends StatelessWidget {
  const _Perforation();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 20,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final count = (constraints.maxWidth / 10).floor();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (var i = 0; i < count; i++)
                      Container(width: 5, height: 1.5, color: AppColors.border),
                  ],
                );
              },
            ),
          ),
          const Positioned(left: -10, child: _Notch()),
          const Positioned(right: -10, child: _Notch()),
        ],
      ),
    );
  }
}

class _Notch extends StatelessWidget {
  const _Notch();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: const BoxDecoration(
        color: AppColors.background,
        shape: BoxShape.circle,
      ),
    );
  }
}
