import "../models/priority_tier.dart";
import "../models/relief_request.dart";

class ScoringResult {
  final int urgencyScore;
  final PriorityTier tier;
  final List<String> missingCriticalInfo;
  final List<String> cautionFlags;
  final List<String> reasons;
  final int completenessScore;
  final String recommendedAction;

  const ScoringResult({
    required this.urgencyScore,
    required this.tier,
    required this.missingCriticalInfo,
    required this.cautionFlags,
    required this.reasons,
    required this.completenessScore,
    required this.recommendedAction,
  });
}

/// Deterministic prioritization and information-gap risk calculator.
/// Evaluates severity, medical urgency, immediate safety risk, vulnerable people,
/// food/water/shelter needs, affected headcount, and information completeness.
/// Pure function: same input => same output.
class PrioritizationEngine {
  static const String decisionSupportDisclaimer =
      "Automated scores are decision-support estimates only — always confirm with local emergency responders.";

  static const List<String> criticalFields = [
    "accessStatus",
    "headcount",
    "medicalNeed",
    "hazard",
  ];

  static const Map<String, String> fieldLabels = {
    "accessStatus": "Access status",
    "headcount": "Affected headcount",
    "medicalNeed": "Medical need",
    "hazard": "Hazard status",
    "location": "Location",
    "contactInfo": "Contact details",
    "resourceRequirements": "Resource requirements",
  };

  static const Map<String, String> _flagMessages = {
    "accessStatus": "Access status unknown - verify safe entry/exit before dispatch.",
    "headcount": "Headcount missing - people affected may be undercounted.",
    "medicalNeed": "Medical need unknown - screen for injuries or urgent care.",
    "hazard": "Hazard status unknown - check for fire, flood, gas, or structural risk.",
  };

  static ScoringResult evaluate({
    required int severity,
    required List<String> missingInfoFields,
    required List<String> verifiedInfoFields,
    String locationLabel = "",
    String contactInfo = "",
    int affectedPeople = 0,
    MedicalUrgency medicalUrgency = MedicalUrgency.none,
    bool immediateSafetyRisk = false,
    bool vulnerablePeople = false,
    bool foodNeed = false,
    bool waterNeed = false,
    bool shelterNeed = false,
  }) {
    final sev = severity.clamp(1, 5);
    final missing = missingInfoFields.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet();
    final verified = verifiedInfoFields.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet();

    final missingCritical = criticalFields.where((f) => missing.contains(f) && !verified.contains(f)).toList();
    final cautionFlags = <String>[];
    final reasons = <String>[];

    for (final f in missingCritical) {
      cautionFlags.add(_flagMessages[f]!);
    }
    final locationMissing = locationLabel.trim().isEmpty;
    final contactMissing = contactInfo.trim().isEmpty;
    if (locationMissing) {
      cautionFlags.add("Location missing - cannot route responders reliably.");
    }
    if (contactMissing) {
      cautionFlags.add("Contact details missing - follow-up verification may be delayed.");
    }

    // Score components (deterministic, capped at 0..100).
    var score = sev * 14; // 14..70 base severity
    reasons.add("Base severity $sev/5 (+${sev * 14}).");

    if (medicalUrgency != MedicalUrgency.none) {
      final mw = (medicalUrgency.weight * 0.6).round();
      score += mw;
      reasons.add("Medical urgency (${medicalUrgency.label}) (+$mw).");
    }
    if (immediateSafetyRisk) {
      score += 12;
      reasons.add("Immediate safety risk flagged (+12).");
    }
    if (vulnerablePeople) {
      score += 8;
      reasons.add("Vulnerable persons present (+8).");
    }
    final essentialNeeds = <String>[];
    if (foodNeed) essentialNeeds.add("food");
    if (waterNeed) essentialNeeds.add("water");
    if (shelterNeed) essentialNeeds.add("shelter");
    if (essentialNeeds.isNotEmpty) {
      final needPts = essentialNeeds.length * 3;
      score += needPts;
      reasons.add("Essential needs: ${essentialNeeds.join(", ")} (+$needPts).");
    }
    if (affectedPeople >= 20) {
      score += 10;
      reasons.add("Large affected group ($affectedPeople people) (+10).");
    } else if (affectedPeople >= 6) {
      score += 6;
      reasons.add("Multiple households affected ($affectedPeople people) (+6).");
    } else if (affectedPeople > 0) {
      score += 2;
      reasons.add("Affected people reported: $affectedPeople (+2).");
    }

    // Information-gap risk vs. completeness confidence.
    if (missingCritical.isNotEmpty) {
      final gapPts = missingCritical.length * 5;
      score += gapPts;
      reasons.add("${missingCritical.length} critical info gap(s) raise caution (+$gapPts).");
    }
    if (locationMissing) {
      score += 5;
      reasons.add("Missing location raises routing risk (+5).");
    }
    if (missingCritical.isEmpty && !locationMissing) {
      score += 10;
      reasons.add("All critical fields verified (+10 confidence bonus).");
    }

    score = score.clamp(0, 100);
    final tier = PriorityTierX.fromScore(score);
    final recommendedAction = _recommend(tier, missingCritical, locationMissing);

    // Completeness across 5 scoring checkpoints.
    var filled = 0;
    if (!locationMissing) filled++;
    if (!contactMissing) filled++;
    if (affectedPeople > 0 || verified.contains("headcount")) filled++;
    if (missingCritical.isEmpty) filled++;
    if (essentialNeeds.isNotEmpty || medicalUrgency != MedicalUrgency.none) filled++;
    final completenessScore = ((filled / 5) * 100).round();

    return ScoringResult(
      urgencyScore: score,
      tier: tier,
      missingCriticalInfo: missingCritical,
      cautionFlags: cautionFlags,
      reasons: reasons,
      completenessScore: completenessScore,
      recommendedAction: recommendedAction,
    );
  }

  static String _recommend(PriorityTier tier, List<String> missingCritical, bool locationMissing) {
    if (locationMissing) return "Hold dispatch until location is confirmed; request precise location now.";
    if (missingCritical.isNotEmpty) {
      return "Collect missing critical info (${missingCritical.join(", ")}) before dispatch.";
    }
    switch (tier) {
      case PriorityTier.critical:
        return "Escalate immediately to emergency responders with full verified details.";
      case PriorityTier.high:
        return "Prioritize next available response team.";
      case PriorityTier.moderate:
        return "Schedule response and continue monitoring.";
      case PriorityTier.monitor:
        return "Monitor and reassess if conditions change.";
    }
  }

  /// Applies scoring to a request, returning an updated immutable copy.
  static ReliefRequest applyTo(ReliefRequest request) {
    final result = evaluate(
      severity: request.severity,
      missingInfoFields: request.missingInfoFields,
      verifiedInfoFields: request.verifiedInfoFields,
      locationLabel: request.locationLabel,
      contactInfo: request.contactInfo,
      affectedPeople: request.affectedPeople,
      medicalUrgency: request.medicalUrgency,
      immediateSafetyRisk: request.immediateSafetyRisk,
      vulnerablePeople: request.vulnerablePeople,
      foodNeed: request.foodNeed,
      waterNeed: request.waterNeed,
      shelterNeed: request.shelterNeed,
    );
    return request.copyWith(
      urgencyScore: result.urgencyScore,
      priorityReasons: result.reasons,
      recommendedAction: result.recommendedAction,
    );
  }
}
