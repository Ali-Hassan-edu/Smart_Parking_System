import {
  demoIds,
  demoLocation,
  paramsOf,
  routeConstant,
  screens,
} from '../catalog.mjs';

function dartString(value) {
  return `'${value.replaceAll('\\', '\\\\').replaceAll("'", "\\'")}'`;
}

function screenSource(screen) {
  const params = screen.route ? paramsOf(screen.route) : [];
  const fields = params
    .map((name) => `    this.${name},`)
    .join('\n');
  const declarations = params
    .map((name) => `  final String? ${name};`)
    .join('\n');
  const subtitle = params.length === 0
      ? ''
      : `\n      subtitle: ${params.join(" ?? ' / ' ?? ")},`;
  const constructor = params.length === 0
      ? `  const ${screen.className}({super.key});`
      : `  const ${screen.className}({\n${fields}\n    super.key,\n  });\n\n${declarations}`;
  const placeholder = params.length === 0
      ? `    return const PlaceholderScreen(
      feature: ${dartString(screen.feature)},
      title: ${dartString(screen.title)},
    );`
      : `    return PlaceholderScreen(
      feature: ${dartString(screen.feature)},
      title: ${dartString(screen.title)},${subtitle}
    );`;
  return `import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class ${screen.className} extends StatelessWidget {
${constructor}

  @override
  Widget build(BuildContext context) {
${placeholder}
  }
}
`;
}

function splashSource() {
  return `import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/buttons/outline_button.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/widgets/buttons/secondary_button.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      feature: 'Splash',
      title: 'SmartPark',
      subtitle: 'Software-based intelligent parking simulation',
      actions: [
        PrimaryButton(
          label: 'Driver',
          onPressed: () => context.go(RoutePaths.driverHome),
        ),
        const SizedBox(height: AppSpacing.sm),
        SecondaryButton(
          label: 'Administrator',
          onPressed: () => context.go(RoutePaths.adminDashboard),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlineButton(
          label: 'Operator',
          onPressed: () => context.go(RoutePaths.operatorDashboard),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlineButton(
          label: 'Sign in',
          onPressed: () => context.go(RoutePaths.login),
        ),
        if (!kReleaseMode) ...[
          const SizedBox(height: AppSpacing.sm),
          OutlineButton(
            label: 'Screen gallery',
            onPressed: () => context.go(RoutePaths.devGallery),
          ),
        ],
      ],
    );
  }
}
`;
}

function compareRoutes(left, right) {
  const leftParams = paramsOf(left.route).length;
  const rightParams = paramsOf(right.route).length;
  if (leftParams != rightParams) {
    return leftParams - rightParams;
  }
  return right.route.length - left.route.length;
}

function routeList(variable, selected) {
  const imports = [...selected]
    .sort((left, right) => left.path.localeCompare(right.path))
    .map((screen) => `import 'package:smartpark/${screen.path.replaceAll('\\', '/')}';`)
    .join('\n');
  const routes = [...selected].sort(compareRoutes).map((screen) => {
    const constant = routeConstant(screen.className);
    const params = paramsOf(screen.route);
    const args = params
      .map((name) => `${name}: state.pathParameters['${name}']`)
      .join(', ');
    const constructed = params.length === 0
        ? `const ${screen.className}()`
        : `${screen.className}(${args})`;
    return `  GoRoute(
    path: RoutePaths.${constant},
    name: RouteNames.${constant},
    builder: (context, state) => ${constructed},
  ),`;
  }).join('\n');
  return `import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_names.dart';
import 'package:smartpark/core/routing/route_paths.dart';
${imports}

final ${variable} = <RouteBase>[
${routes}
];
`;
}

function constants(className, entries) {
  const lines = entries
    .map(([name, value]) => `  static const ${name} = '${value}';`)
    .join('\n');
  return `abstract final class ${className} {\n${lines}\n}\n`;
}

function galleryFiles() {
  const imports = [...screens]
    .sort((left, right) => left.path.localeCompare(right.path))
    .map((screen) => `import 'package:smartpark/${screen.path.replaceAll('\\', '/')}';`)
    .join('\n');
  const entries = screens.map((screen) => {
    const id = screen.path.split('/').pop().replace('.dart', '');
    const params = screen.route ? paramsOf(screen.route) : [];
    const location = screen.route
        ? demoLocation(screen.route)
        : `/dev/preview/${id}`;
    const args = params
      .map((name) => `${name}: '${demoIds[name]}'`)
      .join(', ');
    const constructed = params.length === 0
        ? `const ${screen.className}()`
        : `const ${screen.className}(${args})`;
    return `  ScreenPreviewEntry(
    id: '${id}',
    group: ${dartString(screen.group)},
    title: ${dartString(screen.title)},
    location: '${location}',
    builder: (context) => ${constructed},
  ),`;
  }).join('\n');

  const registry = `import 'package:smartpark/features/dev_tools/presentation/models/screen_preview_entry.dart';
${imports}

final screenPreviewEntries = <ScreenPreviewEntry>[
${entries}
];

ScreenPreviewEntry? screenById(String id) {
  for (final entry in screenPreviewEntries) {
    if (entry.id == id) {
      return entry;
    }
  }
  return null;
}
`;

  const entryModel = `import 'package:flutter/widgets.dart';

class ScreenPreviewEntry {
  const ScreenPreviewEntry({
    required this.id,
    required this.group,
    required this.title,
    required this.location,
    required this.builder,
  });

  final String id;
  final String group;
  final String title;
  final String location;
  final WidgetBuilder builder;
}
`;

  const card = `import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/features/dev_tools/presentation/models/screen_preview_entry.dart';
import 'package:smartpark/shared/widgets/cards/app_card.dart';

class ScreenPreviewCard extends StatelessWidget {
  const ScreenPreviewCard({required this.entry, super.key});

  final ScreenPreviewEntry entry;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => context.go(entry.location),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(entry.title, style: Theme.of(context).textTheme.titleMedium),
          Text(entry.location),
        ],
      ),
    );
  }
}
`;

  const roleSelector = `import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/cards/app_card.dart';

enum PreviewRole { guest, driver, operator, administrator }

extension PreviewRoleLabel on PreviewRole {
  String get label => switch (this) {
        PreviewRole.guest => 'Guest',
        PreviewRole.driver => 'Driver',
        PreviewRole.operator => 'Operator',
        PreviewRole.administrator => 'Administrator',
      };
}

class PreviewRoleController extends Notifier<PreviewRole> {
  @override
  PreviewRole build() => PreviewRole.driver;

  void select(PreviewRole role) => state = role;
}

final previewRoleProvider = NotifierProvider<PreviewRoleController, PreviewRole>(
  PreviewRoleController.new,
);

class DevelopmentRoleSelector extends ConsumerWidget {
  const DevelopmentRoleSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(previewRoleProvider);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Preview role: \${role.label}'),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'This switch only labels the local preview. It does not sign you in or grant administrator access.',
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              for (final item in PreviewRole.values)
                ChoiceChip(
                  label: Text(item.label),
                  selected: item == role,
                  onSelected: (_) => ref.read(previewRoleProvider.notifier).select(item),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
`;

  const gallery = `import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/dev_tools/presentation/models/screen_preview_entry.dart';
import 'package:smartpark/features/dev_tools/presentation/widgets/development_role_selector.dart';
import 'package:smartpark/features/dev_tools/presentation/widgets/screen_preview_card.dart';
import 'package:smartpark/features/dev_tools/screen_registry.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';
import 'package:smartpark/shared/widgets/common/section_header.dart';
import 'package:smartpark/shared/widgets/inputs/search_field.dart';

class ScreenGalleryScreen extends StatefulWidget {
  const ScreenGalleryScreen({super.key});

  @override
  State<ScreenGalleryScreen> createState() => _ScreenGalleryScreenState();
}

class _ScreenGalleryScreenState extends State<ScreenGalleryScreen> {
  String _query = '';

  static const groupOrder = <String>[
    'Authentication',
    'Driver',
    'Parking',
    'Bookings',
    'Sessions',
    'Payments',
    'Wallet',
    'Profile',
    'Administrator',
    'Operator',
    'Simulation',
    'Analytics',
    'Sensor Health',
    'Settings',
    'Dialogs and alternative states',
  ];

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final visible = screenPreviewEntries.where((entry) {
      if (query.isEmpty) {
        return true;
      }
      return entry.title.toLowerCase().contains(query) ||
          entry.group.toLowerCase().contains(query) ||
          entry.location.toLowerCase().contains(query);
    });
    final grouped = <String, List<ScreenPreviewEntry>>{};
    for (final entry in visible) {
      grouped.putIfAbsent(entry.group, () => <ScreenPreviewEntry>[]).add(entry);
    }
    final ordered = [
      ...groupOrder.where(grouped.containsKey),
      ...grouped.keys.where((group) => !groupOrder.contains(group)),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Screen gallery')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const DevelopmentRoleSelector(),
          const SizedBox(height: AppSpacing.md),
          SearchField(
            hint: 'Search screens',
            onChanged: (value) => setState(() => _query = value),
          ),
          for (final group in ordered) ...[
            SectionHeader(title: group),
            for (final entry in grouped[group]!) ScreenPreviewCard(entry: entry),
          ],
        ],
      ),
    );
  }
}

class ScreenPreviewPage extends StatelessWidget {
  const ScreenPreviewPage({required this.screenId, super.key});

  final String screenId;

  @override
  Widget build(BuildContext context) {
    final entry = screenById(screenId);
    if (entry == null) {
      return const PlaceholderScreen(
        feature: 'Developer tools',
        title: 'Unknown screen',
      );
    }
    return entry.builder(context);
  }
}
`;

  const devEnabled = `import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_names.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/features/dev_tools/presentation/screens/screen_gallery_screen.dart';

List<RouteBase> buildDevRoutes() {
  return <RouteBase>[
    GoRoute(
      path: RoutePaths.devGallery,
      name: RouteNames.devGallery,
      builder: (context, state) => const ScreenGalleryScreen(),
    ),
    GoRoute(
      path: '\${RoutePaths.devPreview}/:screenId',
      name: RouteNames.devPreview,
      builder: (context, state) => ScreenPreviewPage(
        screenId: state.pathParameters['screenId'] ?? '',
      ),
    ),
  ];
}
`;

  const devDisabled = `import 'package:go_router/go_router.dart';

List<RouteBase> buildDevRoutes() => const <RouteBase>[];
`;

  const devRoutes = `export 'dev_routes_enabled.dart'
    if (dart.vm.product) 'dev_routes_disabled.dart';
`;

  return {
    'features/dev_tools/screen_registry.dart': registry,
    'features/dev_tools/presentation/models/screen_preview_entry.dart': entryModel,
    'features/dev_tools/presentation/widgets/screen_preview_card.dart': card,
    'features/dev_tools/presentation/widgets/development_role_selector.dart': roleSelector,
    'features/dev_tools/presentation/screens/screen_gallery_screen.dart': gallery,
    'core/routing/dev_routes.dart': devRoutes,
    'core/routing/dev_routes_enabled.dart': devEnabled,
    'core/routing/dev_routes_disabled.dart': devDisabled,
  };
}

function routerFiles() {
  const routed = screens.filter((screen) => screen.route);
  const pathEntries = [
    ['root', '/'],
    ['devGallery', '/dev/gallery'],
    ['devPreview', '/dev/preview'],
    ...routed.map((screen) => [routeConstant(screen.className), screen.route]),
  ];
  const nameEntries = pathEntries.filter(([name]) => name !== 'root');
  const publicScreens = routed.filter((screen) => screen.shell === '');
  const driverScreens = routed.filter((screen) => screen.shell === 'driver');
  const operatorScreens = routed.filter((screen) => screen.shell === 'operator');
  const simulationScreens = routed.filter((screen) => screen.route.startsWith('/admin/simulation'));
  const adminScreens = routed.filter(
    (screen) => screen.shell === 'admin' && !screen.route.startsWith('/admin/simulation'),
  );

  const appRouter = `import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/user_role.dart';
import 'package:smartpark/app/app_routes.dart';
import 'package:smartpark/core/routing/admin_routes.dart';
import 'package:smartpark/core/routing/auth_guard.dart';
import 'package:smartpark/core/routing/dev_routes.dart';
import 'package:smartpark/core/routing/driver_routes.dart';
import 'package:smartpark/core/routing/operator_routes.dart';
import 'package:smartpark/core/routing/role_guard.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/routing/simulation_routes.dart';
import 'package:smartpark/shared/layouts/admin_shell.dart';
import 'package:smartpark/shared/layouts/driver_shell.dart';
import 'package:smartpark/shared/layouts/operator_shell.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: RoutePaths.splash,
    routes: [
      GoRoute(
        path: RoutePaths.root,
        redirect: (context, state) => RoutePaths.splash,
      ),
      ...publicRoutes,
      ShellRoute(
        redirect: (context, state) => AuthGuard.redirect(
          isRelease: kReleaseMode,
          location: state.uri.path,
        ),
        builder: (context, state, child) => DriverShell(child: child),
        routes: driverRoutes,
      ),
      ShellRoute(
        redirect: (context, state) => RoleGuard.redirect(
          isRelease: kReleaseMode,
          requiredRole: UserRole.administrator,
          location: state.uri.path,
        ),
        builder: (context, state, child) => AdminShell(child: child),
        routes: [...adminRoutes, ...simulationRoutes],
      ),
      ShellRoute(
        redirect: (context, state) => RoleGuard.redirect(
          isRelease: kReleaseMode,
          requiredRole: UserRole.operator,
          location: state.uri.path,
        ),
        builder: (context, state, child) => OperatorShell(child: child),
        routes: operatorRoutes,
      ),
      ...buildDevRoutes(),
    ],
    errorBuilder: (context, state) {
      return PlaceholderScreen(
        feature: 'Navigation',
        title: 'Page not available',
        subtitle: state.uri.path,
      );
    },
  );
}

final appRouterProvider = Provider<GoRouter>((ref) => createAppRouter());
`;

  return {
    'core/routing/route_paths.dart': constants('RoutePaths', pathEntries),
    'core/routing/route_names.dart': constants('RouteNames', nameEntries),
    'core/routing/driver_routes.dart': routeList('driverRoutes', driverScreens),
    'core/routing/admin_routes.dart': routeList('adminRoutes', adminScreens),
    'core/routing/operator_routes.dart': routeList('operatorRoutes', operatorScreens),
    'core/routing/simulation_routes.dart': routeList('simulationRoutes', simulationScreens),
    'app/app_routes.dart': routeList('publicRoutes', publicScreens).replace(
      'final publicRoutes',
      'final publicRoutes',
    ),
    'app/app_router.dart': appRouter,
  };
}

export function screenFiles() {
  const files = {};
  for (const screen of screens) {
    files[screen.path] = screen.className === 'SplashScreen'
        ? splashSource()
        : screenSource(screen);
  }
  Object.assign(files, routerFiles());
  Object.assign(files, galleryFiles());
  return files;
}
