import "package:material_ui/material_ui.dart";
import "../../app_scope.dart";
import "../../models/activity_entry.dart";
import "../../models/relief_request.dart";
import "../../models/priority_tier.dart";
import "../../models/prioritization_engine.dart";
import "../../theme/tokens.dart";
import "../../theme/urgency_tokens.dart";
import "../../theme/widgets/urgency_badge.dart";

/// Create or edit a relief request with live scoring, validation, and gap detection.
class AddRequestScreen extends StatefulWidget {
  final ReliefRequest? existing;
  const AddRequestScreen({super.key, this.existing});

  @override
  State<AddRequestScreen> createState() => _AddRequestScreenState();
}

class _AddRequestScreenState extends State<AddRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _person;
  late final TextEditingController _location;
  late final TextEditingController _contact;
  late final TextEditingController _affected;
  late final TextEditingController _notes;
  late String _category;
  late int _severity;
  late MedicalUrgency _medicalUrgency;
  late bool _immediateSafetyRisk;
  late bool _vulnerablePeople;
  late bool _foodNeed;
  late bool _waterNeed;
  late bool _shelterNeed;

  late bool _accessUnknown;
  late bool _headcountUnknown;
  late bool _medicalUnknown;
  late bool _hazardUnknown;
  bool _dirty = false;
  bool _saving = false;

  static const _categories = [
    "Medical",
    "Water & Sanitation",
    "Shelter",
    "Power/Access",
    "Vulnerable Group",
    "Food",
    "Other",
  ];

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _title = TextEditingController(text: e?.title ?? "");
    _person = TextEditingController(text: e?.personOrFamilyName ?? "");
    _location = TextEditingController(text: e?.locationLabel ?? "");
    _contact = TextEditingController(text: e?.contactInfo ?? "");
    _affected = TextEditingController(text: (e != null && e.affectedPeople > 0) ? "${e.affectedPeople}" : "");
    _notes = TextEditingController();
    _category = (e != null && _categories.contains(e.category)) ? e.category : "Medical";
    _severity = e?.severity ?? 3;
    _medicalUrgency = e?.medicalUrgency ?? MedicalUrgency.none;
    _immediateSafetyRisk = e?.immediateSafetyRisk ?? false;
    _vulnerablePeople = e?.vulnerablePeople ?? false;
    _foodNeed = e?.foodNeed ?? false;
    _waterNeed = e?.waterNeed ?? false;
    _shelterNeed = e?.shelterNeed ?? false;

    if (e != null) {
      _accessUnknown = e.missingInfoFields.contains("accessStatus");
      _headcountUnknown = e.missingInfoFields.contains("headcount");
      _medicalUnknown = e.missingInfoFields.contains("medicalNeed");
      _hazardUnknown = e.missingInfoFields.contains("hazard");
    } else {
      _accessUnknown = true;
      _headcountUnknown = true;
      _medicalUnknown = true;
      _hazardUnknown = true;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _person.dispose();
    _location.dispose();
    _contact.dispose();
    _affected.dispose();
    _notes.dispose();
    super.dispose();
  }

  int get _affectedCount => int.tryParse(_affected.text.trim()) ?? 0;

  List<String> get _missing {
    final m = <String>[];
    if (_accessUnknown) m.add("accessStatus");
    if (_headcountUnknown) m.add("headcount");
    if (_medicalUnknown) m.add("medicalNeed");
    if (_hazardUnknown) m.add("hazard");
    return m;
  }

  List<String> get _verified {
    final v = <String>[];
    if (!_accessUnknown) v.add("accessStatus");
    if (!_headcountUnknown) v.add("headcount");
    if (!_medicalUnknown) v.add("medicalNeed");
    if (!_hazardUnknown) v.add("hazard");
    if (widget.existing != null) {
      v.addAll(widget.existing!.verifiedInfoFields.where((e) => e.startsWith("note:")));
    }
    return v;
  }

  UrgencyLevel _levelFor(PriorityTier tier) => switch (tier) {
        PriorityTier.critical => UrgencyLevel.critical,
        PriorityTier.high => UrgencyLevel.high,
        PriorityTier.moderate => UrgencyLevel.moderate,
        PriorityTier.monitor => UrgencyLevel.readyVerified,
      };

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fix the highlighted fields before saving.")),
      );
      return;
    }
    setState(() => _saving = true);
    final now = DateTime.now();
    final base = ReliefRequest(
      id: widget.existing?.id ?? "rr-${now.millisecondsSinceEpoch}",
      title: _title.text.trim(),
      personOrFamilyName: _person.text.trim(),
      category: _category,
      locationLabel: _location.text.trim(),
      contactInfo: _contact.text.trim(),
      affectedPeople: _affectedCount,
      severity: _severity,
      medicalUrgency: _medicalUrgency,
      immediateSafetyRisk: _immediateSafetyRisk,
      vulnerablePeople: _vulnerablePeople,
      foodNeed: _foodNeed,
      waterNeed: _waterNeed,
      shelterNeed: _shelterNeed,
      urgencyScore: 0,
      missingInfoFields: _missing,
      verifiedInfoFields: _verified,
      status: widget.existing?.status ?? RequestStatus.newReport,
      recommendedAction: "",
      createdAt: widget.existing?.createdAt ?? now,
    );
    final scored = PrioritizationEngine.applyTo(base);
    final verified = List<String>.from(scored.verifiedInfoFields);
    final note = _notes.text.trim();
    if (note.isNotEmpty) verified.add("note:${now.millisecondsSinceEpoch}:$note");
    final finalReq = scored.copyWith(verifiedInfoFields: verified);

    final scope = AppScope.of(context);
    await scope.requests.upsert(finalReq);
    await scope.activityLog.log(
      kind: _isEditing ? ActivityKind.requestUpdated : ActivityKind.requestCreated,
      title: _isEditing ? "Updated request" : "Added relief request",
      detail: "${finalReq.title} (${finalReq.tier.label}, score ${finalReq.urgencyScore})",
      timestamp: now,
    );
    if (mounted) {
      _dirty = false;
      Navigator.of(context).pop(finalReq);
    }
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Discard unsaved changes?"),
        content: const Text("You have unsaved edits on this relief request."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Keep editing")),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Discard")),
        ],
      ),
    );
    if (discard == true && mounted) {
      setState(() => _dirty = false);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = PrioritizationEngine.evaluate(
      severity: _severity,
      missingInfoFields: _missing,
      verifiedInfoFields: _verified,
      locationLabel: _location.text.trim(),
      contactInfo: _contact.text.trim(),
      affectedPeople: _affectedCount,
      medicalUrgency: _medicalUrgency,
      immediateSafetyRisk: _immediateSafetyRisk,
      vulnerablePeople: _vulnerablePeople,
      foodNeed: _foodNeed,
      waterNeed: _waterNeed,
      shelterNeed: _shelterNeed,
    );
    final scheme = Theme.of(context).colorScheme;

    return PopScope(
      canPop: !_dirty || _saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
      appBar: AppBar(title: Text(_isEditing ? "Edit relief request" : "Add relief request")),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 780),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _title,
                        decoration: const InputDecoration(
                          labelText: "Title *",
                          hintText: "Short description of relief need",
                        ),
                        validator: (v) {
                          final t = (v ?? "").trim();
                          if (t.isEmpty) return "Title is required";
                          if (t.length < 4) return "Enter at least 4 characters";
                          return null;
                        },
                        onChanged: (_) => setState(() => _dirty = true),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _person,
                        decoration: const InputDecoration(
                          labelText: "Person or family name",
                          hintText: "Optional contact name or group",
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                        onChanged: (_) => setState(() => _dirty = true),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      DropdownButtonFormField<String>(
                        initialValue: _category,
                        decoration: const InputDecoration(labelText: "Emergency category"),
                        items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                        onChanged: (v) => setState(() {
                          _category = v ?? _category;
                          _dirty = true;
                        }),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _location,
                        decoration: const InputDecoration(
                          labelText: "Location (known detail)",
                          hintText: "Area / shelter / landmark",
                          prefixIcon: Icon(Icons.place_outlined),
                        ),
                        onChanged: (_) => setState(() => _dirty = true),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _contact,
                              decoration: const InputDecoration(
                                labelText: "Contact details",
                                hintText: "Phone / radio / desk",
                                prefixIcon: Icon(Icons.call_outlined),
                              ),
                              validator: (v) {
                                final t = (v ?? "").trim();
                                if (t.isNotEmpty && t.length < 5) return "Enter at least 5 characters";
                                return null;
                              },
                              onChanged: (_) => setState(() => _dirty = true),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          SizedBox(
                            width: 140,
                            child: TextFormField(
                              controller: _affected,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: "Affected count",
                                hintText: "e.g. 4",
                              ),
                              validator: (v) {
                                final t = (v ?? "").trim();
                                if (t.isEmpty) return null;
                                final n = int.tryParse(t);
                                if (n == null || n < 0) return "Invalid count";
                                if (n > 100000) return "Max 100,000";
                                return null;
                              },
                              onChanged: (v) => setState(() {
                                _dirty = true;
                                final parsed = int.tryParse(v.trim());
                                if (parsed != null && parsed > 0) {
                                  _headcountUnknown = false;
                                }
                              }),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      DropdownButtonFormField<MedicalUrgency>(
                        initialValue: _medicalUrgency,
                        decoration: const InputDecoration(labelText: "Medical urgency"),
                        items: MedicalUrgency.values
                            .map((m) => DropdownMenuItem(value: m, child: Text(m.label)))
                            .toList(),
                        onChanged: (v) => setState(() => _medicalUrgency = v ?? _medicalUrgency),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text("Severity: $_severity / 5", style: Theme.of(context).textTheme.titleSmall),
                      Slider(
                        value: _severity.toDouble(),
                        min: 1,
                        max: 5,
                        divisions: 4,
                        label: "$_severity",
                        onChanged: (v) => setState(() => _severity = v.round()),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text("Essential needs & risk factors", style: Theme.of(context).textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          FilterChip(
                            label: const Text("Food needed"),
                            selected: _foodNeed,
                            onSelected: (v) => setState(() => _foodNeed = v),
                          ),
                          FilterChip(
                            label: const Text("Water needed"),
                            selected: _waterNeed,
                            onSelected: (v) => setState(() => _waterNeed = v),
                          ),
                          FilterChip(
                            label: const Text("Shelter needed"),
                            selected: _shelterNeed,
                            onSelected: (v) => setState(() => _shelterNeed = v),
                          ),
                          FilterChip(
                            label: const Text("Immediate safety risk"),
                            selected: _immediateSafetyRisk,
                            onSelected: (v) => setState(() => _immediateSafetyRisk = v),
                          ),
                          FilterChip(
                            label: const Text("Vulnerable persons"),
                            selected: _vulnerablePeople,
                            onSelected: (v) => setState(() => _vulnerablePeople = v),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _notes,
                        decoration: const InputDecoration(
                          labelText: "Known details / notes",
                          hintText: "What is confirmed so far?",
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        "Unknown / unverified fields (check if not confirmed)",
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "Marking fields unknown raises caution so decisions stay safe.",
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _accessUnknown,
                        title: const Text("Access status unknown"),
                        subtitle: const Text("Route/entry not confirmed"),
                        onChanged: (v) => setState(() => _accessUnknown = v ?? true),
                      ),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _headcountUnknown,
                        title: const Text("Headcount unknown"),
                        subtitle: const Text("People affected not confirmed"),
                        onChanged: (v) => setState(() => _headcountUnknown = v ?? true),
                      ),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _medicalUnknown,
                        title: const Text("Medical need unknown"),
                        subtitle: const Text("Injuries/urgent care not confirmed"),
                        onChanged: (v) => setState(() => _medicalUnknown = v ?? true),
                      ),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _hazardUnknown,
                        title: const Text("Hazard unknown"),
                        subtitle: const Text("Fire/flood/gas/structural risk not confirmed"),
                        onChanged: (v) => setState(() => _hazardUnknown = v ?? true),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text("Live priority preview", style: Theme.of(context).textTheme.titleMedium),
                                  const Spacer(),
                                  UrgencyBadge(level: _levelFor(preview.tier)),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text("Urgency score: ${preview.urgencyScore} / 100 • Completeness: ${preview.completenessScore}%"),
                              const SizedBox(height: 4),
                              Text("Tier: ${preview.tier.label}", style: Theme.of(context).textTheme.bodyMedium),
                              const SizedBox(height: AppSpacing.xs),
                              for (final reason in preview.reasons)
                                Text("• $reason", style: Theme.of(context).textTheme.bodySmall),
                              const SizedBox(height: AppSpacing.sm),
                              if (preview.cautionFlags.isEmpty)
                                Text("No information-gap cautions.", style: Theme.of(context).textTheme.bodySmall)
                              else ...[
                                Text(
                                  "Information-gap warnings:",
                                  style: Theme.of(context).textTheme.labelLarge?.copyWith(color: scheme.error),
                                ),
                                const SizedBox(height: 4),
                                for (final f in preview.cautionFlags)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Icon(Icons.warning_amber_rounded, size: 16, color: scheme.error),
                                        const SizedBox(width: 6),
                                        Expanded(child: Text(f, style: Theme.of(context).textTheme.bodySmall)),
                                      ],
                                    ),
                                  ),
                              ],
                              const SizedBox(height: AppSpacing.sm),
                              Text("Recommended: ${preview.recommendedAction}", style: Theme.of(context).textTheme.bodySmall),
                              const SizedBox(height: 6),
                              Text(
                                PrioritizationEngine.decisionSupportDisclaimer,
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      FilledButton.icon(
                        onPressed: _saving ? null : _save,
                        icon: const Icon(Icons.save_rounded),
                        label: Text(_isEditing ? "Update request" : "Save request"),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}
