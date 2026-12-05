import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/widgets/motion/motion_kit.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  String? _error;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    final current =
        ref.read(authSessionControllerProvider).session?.fullName ?? '';
    _name = TextEditingController(text: current);
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || _formKey.currentState?.validate() != true) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final userId = SupabaseGateway.requireClient().auth.currentUser?.id;
      if (userId == null) {
        setState(() => _error = 'Sign in to continue.');
        return;
      }
      await SupabaseGateway.guard(() async {
        await SupabaseGateway.requireClient()
            .from('profiles')
            .update({'full_name': _name.text.trim()})
            .eq('id', userId);
      });
      await ref.read(authSessionControllerProvider.notifier).restore();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile saved.')));
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(RoutePaths.profile);
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not save. Try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authSessionControllerProvider).session;
    final name = _name.text.trim();
    final initials = name
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Edit profile'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                StaggeredEntrance(
                  index: 0,
                  child: HeroBanner(
                    eyebrow: 'Preview',
                    title: name.isEmpty ? 'Your name' : name,
                    subtitle: session?.email ?? '',
                    icon: Icons.badge_outlined,
                    trailing: CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.secondaryContainer,
                      child: SlideSwitcher(
                        child: Text(
                          initials.isEmpty ? '?' : initials,
                          key: ValueKey(initials),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                StaggeredEntrance(
                  index: 1,
                  child: SectionCard(
                    title: 'Personal details',
                    icon: Icons.person_outline,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _name,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Full name',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (value) => (value?.trim().length ?? 0) < 2
                              ? 'Enter your name.'
                              : null,
                          onFieldSubmitted: (_) => _save(),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          initialValue: session?.email ?? '',
                          enabled: false,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.mail_outline),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Row(
                          children: [
                            Icon(
                              Icons.lock_outline,
                              size: 16,
                              color: AppColors.secondaryText,
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Email, role and account status are managed by SmartPark staff.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.secondaryText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 180),
                  child: _error == null
                      ? const SizedBox(width: double.infinity)
                      : Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            _error!,
                            style: const TextStyle(color: AppColors.error),
                          ),
                        ),
                ),
                const SizedBox(height: AppSpacing.lg),
                StaggeredEntrance(
                  index: 2,
                  child: PressableScale(
                    onTap: _saving ? null : _save,
                    child: PrimaryButton(
                      label: _saving ? 'Saving…' : 'Save changes',
                      icon: Icons.check_rounded,
                      isLoading: _saving,
                      onPressed: _save,
                    ),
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
