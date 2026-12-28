import "package:flutter/foundation.dart";
import "package:material_ui/material_ui.dart";
import "../../app_scope.dart";
import "../../core/utils/date_utils.dart";
import "../../core/widgets/empty_state.dart";
import "../../core/widgets/metric_tile.dart";
import "../../core/widgets/section_header.dart";
import "../../models/activity_entry.dart";
import "../../models/priority_tier.dart";
import "../../models/prioritization_engine.dart";
import "../../models/relief_request.dart";
import "../../theme/app_theme.dart";
import "../../theme/tokens.dart";
import "../../theme/urgency_tokens.dart";
import "../board/add_request_screen.dart";

/// Phase 5: Executive emergency overview dashboard with KPIs, priority
/// distribution chart, quick actions, and recent activity feed.
class DashboardScreen extends StatefulWidget {
  final ValueListenable<int>? refreshListenable;
  final ValueChanged<int>? onNavigateTab;

  const DashboardScreen({
    super.key,
    this.refreshListenable,
    this.onNavigateTab,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<_DashboardData> _future;

  @override
  void initState() {
    super.initState();
    widget.refreshListenable?.addListener(_onRefreshSignal);
  }

  @override
  void didUpdateWidget(covariant DashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshListenable != widget.refreshListenable) {
      oldWidget.refreshListenable?.removeListener(_onRefreshSignal);
      widget.refreshListenable?.addListener(_onRefreshSignal);
    }
  }

  @override
  void dispose() {
    widget.refreshListenable?.removeListener(_onRefreshSignal);
    super.dispose();
  }

  void _onRefreshSignal() {
    if (mounted) _reload();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future = _load();
  }

  Future<_DashboardData> _load() async {
    final scope = AppScope.of(context);
    final requests = await scope.requests.list();
    final logs = await scope.activityLog.list();
    final results = await scope.triage.list();
    return _DashboardData(requests: requests, logs: logs, triageCount: results.length);
  }

  Future<void> _reload() async {
    final next = _load();
    setState(() {
      _future = next;
    });
    await next;
  }

  Future<void> _openAddRequest() async {
    final created = await Navigator.of(context).push<ReliefRequest>(
      MaterialPageRoute(builder: (_) => const AddRequestScreen()),
    );
    if (created != null) {
      await _reload();
      widget.onNavigateTab?.call(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    return FutureBuilder<_DashboardData>(
      future: _future,
      builder: (context, snap) {
        if (snap.hasError) {
          return EmptyState(
            icon: Icons.error_outline_rounded,
            title: "Could not load overview",
            message: "Local relief metrics could not be read. Try again.",
            actionLabel: "Retry",
            actionIcon: Icons.refresh_rounded,
            onAction: _reload,
          );
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final d = snap.data!;
        final total = d.requests.length;
        final critical = d.requests.where((r) => r.tier == PriorityTier.critical && r.status != RequestStatus.resolved).length;
        final pending = d.requests.where((r) => r.status == RequestStatus.newReport || r.status == RequestStatus.inReview).length;
        final completed = d.requests.where((r) => r.status == RequestStatus.resolved || r.status == RequestStatus.ready).length;
        final withGaps = d.requests.where((r) => r.hasInfoGaps).length;

        final dist = {
          PriorityTier.critical: d.requests.where((r) => r.tier == PriorityTier.critical).length,
          PriorityTier.high: d.requests.where((r) => r.tier == PriorityTier.high).length,
          PriorityTier.moderate: d.requests.where((r) => r.tier == PriorityTier.moderate).length,
          PriorityTier.monitor: d.requests.where((r) => r.tier == PriorityTier.monitor).length,
        };

        return RefreshIndicator(
          onRefresh: _reload,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 900 ? 4 : 2;
              return ListView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xl),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1120),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _WelcomeBanner(
                            total: total,
                            critical: critical,
                            withGaps: withGaps,
                            onAddRequest: _openAddRequest,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          const SectionHeader(
                            title: "Emergency overview",
                            subtitle: "Live snapshot stored offline on this device.",
                          ),
                          LayoutBuilder(
                            builder: (context, gridConstraints) {
                              final tiles = [
                                MetricTile(
                                  label: "Total requests",
                                  value: "$total",
                                  icon: Icons.assignment_outlined,
                                  color: scheme.primary,
                                  subtitle: "$withGaps with info gaps",
                                  onTap: () => widget.onNavigateTab?.call(1),
                                ),
                                MetricTile(
                                  label: "Critical active",
                                  value: "$critical",
                                  icon: Icons.error_outline_rounded,
                                  color: scheme.error,
                                  subtitle: "Verify & escalate",
                                  onTap: () => widget.onNavigateTab?.call(1),
                                ),
                                MetricTile(
                                  label: "Pending review",
                                  value: "$pending",
                                  icon: Icons.pending_actions_rounded,
                                  color: AppTheme.warning(brightness),
                                  subtitle: "Awaiting action",
                                  onTap: () => widget.onNavigateTab?.call(1),
                                ),
                                MetricTile(
                                  label: "Ready / completed",
                                  value: "$completed",
                                  icon: Icons.check_circle_outline_rounded,
                                  color: AppTheme.success(brightness),
                                  subtitle: "${d.triageCount} triage drills",
                                  onTap: () => widget.onNavigateTab?.call(4),
                                ),
                              ];
                              if (cols == 4) {
                                return IntrinsicHeight(
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      for (var i = 0; i < tiles.length; i++) ...[
                                        if (i > 0) const SizedBox(width: AppSpacing.sm),
                                        Expanded(child: tiles[i]),
                                      ],
                                    ],
                                  ),
                                );
                              }
                              return Column(
                                children: [
                                  IntrinsicHeight(
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        Expanded(child: tiles[0]),
                                        const SizedBox(width: AppSpacing.sm),
                                        Expanded(child: tiles[1]),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  IntrinsicHeight(
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        Expanded(child: tiles[2]),
                                        const SizedBox(width: AppSpacing.sm),
                                        Expanded(child: tiles[3]),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          const SectionHeader(
                            title: "Quick actions",
                            subtitle: "Jump straight into triage, readiness, or practice.",
                          ),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: [
                              FilledButton.icon(
                                onPressed: _openAddRequest,
                                icon: const Icon(Icons.add_rounded),
                                label: const Text("New request"),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => widget.onNavigateTab?.call(1),
                                icon: const Icon(Icons.view_kanban_outlined),
                                label: const Text("Open board"),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => widget.onNavigateTab?.call(2),
                                icon: const Icon(Icons.menu_book_outlined),
                                label: const Text("Disaster guides"),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => widget.onNavigateTab?.call(3),
                                icon: const Icon(Icons.psychology_outlined),
                                label: const Text("Triage practice"),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          LayoutBuilder(
                            builder: (context, c) {
                              final split = c.maxWidth >= 820;
                              final distCard = _PriorityDistributionCard(distribution: dist, total: total);
                              final recentCard = _RecentActivityCard(logs: d.logs.take(5).toList());
                              if (split) {
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(child: distCard),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(child: recentCard),
                                  ],
                                );
                              }
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  distCard,
                                  const SizedBox(height: AppSpacing.md),
                                  recentCard,
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            decoration: BoxDecoration(
                              color: scheme.tertiaryContainer.withValues(alpha: 0.45),
                              borderRadius: AppRadius.card,
                              border: Border.all(color: scheme.outlineVariant),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.info_outline_rounded, size: 18, color: scheme.tertiary),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: Text(
                                    PrioritizationEngine.decisionSupportDisclaimer,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  final int total;
  final int critical;
  final int withGaps;
  final VoidCallback onAddRequest;
  const _WelcomeBanner({
    required this.total,
    required this.critical,
    required this.withGaps,
    required this.onAddRequest,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: AppTheme.heroGradient(Theme.of(context).brightness),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.navy.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.health_and_safety_rounded, color: Colors.white, size: 26),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Welcome to Needora",
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -0.3),
                    ),
                    Text(
                      "Close information gaps before acting on relief requests.",
                      style: TextStyle(fontSize: 13.5, color: Colors.white.withValues(alpha: 0.88)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              _HeroPill(icon: Icons.layers_outlined, label: "$total active records"),
              _HeroPill(icon: Icons.warning_amber_rounded, label: "$critical critical"),
              _HeroPill(icon: Icons.help_outline_rounded, label: "$withGaps need info"),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  final IconData icon;
  final String label;
  const _HeroPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: AppRadius.chip,
        border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
        ],
      ),
    );
  }
}

class _PriorityDistributionCard extends StatelessWidget {
  final Map<PriorityTier, int> distribution;
  final int total;
  const _PriorityDistributionCard({required this.distribution, required this.total});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tiers = [
      (PriorityTier.critical, UrgencyLevel.critical),
      (PriorityTier.high, UrgencyLevel.high),
      (PriorityTier.moderate, UrgencyLevel.moderate),
      (PriorityTier.monitor, UrgencyLevel.readyVerified),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Priority distribution", style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            for (final entry in tiers) ...[
              Builder(builder: (_) {
                final count = distribution[entry.$1] ?? 0;
                final ratio = total == 0 ? 0.0 : count / total;
                final token = UrgencyToken.of(entry.$2, scheme);
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Semantics(
                    label: "${entry.$1.label}: $count requests",
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(entry.$1.label, style: Theme.of(context).textTheme.labelMedium)),
                            Text("$count (${(ratio * 100).round()}%)", style: Theme.of(context).textTheme.labelSmall),
                          ],
                        ),
                        const SizedBox(height: 5),
                        ClipRRect(
                          borderRadius: AppRadius.chip,
                          child: LinearProgressIndicator(
                            value: ratio,
                            minHeight: 10,
                            color: token.color,
                            backgroundColor: scheme.surfaceContainerHighest,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}

class _RecentActivityCard extends StatelessWidget {
  final List<ActivityEntry> logs;
  const _RecentActivityCard({required this.logs});

  IconData _iconFor(ActivityKind kind) => switch (kind) {
        ActivityKind.requestCreated => Icons.add_circle_outline_rounded,
        ActivityKind.requestUpdated => Icons.edit_outlined,
        ActivityKind.requestDeleted => Icons.delete_outline_rounded,
        ActivityKind.statusChanged => Icons.swap_horiz_rounded,
        ActivityKind.gapVerified => Icons.verified_outlined,
        ActivityKind.checklistUpdated => Icons.checklist_rounded,
        ActivityKind.triageCompleted => Icons.psychology_outlined,
        ActivityKind.systemReset => Icons.restart_alt_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Recent activity", style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            if (logs.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Text(
                  "Actions you take on the board, checklists, or triage drills will appear here automatically.",
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              )
            else
              for (final entry in logs)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(_iconFor(entry.kind), size: 16, color: scheme.onSecondaryContainer),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(entry.title, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                            if (entry.detail.isNotEmpty)
                              Text(entry.detail, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(formatShortDate(entry.timestamp), style: Theme.of(context).textTheme.labelSmall),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _DashboardData {
  final List<ReliefRequest> requests;
  final List<ActivityEntry> logs;
  final int triageCount;
  const _DashboardData({required this.requests, required this.logs, required this.triageCount});
}
