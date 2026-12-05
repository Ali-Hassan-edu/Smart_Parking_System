import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/network/live_events.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';
import 'package:smartpark/shared/widgets/data/activity_entry.dart';

final _notificationsProvider = FutureProvider.autoDispose((ref) async {
  final auth = ref.watch(authSessionControllerProvider);
  ref.watch(liveRevisionProvider);
  if (!auth.signedIn) return <Map<String, dynamic>>[];
  return staffRows('notifications', orderBy: 'created_at');
});

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  final _marking = <String>{};

  Future<void> _read(String id) async {
    if (!_marking.add(id)) return;
    setState(() {});
    try {
      await SupabaseGateway.guard(() async {
        await SupabaseGateway.requireClient()
            .from('notifications')
            .update({'read_at': DateTime.now().toUtc().toIso8601String()})
            .eq('id', id);
      });
      if (mounted) ref.invalidate(_notificationsProvider);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is ApiException
                  ? error.message
                  : 'Could not mark this notification as read.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _marking.remove(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(_notificationsProvider);
    final rows = state.valueOrNull;
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Parking activity'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text(
                'Your updates',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              const Text('Reservations, gate decisions, and completed visits.'),
              const SizedBox(height: AppSpacing.md),
              if (state.isLoading && rows == null)
                const LinearProgressIndicator(),
              if (state.hasError)
                TextButton(
                  onPressed: () => ref.invalidate(_notificationsProvider),
                  child: const Text('Could not refresh activity · Retry'),
                ),
              if (rows?.isEmpty == true) const Text('No parking updates yet.'),
              for (final row in rows ?? const <Map<String, dynamic>>[])
                Card(
                  key: ValueKey(row['id']),
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ActivityEntry(
                          title: '${row['title']}',
                          detail: '${row['body']}',
                          time: DateTimeUtils.presentValue(row['created_at']),
                          icon: row['read_at'] == null
                              ? Icons.notifications_active_outlined
                              : Icons.notifications_none,
                          status: row['read_at'] == null ? 'Unread' : 'Read',
                          color: row['read_at'] == null
                              ? AppColors.accent
                              : AppColors.offline,
                        ),
                        if (row['read_at'] == null)
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: TextButton(
                              onPressed: _marking.contains(row['id'])
                                  ? null
                                  : () => _read('${row['id']}'),
                              child: const Text('Mark read'),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
