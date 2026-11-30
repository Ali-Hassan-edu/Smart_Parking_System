import 'package:go_router/go_router.dart';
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
      path: '${RoutePaths.devPreview}/:screenId',
      name: RouteNames.devPreview,
      builder: (context, state) =>
          ScreenPreviewPage(screenId: state.pathParameters['screenId'] ?? ''),
    ),
  ];
}
