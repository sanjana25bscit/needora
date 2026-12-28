import "package:material_ui/material_ui.dart";
import "../../app_scope.dart";
import "../../models/activity_entry.dart";
import "../../models/relief_request.dart";
import "../../models/priority_tier.dart";
import "../../models/prioritization_engine.dart";
import "../../theme/tokens.dart";
import "../../theme/urgency_tokens.dart";
import "../../theme/widgets/urgency_badge.dart";
import "add_request_screen.dart";

class RequestDetailSheet extends StatefulWidget {
  final ReliefRequest request;
  const RequestDetailSheet({super.key, required this.request});

  @override
  State<RequestDetailSheet> createState() => _RequestDetailSheetState();
}

class _RequestDetailSheetState extends State<RequestDetailSheet> {
  late ReliefRequest _req;
  late List<String> _missing;
  late List<String> _verified;
  late RequestStatus _status;
  late PriorityTier _tier;
  final _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    _req = widget.request;
    _missing = List<String>.from(_req.missingInfoFields);
    _verified = List<String>.from(_req.verifiedInfoFields);
    _status = _req.status;
    _tier = _req.tier;
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  UrgencyLevel _levelFor(PriorityTier tier) => switch (tier) {
        PriorityTier.critical => UrgencyLevel.critical,
        PriorityTier.high => UrgencyLevel.high,
        PriorityTier.moderate => UrgencyLevel.moderate,
        PriorityTier.monitor => UrgencyLevel.readyVerified,
      };

  Future<void> _editFullRequest() async {
    final edited = await Navigator.of(context).push<ReliefRequest>(
      MaterialPageRoute(builder: (_) => AddRequestScreen(existing: _req)),
    );
    if (edited != null && mounted) {
      Navigator.of(context).pop(edited);
    }
  }

  Future<void> _deleteRequest() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete relief request?"),
        content: Text("Remove \"${_req.title}\" from the local prioritization board? This cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    final scope = AppScope.of(context);
    await scope.requests.delete(_req.id);
    await scope.activityLog.log(
      kind: ActivityKind.requestDeleted,
      title: "Deleted relief request",
      detail: _req.title,
    );
    if (mounted) Navigator.of(context).pop(_req);
  }

  Future<void> _save() async {
    final note = _note.text.trim();
    final verified = List<String>.from(_verified);
    if (note.isNotEmpty) {
      verified.add("note:${DateTime.now().millisecondsSinceEpoch}:$note");
    }
    final statusChanged = _status != _req.status;
    final gapsClosed = _req.missingInfoFields.length - _missing.length;

    final base = _req.copyWith(
      missingInfoFields: _missing,
      verifiedInfoFields: verified,
      status: _status,
    );
    final scored = PrioritizationEngine.applyTo(base);
    final int finalScore;
    final String finalAction;
    if (_tier != scored.tier) {
      finalScore = switch (_tier) {
        PriorityTier.critical => scored.urgencyScore < 75 ? 80 : scored.urgencyScore,
        PriorityTier.high => 62,
        PriorityTier.moderate => 38,
        PriorityTier.monitor => 15,
      };
      finalAction = "[Manual tier: ${_tier.label}] ${scored.recommendedAction}";
    } else {
      finalScore = scored.urgencyScore;
      finalAction = scored.recommendedAction;
    }
    final updated = scored.copyWith(urgencyScore: finalScore, recommendedAction: finalAction);

    final scope = AppScope.of(context);
    await scope.requests.upsert(updated);
    await scope.activityLog.log(
      kind: gapsClosed > 0
          ? ActivityKind.gapVerified
          : statusChanged
              ? ActivityKind.statusChanged
              : ActivityKind.requestUpdated,
      title: gapsClosed > 0
          ? "Verified $gapsClosed info gap(s)"
          : statusChanged
              ? "Status changed to ${_status.label}"
              : "Updated request details",
      detail: updated.title,
    );
    if (mounted) Navigator.of(context).pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final preview = PrioritizationEngine.evaluate(
      severity: _req.severity,
      missingInfoFields: _missing,
      verifiedInfoFields: _verified,
      locationLabel: _req.locationLabel,
      contactInfo: _req.contactInfo,
      affectedPeople: _req.affectedPeople,
      medicalUrgency: _req.medicalUrgency,
      immediateSafetyRisk: _req.immediateSafetyRisk,
      vulnerablePeople: _req.vulnerablePeople,
      foodNeed: _req.foodNeed,
      waterNeed: _req.waterNeed,
      shelterNeed: _req.shelterNeed,
    );
    final needs = <String>[
      if (_req.foodNeed) "Food",
      if (_req.waterNeed) "Water",
      if (_req.shelterNeed) "Shelter",
      if (_req.medicalUrgency != MedicalUrgency.none) "Medical (${_req.medicalUrgency.label})",
    ];

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.92,
      minChildSize: 0.5,
      maxChildSize: 0.96,
      builder: (context, controller) {
        return Material(
          color: scheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: ListView(
            controller: controller,
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: scheme.outlineVariant, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(_req.title, style: Theme.of(context).textTheme.titleLarge)),
                  const SizedBox(width: AppSpacing.xs),
                  UrgencyBadge(level: _levelFor(preview.tier)),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                "${_req.category} • ${_req.locationLabel.isEmpty ? "Location unknown" : _req.locationLabel}",
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  OutlinedButton.icon(
                    onPressed: _editFullRequest,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text("Edit request"),
                  ),
                  OutlinedButton.icon(
                    onPressed: _deleteRequest,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: scheme.error,
                      side: BorderSide(color: scheme.error.withValues(alpha: 0.5)),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: const Text("Delete request"),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              const _Section(title: "Request context"),
              if (_req.personOrFamilyName.isNotEmpty)
                _InfoRow(label: "Person / family", value: _req.personOrFamilyName),
              _InfoRow(label: "Contact", value: _req.contactInfo.isEmpty ? "Not provided" : _req.contactInfo),
              _InfoRow(label: "Affected people", value: _req.affectedPeople > 0 ? "${_req.affectedPeople}" : "Unknown"),
              _InfoRow(label: "Needs", value: needs.isEmpty ? "Not specified" : needs.join(", ")),
              _InfoRow(label: "Severity", value: "${_req.severity}/5"),
              _InfoRow(label: "Urgency score", value: "${preview.urgencyScore} / 100"),
              _InfoRow(label: "Tier (live)", value: preview.tier.label),
              _InfoRow(label: "Completeness", value: "${preview.completenessScore}%"),
              _InfoRow(label: "Recommended", value: preview.recommendedAction),
              const SizedBox(height: AppSpacing.md),
              const _Section(title: "Why this priority was assigned"),
              for (final reason in preview.reasons)
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text("• $reason", style: Theme.of(context).textTheme.bodySmall),
                ),
              const SizedBox(height: 4),
              Text(
                PrioritizationEngine.decisionSupportDisclaimer,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: AppSpacing.md),
              const _Section(title: "Verified facts"),
              if (_verified.where((e) => !e.startsWith("note:")).isEmpty)
                Text("No verified facts yet.", style: Theme.of(context).textTheme.bodySmall)
              else
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final v in _verified.where((e) => !e.startsWith("note:")))
                      Chip(
                        label: Text(PrioritizationEngine.fieldLabels[v] ?? v),
                        avatar: const Icon(Icons.verified_rounded, size: 16),
                      ),
                  ],
                ),
              const SizedBox(height: AppSpacing.md),
              const _Section(title: "Missing information checklist"),
              if (_missing.isEmpty)
                Text("No missing information. Ready for safer action.", style: Theme.of(context).textTheme.bodySmall)
              else
                ..._missing.map(
                  (f) => CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: false,
                    title: Text(PrioritizationEngine.fieldLabels[f] ?? f),
                    subtitle: const Text("Mark as verified"),
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: (_) {
                      setState(() {
                        _missing.remove(f);
                        _verified.add(f);
                      });
                    },
                  ),
                ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _note,
                decoration: const InputDecoration(
                  labelText: "Verification note (optional)",
                  hintText: "Add context / who confirmed",
                ),
                maxLines: 2,
              ),
              const SizedBox(height: AppSpacing.md),
              const _Section(title: "Hazard / safety cautions"),
              if (preview.cautionFlags.isEmpty)
                Text("No active caution flags.", style: Theme.of(context).textTheme.bodySmall)
              else
                ...preview.cautionFlags.map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.warning_amber_rounded, color: scheme.error, size: 18),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(child: Text(c, style: Theme.of(context).textTheme.bodySmall)),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              const _Section(title: "Adjust status & priority"),
              DropdownButtonFormField<RequestStatus>(
                initialValue: _status,
                decoration: const InputDecoration(labelText: "Status"),
                items: RequestStatus.values
                    .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                    .toList(),
                onChanged: (v) => setState(() => _status = v ?? _status),
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<PriorityTier>(
                initialValue: _tier,
                decoration: const InputDecoration(labelText: "Priority tier (manual override)"),
                items: PriorityTier.values
                    .map((t) => DropdownMenuItem(value: t, child: Text(t.label)))
                    .toList(),
                onChanged: (v) => setState(() => _tier = v ?? _tier),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(onPressed: _save, icon: const Icon(Icons.save_rounded), label: const Text("Save changes")),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: const Text("Cancel")),
            ],
          ),
        );
      },
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  const _Section({required this.title});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      );
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 360) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.labelMedium),
                  const SizedBox(height: 2),
                  Text(value, style: Theme.of(context).textTheme.bodyMedium),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 140, child: Text(label, style: Theme.of(context).textTheme.labelMedium)),
                Expanded(child: Text(value, style: Theme.of(context).textTheme.bodyMedium)),
              ],
            );
          },
        ),
      );
}
