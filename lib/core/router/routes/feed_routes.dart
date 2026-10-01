import 'package:go_router/go_router.dart';
import 'package:horus/features/feed/presentation/screens/create_post_screen.dart';
import 'package:horus/features/feed/domain/models/post_model.dart';

import 'package:horus/features/feed/presentation/screens/feed_screen.dart';
import 'package:horus/core/router/route_arguments.dart';

final List<RouteBase> feedRoutes = [
  GoRoute(
    path: '/create-post',
    builder: (context, state) {
      final extras = routeExtraMap(state);
      final initialType =
          routeExtraValue<PostType>(extras, 'type') ?? PostType.text;
      return CreatePostScreen(initialType: initialType);
    },
  ),
  GoRoute(path: '/feed', builder: (context, state) => const FeedScreen()),
];
