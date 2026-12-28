import "package:material_ui/material_ui.dart";
import "../../../models/relief_request.dart";
import "../../../models/priority_tier.dart";
import "../../../models/prioritization_engine.dart";
import "../../../theme/app_theme.dart";
import "../../../theme/tokens.dart";
import "../../../theme/urgency_tokens.dart";
import "../../../theme/widgets/urgency_badge.dart";
import "../../../theme/widgets/urgency_card.dart";

class RequestCard extends StatelessWidget {
  final ReliefRequest request;
  final VoidCallback? onTap;
  const RequestCard({super.key, required this.request, this.onTap});

  UrgencyLevel _levelFor(PriorityTier tier) => switch (tier) {
        PriorityTier.critical => UrgencyLevel.critical,
        PriorityTier.high => UrgencyLevel.high,
        PriorityTier.moderate => UrgencyLevel.moderate,
        PriorityTier.monitor => UrgencyLevel.readyVerified,
      };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final level = _levelFor(request.tier);
    final completeness = request.completenessPercent;
    final gaps = request.detectedGaps;

    return UrgencyCard(
      level: level,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(request.title, style: Theme.of(context).textTheme.titleMedium),
                    if (request.personOrFamilyName.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        request.personOrFamilyName,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              UrgencyBadge(level: level, compact: true),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              _MetaChip(icon: Icons.category_outlined, label: request.category),
              _MetaChip(
                icon: Icons.place_outlined,
                label: request.locationLabel.isEmpty ? "Location unknown" : request.locationLabel,
              ),
              _MetaChip(icon: Icons.speed_rounded, label: "Score ${request.urgencyScore}"),
              _MetaChip(icon: Icons.flag_outlined, label: request.status.label),
              if (request.affectedPeople > 0)
                _MetaChip(icon: Icons.groups_outlined, label: "${request.affectedPeople} affected"),
            ],
          ),
          if (request.foodNeed || request.waterNeed || request.shelterNeed || request.medicalUrgency != MedicalUrgency.none) ...[
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                if (request.medicalUrgency != MedicalUrgency.none)
                  _NeedChip(icon: Icons.medical_services_outlined, label: "Med: ${request.medicalUrgency.label}", color: scheme.error),
                if (request.waterNeed)
                  _NeedChip(icon: Icons.water_drop_outlined, label: "Water", color: scheme.secondary),
                if (request.foodNeed)
                  _NeedChip(icon: Icons.restaurant_outlined, label: "Food", color: AppTheme.warning(brightness)),
                if (request.shelterNeed)
                  _NeedChip(icon: Icons.home_outlined, label: "Shelter", color: scheme.tertiary),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text("Completeness", style: Theme.of(context).textTheme.labelSmall),
                        const Spacer(),
                        Text(
                          "$completeness%",
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: completeness >= 80
                                    ? AppTheme.success(brightness)
                                    : completeness >= 50
                                        ? AppTheme.warning(brightness)
                                        : scheme.error,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    ClipRRect(
                      borderRadius: AppRadius.chip,
                      child: LinearProgressIndicator(
                        value: completeness / 100.0,
                        minHeight: 5,
                        semanticsLabel: "Information completeness",
                        semanticsValue: "$completeness percent",
                        color: completeness >= 80
                            ? AppTheme.success(brightness)
                            : completeness >= 50
                                ? AppTheme.warning(brightness)
                                : scheme.error,
                        backgroundColor: scheme.surfaceContainerHighest,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (gaps.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              "Missing info (delays safe decisions):",
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: scheme.error),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                for (final f in gaps)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 3),
                    decoration: BoxDecoration(
                      color: scheme.errorContainer,
                      borderRadius: AppRadius.chip,
                      border: Border.all(color: scheme.error.withValues(alpha: 0.35)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.warning_amber_rounded, size: 13, color: scheme.onErrorContainer),
                        const SizedBox(width: 4),
                        Text(
                          PrioritizationEngine.fieldLabels[f] ?? f,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: scheme.onErrorContainer,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Text(request.recommendedAction, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MetaChip({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 4),
      decoration: BoxDecoration(color: scheme.surfaceContainerHighest, borderRadius: AppRadius.chip),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: scheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}

class _NeedChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _NeedChip({required this.icon, required this.label, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: AppRadius.chip,
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color)),
        ],
      ),
    );
  }
}
