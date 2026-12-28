import "package:flutter_test/flutter_test.dart";
import "package:needora/models/relief_request.dart";
import "package:needora/models/prioritization_engine.dart";
import "package:needora/models/priority_tier.dart";

void main() {
  group("ReliefRequest validation & info gap detection", () {
    test("validate flags empty title, negative count, and short contact", () {
      final r = ReliefRequest(
        id: "r1",
        title: " ",
        category: "Medical",
        locationLabel: "",
        contactInfo: "12",
        affectedPeople: -1,
        severity: 6,
        urgencyScore: 0,
        missingInfoFields: const ["hazard"],
        verifiedInfoFields: const [],
        status: RequestStatus.newReport,
        recommendedAction: "",
        createdAt: DateTime(2026, 12, 20),
      );
      final errors = r.validate();
      expect(errors.containsKey("title"), isTrue);
      expect(errors.containsKey("affectedPeople"), isTrue);
      expect(errors.containsKey("severity"), isTrue);
      expect(errors.containsKey("contactInfo"), isTrue);
      expect(r.detectedGaps, containsAll(["location", "hazard", "headcount"]));
      expect(r.completenessPercent, lessThan(40));
    });

    test("complete request scores 100% completeness and produces reasons", () {
      final r = ReliefRequest(
        id: "r2",
        title: "Urgent water and insulin needed",
        personOrFamilyName: "Asha Devi",
        category: "Medical",
        locationLabel: "Ward 4 Clinic",
        contactInfo: "+91-98765-43210",
        affectedPeople: 8,
        severity: 4,
        medicalUrgency: MedicalUrgency.high,
        immediateSafetyRisk: true,
        vulnerablePeople: true,
        waterNeed: true,
        urgencyScore: 0,
        missingInfoFields: const [],
        verifiedInfoFields: const ["accessStatus", "headcount", "medicalNeed", "hazard"],
        status: RequestStatus.newReport,
        recommendedAction: "",
        createdAt: DateTime(2026, 12, 20),
      );
      expect(r.validate(), isEmpty);
      expect(r.completenessPercent, 100);
      final scored = PrioritizationEngine.applyTo(r);
      expect(scored.priorityReasons, isNotEmpty);
      expect(scored.tier, PriorityTier.critical);
    });
  });
}
