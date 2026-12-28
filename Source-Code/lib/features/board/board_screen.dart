import "package:flutter/foundation.dart";
import "package:material_ui/material_ui.dart";
import "../../app_scope.dart";
import "../../core/widgets/empty_state.dart";
import "../../core/widgets/metric_tile.dart";
import "../../models/relief_request.dart";
import "../../models/priority_tier.dart";
import "../../models/prioritization_engine.dart";
import "../../theme/app_theme.dart";
import "../../theme/tokens.dart";
import "widgets/request_card.dart";
import "request_detail_sheet.dart";
import "add_request_screen.dart";

enum BoardSort { priority, newest, affectedPeople, completeness }

class BoardScreen extends StatefulWidget {
  final ValueListenable<int>? refreshListenable;
  const BoardScreen({super.key, this.refreshListenable});

  @override
  State<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends State<BoardScreen> {
  late Future<List<ReliefRequest>> _future;
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = "";
  String _category = "All";
  RequestStatus? _statusFilter;
  bool _gapsOnly = false;
  BoardSort _sort = BoardSort.priority;

  bool get _hasActiveFilters =>
      _query.isNotEmpty || _category != "All" || _statusFilter != null || _gapsOnly;

  @override
  void initState() {
    super.initState();
    widget.refreshListenable?.addListener(_onRefreshSignal);
  }

  @override
  void didUpdateWidget(covariant BoardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshListenable != widget.refreshListenable) {
      oldWidget.refreshListenable?.removeListener(_onRefreshSignal);
      widget.refreshListenable?.addListener(_onRefreshSignal);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    widget.refreshListenable?.removeListener(_onRefreshSignal);
    super.dispose();
  }

  void _clearFilters() {
    _searchCtrl.clear();
    setState(() {
      _query = "";
      _category = "All";
      _statusFilter = null;
      _gapsOnly = false;
    });
  }

  void _onRefreshSignal() {
    if (mounted) _reload();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future = AppScope.of(context).requests.list();
  }

  Future<void> _reload() async {
    final next = AppScope.of(context).requests.list();
    setState(() {
      _future = next;
    });
    await next;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    return FutureBuilder<List<ReliefRequest>>(
      future: _future,
      builder: (context, snap) {
        if (snap.hasError) {
          return EmptyState(
            icon: Icons.error_outline_rounded,
            title: "Could not load board",
            message: "Unable to read local relief requests. Try again.",
            actionLabel: "Retry",
            actionIcon: Icons.refresh_rounded,
            onAction: _reload,
          );
        }
        if (snap.connectionState == ConnectionState.waiting && !snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final all = snap.data ?? const <ReliefRequest>[];
        final categorySet = <String>{"All"};
        var critical = 0;
        var gaps = 0;
        var ready = 0;
        for (final r in all) {
          categorySet.add(r.category);
          if (r.tier == PriorityTier.critical) critical++;
          if (r.hasInfoGaps) gaps++;
          if (r.status == RequestStatus.ready) ready++;
        }
        final categories = categorySet.toList();
        final filtered = _applyFilters(all);

        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () async {
              final created = await Navigator.of(context).push<ReliefRequest>(
                MaterialPageRoute(builder: (_) => const AddRequestScreen()),
              );
              if (created != null) await _reload();
            },
            icon: const Icon(Icons.add),
            label: const Text("Add request"),
          ),
          body: RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 96),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Relief Prioritization Board", style: Theme.of(context).textTheme.headlineSmall),
                        const SizedBox(height: 2),
                        Text(
                          "Sort by urgency, surface information gaps, and act safely.",
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: MetricTile(
                                label: "Critical",
                                value: "$critical",
                                icon: Icons.error_outline_rounded,
                                color: scheme.error,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: MetricTile(
                                label: "Info gaps",
                                value: "$gaps",
                                icon: Icons.help_outline_rounded,
                                color: scheme.tertiary,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: MetricTile(
                                label: "Ready",
                                value: "$ready",
                                icon: Icons.verified_outlined,
                                color: AppTheme.success(brightness),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextField(
                          controller: _searchCtrl,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search),
                            hintText: "Search title, family, location, category...",
                            labelText: "Search requests",
                            suffixIcon: _query.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: "Clear search",
                                    icon: const Icon(Icons.clear_rounded),
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      setState(() => _query = "");
                                    },
                                  ),
                          ),
                          onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Semantics(
                          label: "Category filters",
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (final c in categories)
                                  Padding(
                                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                                    child: ChoiceChip(
                                      label: Text(c),
                                      selected: _category == c,
                                      onSelected: (_) => setState(() => _category = c),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            FilterChip(
                              avatar: const Icon(Icons.report_gmailerrorred_rounded, size: 18),
                              label: const Text("Information gaps only"),
                              selected: _gapsOnly,
                              onSelected: (v) => setState(() => _gapsOnly = v),
                            ),
                            DropdownButton<RequestStatus?>(
                              value: _statusFilter,
                              underline: const SizedBox.shrink(),
                              onChanged: (v) => setState(() => _statusFilter = v),
                              items: [
                                const DropdownMenuItem<RequestStatus?>(value: null, child: Text("Status: All")),
                                for (final st in RequestStatus.values)
                                  DropdownMenuItem<RequestStatus?>(value: st, child: Text("Status: ${st.label}")),
                              ],
                            ),
                            DropdownButton<BoardSort>(
                              value: _sort,
                              underline: const SizedBox.shrink(),
                              onChanged: (v) => setState(() => _sort = v ?? BoardSort.priority),
                              items: const [
                                DropdownMenuItem(value: BoardSort.priority, child: Text("Sort: Priority")),
                                DropdownMenuItem(value: BoardSort.newest, child: Text("Sort: Newest")),
                                DropdownMenuItem(value: BoardSort.affectedPeople, child: Text("Sort: Most affected")),
                                DropdownMenuItem(value: BoardSort.completeness, child: Text("Sort: Least complete")),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        if (filtered.isEmpty)
                          EmptyState(
                            icon: Icons.inbox_outlined,
                            title: all.isEmpty ? "No relief requests yet" : "No matching requests",
                            message: all.isEmpty
                                ? "Add a relief request to begin prioritization and gap checks."
                                : "Clear search or adjust category, status, and gap filters to see all requests.",
                            actionLabel: (all.isNotEmpty && _hasActiveFilters) ? "Clear filters" : null,
                            onAction: (all.isNotEmpty && _hasActiveFilters) ? _clearFilters : null,
                          )
                        else if (_sort == BoardSort.priority)
                          ..._buildGrouped(filtered)
                        else
                          ...filtered.map(_buildCard),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          PrioritizationEngine.decisionSupportDisclaimer,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<ReliefRequest> _applyFilters(List<ReliefRequest> all) {
    final list = all.where((r) {
      final q = _query.isEmpty ||
          r.title.toLowerCase().contains(_query) ||
          r.personOrFamilyName.toLowerCase().contains(_query) ||
          r.locationLabel.toLowerCase().contains(_query) ||
          r.category.toLowerCase().contains(_query);
      final cat = _category == "All" || r.category == _category;
      final st = _statusFilter == null || r.status == _statusFilter;
      final gap = !_gapsOnly || r.hasInfoGaps;
      return q && cat && st && gap;
    }).toList();

    list.sort((a, b) => switch (_sort) {
          BoardSort.priority => _comparePriority(a, b),
          BoardSort.newest => b.createdAt.compareTo(a.createdAt),
          BoardSort.affectedPeople => b.affectedPeople.compareTo(a.affectedPeople),
          BoardSort.completeness => a.completenessPercent.compareTo(b.completenessPercent),
        });
    return list;
  }

  int _comparePriority(ReliefRequest a, ReliefRequest b) {
    final tierCmp = _tierRank(a.tier).compareTo(_tierRank(b.tier));
    if (tierCmp != 0) return tierCmp;
    return b.urgencyScore.compareTo(a.urgencyScore);
  }

  int _tierRank(PriorityTier t) => switch (t) {
        PriorityTier.critical => 0,
        PriorityTier.high => 1,
        PriorityTier.moderate => 2,
        PriorityTier.monitor => 3,
      };

  Widget _buildCard(ReliefRequest r) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: RequestCard(
        request: r,
        onTap: () async {
          final updated = await showModalBottomSheet<ReliefRequest>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            builder: (_) => RequestDetailSheet(request: r),
          );
          if (updated != null) {
            await _reload();
          }
        },
      ),
    );
  }

  List<Widget> _buildGrouped(List<ReliefRequest> items) {
    final groups = <PriorityTier, List<ReliefRequest>>{};
    for (final r in items) {
      groups.putIfAbsent(r.tier, () => []).add(r);
    }
    const order = [PriorityTier.critical, PriorityTier.high, PriorityTier.moderate, PriorityTier.monitor];
    final widgets = <Widget>[];
    for (final tier in order) {
      final bucket = groups[tier];
      if (bucket == null || bucket.isEmpty) continue;
      widgets.add(Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.xs, top: AppSpacing.xs),
        child: Text(
          "${tier.label.toUpperCase()} (${bucket.length})",
          style: Theme.of(context).textTheme.labelLarge,
        ),
      ));
      for (final r in bucket) {
        widgets.add(_buildCard(r));
      }
    }
    return widgets;
  }
}
