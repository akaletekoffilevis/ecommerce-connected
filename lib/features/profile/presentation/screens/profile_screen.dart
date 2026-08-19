import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/profile_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text('Erreur : $e'),
        ),
        data: (profile) {
          if (profile == null) {
            return const Center(child: Text('Non connecté'));
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Avatar + nom.
              Center(
                child: CircleAvatar(
                  radius: 48,
                  backgroundImage: NetworkImage(profile.user.image),
                  onBackgroundImageError: (_, __) {},
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  profile.user.fullName,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              Center(
                child: Text(
                  '@${profile.user.username}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: 24),

              // Infos.
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.email),
                      title: const Text('Email'),
                      trailing: Text(profile.user.email),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.receipt_long),
                      title: const Text('Commandes'),
                      trailing: Text('${profile.orderCount}'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.person),
                      title: const Text('Genre'),
                      trailing: Text(profile.user.gender),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Déconnexion.
              OutlinedButton.icon(
                onPressed: () {
                  ref.read(authProvider.notifier).logout();
                  context.go('/login');
                },
                icon: const Icon(Icons.logout),
                label: const Text('Se déconnecter'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
