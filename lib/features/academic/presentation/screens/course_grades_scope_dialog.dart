part of 'course_grades_screen.dart';

Future<T?> _showGradeDialog<T>({
  required BuildContext context,
  required AuthenticatedUiScope scope,
  required WidgetBuilder builder,
}) => showDialog<T>(
  context: context,
  builder: (context) => _GradeScopeDialog(scope: scope, builder: builder),
);

class _GradeScopeDialog extends ConsumerWidget {
  const _GradeScopeDialog({required this.scope, required this.builder});

  final AuthenticatedUiScope scope;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentScope = ref.watch(authenticatedUiScopeProvider);
    final ready = ref.watch(
      authControllerProvider.select((actor) => actor.isReady),
    );
    if (currentScope != scope) {
      final route = ModalRoute.of(context);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final navigator = route?.navigator;
        if (!context.mounted ||
            route == null ||
            !route.isActive ||
            navigator == null ||
            !navigator.mounted) {
          return;
        }
        // Never pop a newer route that happens to cover this obsolete dialog.
        if (route.isCurrent) {
          navigator.pop();
        } else {
          navigator.removeRoute(route);
        }
      });
      return const SizedBox.shrink();
    }
    if (!ready) return const Dialog(child: HorusLoadingState());
    return builder(context);
  }
}
