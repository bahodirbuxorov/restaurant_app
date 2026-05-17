import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../domain/enums/staff_role.dart';
import '../providers/session_provider.dart';

class RoleLoginScreen extends StatelessWidget {
  const RoleLoginScreen({super.key});

  static const _roleSummaries = {
    StaffRole.manager:
        'Full access: tables, kitchen, billing, history, reports.',
    StaffRole.waiter: 'Seat guests, build orders, send to kitchen.',
    StaffRole.headChef:
        'Work the kitchen queue, mark served, undo actions.',
    StaffRole.cashier:
        'Apply pricing strategies, split bills, view history.',
  };

  static IconData _iconFor(StaffRole r) {
    switch (r) {
      case StaffRole.manager:
        return Icons.shield_outlined;
      case StaffRole.waiter:
        return Icons.room_service_outlined;
      case StaffRole.headChef:
        return Icons.restaurant_menu_outlined;
      case StaffRole.cashier:
        return Icons.point_of_sale_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.restaurant,
                        size: 56, color: scheme.onPrimaryContainer),
                  ),
                  const SizedBox(height: 16),
                  Text(AppStrings.appName,
                      style: Theme.of(context)
                          .textTheme
                          .displaySmall
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(AppStrings.tagline,
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(color: scheme.onSurfaceVariant)),
                  const SizedBox(height: 32),
                  Text(AppStrings.chooseRole,
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth >= 560;
                      final cols = wide ? 2 : 1;
                      return GridView.count(
                        crossAxisCount: cols,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        childAspectRatio: wide ? 2.4 : 3.4,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        children: StaffRole.values
                            .map((role) => _RoleCard(
                                  role: role,
                                  icon: _iconFor(role),
                                  summary: _roleSummaries[role]!,
                                  onTap: () => context
                                      .read<SessionProvider>()
                                      .signInAs(role),
                                ))
                            .toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.role,
    required this.icon,
    required this.summary,
    required this.onTap,
  });

  final StaffRole role;
  final IconData icon;
  final String summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      elevation: 1.5,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: scheme.primaryContainer,
                child: Icon(icon, color: scheme.onPrimaryContainer),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(role.label,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(summary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios,
                  size: 16, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
