import "package:flutter/foundation.dart";
import "package:material_ui/material_ui.dart";
import "../../app_scope.dart";
import "../../core/widgets/empty_state.dart";
import "../../models/activity_entry.dart";
import "../../models/readiness_guide.dart";
import "../../theme/tokens.dart";

class GuidesScreen extends StatefulWidget {
  final ValueListenable<int>? refreshListenable;
  const GuidesScreen({super.key, this.refreshListenable});

  @override
  State<GuidesScreen> createState() => _GuidesScreenState();
}

class _GuidesScreenState extends State<GuidesScreen> {
  late Future<Map<String, List<String>>> _progressFuture;
  late List<ReadinessGuide> _guides;
  String _selectedCategory = "All";

  @override
  void initState() {
    super.initState();
    widget.refreshListenable?.addListener(_onRefreshSignal);
  }

  @override
  void didUpdateWidget(covariant GuidesScreen oldWidget) {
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
    final scope = AppScope.of(context);
    _guides = scope.seed.guides();
    _progressFuture = scope.guides.loadCompletions();
  }

  Future<void> _reload() async {
    final next = AppScope.of(context).guides.loadCompletions();
    setState(() {
      _progressFuture = next;
    });
    await next;
  }

  Future<void> _toggle(ReadinessGuide guide, String itemId, bool done) async {
    final scope = AppScope.of(context);
    await scope.guides.setItemDone(guide.id, itemId, done);
    await scope.activityLog.log(
      kind: ActivityKind.checklistUpdated,
      title: done ? "Completed checklist item" : "Unchecked checklist item",
      detail: guide.title,
    );
    await _reload();
  }

  Future<void> _resetGuide(ReadinessGuide guide) async {
    final scope = AppScope.of(context);
    await scope.guides.resetGuide(guide.id);
    await scope.activityLog.log(
      kind: ActivityKind.checklistUpdated,
      title: "Reset checklist",
      detail: guide.title,
    );
    await _reload();
  }

  Future<void> _resetAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Reset all checklists?"),
        content: const Text("This clears completion marks for all disaster and preparedness checklists."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Reset all")),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final scope = AppScope.of(context);
    await scope.guides.resetAll();
    await scope.activityLog.log(
      kind: ActivityKind.systemReset,
      title: "Reset all checklists",
      detail: "Cleared local guide completions",
    );
    await _reload();
  }

  IconData _iconForCategory(String category) => switch (category) {
        "Floods" => Icons.flood_rounded,
        "Earthquakes" => Icons.public_rounded,
        "Cyclones" => Icons.cyclone_rounded,
        "Fires" => Icons.local_fire_department_rounded,
        _ => Icons.shield_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final categories = ["All", ...{for (final g in _guides) g.category}];

    return FutureBuilder<Map<String, List<String>>>(
      future: _progressFuture,
      builder: (context, snap) {
        if (snap.hasError) {
          return EmptyState(
            icon: Icons.error_outline_rounded,
            title: "Could not load guides",
            message: "Unable to read local checklist progress. Try again.",
            actionLabel: "Retry",
            actionIcon: Icons.refresh_rounded,
            onAction: _reload,
          );
        }
        if (snap.connectionState == ConnectionState.waiting && !snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final progress = snap.data ?? const <String, List<String>>{};
        final totalItems = _guides.fold<int>(0, (s, g) => s + g.items.length);
        final doneItems = _guides.fold<int>(0, (s, g) {
          final done = progress[g.id] ?? const <String>[];
          return s + g.items.where((i) => done.contains(i.id)).length;
        });
        final pct = totalItems == 0 ? 0.0 : doneItems / totalItems;
        final visibleGuides = _selectedCategory == "All"
            ? _guides
            : _guides.where((g) => g.category == _selectedCategory).toList();

        return ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            "Disaster Guides & Checklists",
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: doneItems > 0 ? _resetAll : null,
                          icon: const Icon(Icons.restart_alt_rounded, size: 18),
                          label: const Text("Reset all"),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Educational safety playbooks for Floods, Earthquakes, Cyclones, Fires, and Preparedness.",
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Overall readiness progress", style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: AppSpacing.sm),
                            ClipRRect(
                              borderRadius: AppRadius.chip,
                              child: LinearProgressIndicator(
                                value: pct,
                                minHeight: 10,
                                semanticsLabel: "Overall readiness progress",
                                semanticsValue: "${(pct * 100).round()} percent",
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              "$doneItems / $totalItems checklist items completed (${(pct * 100).round()}%)",
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final c in categories)
                            Padding(
                              padding: const EdgeInsets.only(right: AppSpacing.xs),
                              child: ChoiceChip(
                                avatar: c == "All" ? null : Icon(_iconForCategory(c), size: 16),
                                label: Text(c),
                                selected: _selectedCategory == c,
                                onSelected: (_) => setState(() => _selectedCategory = c),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    for (final g in visibleGuides)
                      _GuideCard(
                        guide: g,
                        icon: _iconForCategory(g.category),
                        completed: progress[g.id] ?? const [],
                        onToggle: _toggle,
                        onReset: () => _resetGuide(g),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _GuideCard extends StatelessWidget {
  final ReadinessGuide guide;
  final IconData icon;
  final List<String> completed;
  final Future<void> Function(ReadinessGuide guide, String itemId, bool done) onToggle;
  final VoidCallback onReset;

  const _GuideCard({
    required this.guide,
    required this.icon,
    required this.completed,
    required this.onToggle,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final doneCount = guide.items.where((i) => completed.contains(i.id)).length;
    final ratio = guide.items.isEmpty ? 0.0 : doneCount / guide.items.length;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: scheme.onSecondaryContainer, size: 22),
        ),
        title: Text(guide.title, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(guide.summary, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: AppRadius.chip,
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 5,
                      semanticsLabel: "${guide.title} checklist completion",
                      semanticsValue: "$doneCount of ${guide.items.length}",
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text("$doneCount/${guide.items.length}", style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
          ],
        ),
        children: [
          for (final item in guide.items)
            CheckboxListTile(
              value: completed.contains(item.id),
              title: Text(item.label),
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (v) => onToggle(guide, item.id, v ?? false),
            ),
          if (doneCount > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
              child: Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onReset,
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text("Reset this checklist"),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
