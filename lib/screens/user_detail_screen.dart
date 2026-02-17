import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/user_detail_provider.dart';
import '../providers/users_list_provider.dart';
import '../utils/extensions.dart';
import '../widgets/error_widget.dart';
import '../widgets/loading_widget.dart';

/// Screen displaying full details for a single user
/// with Hero animation and responsive constrained width.
class UserDetailScreen extends ConsumerWidget {
  final int userId;

  const UserDetailScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userDetailProvider(userId));
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Details'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              final state = ref.read(usersListProvider);
              final user = state.users.where((u) => u.id == userId).firstOrNull;
              if (user != null) {
                context.push('/edit/$userId');
              }
            },
          ),
          IconButton(
            icon: Icon(Icons.delete, color: colorScheme.error),
            onPressed: () => _showDeleteDialog(context, ref),
          ),
        ],
      ),
      body: userAsync.when(
        loading: () => const LoadingWidget(message: 'Loading user details...'),
        error: (error, _) => AppErrorWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(userDetailProvider(userId)),
        ),
        data: (user) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Hero avatar
                  Hero(
                    tag: 'user-avatar-$userId',
                    child: CircleAvatar(
                      radius: 48,
                      backgroundColor: colorScheme.primaryContainer,
                      child: Text(
                        user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user.name,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    '@${user.username}',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Animated detail cards
                  _AnimatedDetailCard(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: user.email,
                    delay: 0,
                  ),
                  _AnimatedDetailCard(
                    icon: Icons.phone_outlined,
                    label: 'Phone',
                    value: user.phone,
                    delay: 1,
                  ),
                  _AnimatedDetailCard(
                    icon: Icons.language_outlined,
                    label: 'Website',
                    value: user.website,
                    delay: 2,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete User'),
        content: const Text(
          'Are you sure you want to delete this user? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              final success = await ref
                  .read(usersListProvider.notifier)
                  .deleteUser(userId);
              if (context.mounted) {
                if (success) {
                  context.showSuccessSnackBar('User deleted successfully');
                  context.pop();
                } else {
                  context.showErrorSnackBar('Failed to delete user');
                }
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

/// Detail card with staggered slide+fade animation.
class _AnimatedDetailCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final int delay;

  const _AnimatedDetailCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + (delay * 100)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(value, style: theme.textTheme.bodyLarge),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
