import "priority_tier.dart";

enum RequestStatus { newReport, inReview, ready, resolved }

extension RequestStatusX on RequestStatus {
  String get label => switch (this) {
        RequestStatus.newReport => "Pending review",
        RequestStatus.inReview => "Info needed",
        RequestStatus.ready => "Dispatched / ready",
        RequestStatus.resolved => "Completed",
      };
}

enum MedicalUrgency { none, low, moderate, high, critical }

extension MedicalUrgencyX on MedicalUrgency {
  String get label => switch (this) {
        MedicalUrgency.none => "None reported",
        MedicalUrgency.low => "Low",
        MedicalUrgency.moderate => "Moderate",
        MedicalUrgency.high => "High",
        MedicalUrgency.critical => "Critical",
      };

  int get weight => switch (this) {
        MedicalUrgency.none => 0,
        MedicalUrgency.low => 4,
        MedicalUrgency.moderate => 10,
        MedicalUrgency.high => 18,
        MedicalUrgency.critical => 26,
      };
}

class ReliefRequest {
  final String id;
  final String title;
  final String personOrFamilyName;
  final String category;
  final String locationLabel;
  final String contactInfo;
  final int affectedPeople;
  final int severity; // 1-5
  final MedicalUrgency medicalUrgency;
  final bool immediateSafetyRisk;
  final bool vulnerablePeople;
  final bool foodNeed;
  final bool waterNeed;
  final bool shelterNeed;
  final int urgencyScore; // 0-100, computed
  final List<String> missingInfoFields;
  final List<String> verifiedInfoFields;
  final List<String> priorityReasons;
  final RequestStatus status;
  final String recommendedAction;
  final DateTime createdAt;

  const ReliefRequest({
    required this.id,
    required this.title,
    this.personOrFamilyName = "",
    required this.category,
    required this.locationLabel,
    this.contactInfo = "",
    this.affectedPeople = 0,
    required this.severity,
    this.medicalUrgency = MedicalUrgency.none,
    this.immediateSafetyRisk = false,
    this.vulnerablePeople = false,
    this.foodNeed = false,
    this.waterNeed = false,
    this.shelterNeed = false,
    required this.urgencyScore,
    required this.missingInfoFields,
    required this.verifiedInfoFields,
    this.priorityReasons = const [],
    required this.status,
    required this.recommendedAction,
    required this.createdAt,
  });

  PriorityTier get tier => PriorityTierX.fromScore(urgencyScore);

  bool get hasResourceSelection => foodNeed || waterNeed || shelterNeed || medicalUrgency != MedicalUrgency.none;

  /// Detects structured information gaps across location, contact, emergency,
  /// and resource dimensions while preserving explicit `missingInfoFields`.
  List<String> get detectedGaps {
    final gaps = <String>{...missingInfoFields};
    if (locationLabel.trim().isEmpty) gaps.add("location");
    if (contactInfo.trim().isEmpty) gaps.add("contactInfo");
    if (affectedPeople <= 0 && !verifiedInfoFields.contains("headcount")) {
      gaps.add("headcount");
    }
    if (!hasResourceSelection && missingInfoFields.isNotEmpty) {
      gaps.add("resourceRequirements");
    }
    return gaps.toList();
  }

  bool get hasInfoGaps => missingInfoFields.isNotEmpty || locationLabel.trim().isEmpty || contactInfo.trim().isEmpty;

  /// Information completeness score from 0 to 100 across 6 core checkpoints.
  int get completenessPercent {
    var filled = 0;
    const total = 6;
    if (locationLabel.trim().isNotEmpty) filled++;
    if (contactInfo.trim().isNotEmpty) filled++;
    if (affectedPeople > 0 || verifiedInfoFields.contains("headcount")) filled++;
    if (personOrFamilyName.trim().isNotEmpty) filled++;
    if (hasResourceSelection) filled++;
    if (missingInfoFields.isEmpty) filled++;
    return ((filled / total) * 100).round();
  }

  /// Validates request fields and returns field-key -> error message map.
  Map<String, String> validate() {
    final errors = <String, String>{};
    if (title.trim().isEmpty) {
      errors["title"] = "Title is required.";
    } else if (title.trim().length < 4) {
      errors["title"] = "Provide at least 4 characters for the request title.";
    }
    if (affectedPeople < 0) {
      errors["affectedPeople"] = "Affected people count cannot be negative.";
    } else if (affectedPeople > 100000) {
      errors["affectedPeople"] = "Affected people count exceeds maximum (100,000).";
    }
    if (severity < 1 || severity > 5) {
      errors["severity"] = "Severity must be between 1 and 5.";
    }
    if (contactInfo.trim().isNotEmpty && contactInfo.trim().length < 5) {
      errors["contactInfo"] = "Enter a valid phone number, radio channel, or contact note.";
    }
    return errors;
  }

  ReliefRequest copyWith({
    String? title,
    String? personOrFamilyName,
    String? category,
    String? locationLabel,
    String? contactInfo,
    int? affectedPeople,
    int? severity,
    MedicalUrgency? medicalUrgency,
    bool? immediateSafetyRisk,
    bool? vulnerablePeople,
    bool? foodNeed,
    bool? waterNeed,
    bool? shelterNeed,
    int? urgencyScore,
    List<String>? missingInfoFields,
    List<String>? verifiedInfoFields,
    List<String>? priorityReasons,
    RequestStatus? status,
    String? recommendedAction,
    DateTime? createdAt,
  }) {
    return ReliefRequest(
      id: id,
      title: title ?? this.title,
      personOrFamilyName: personOrFamilyName ?? this.personOrFamilyName,
      category: category ?? this.category,
      locationLabel: locationLabel ?? this.locationLabel,
      contactInfo: contactInfo ?? this.contactInfo,
      affectedPeople: affectedPeople ?? this.affectedPeople,
      severity: severity ?? this.severity,
      medicalUrgency: medicalUrgency ?? this.medicalUrgency,
      immediateSafetyRisk: immediateSafetyRisk ?? this.immediateSafetyRisk,
      vulnerablePeople: vulnerablePeople ?? this.vulnerablePeople,
      foodNeed: foodNeed ?? this.foodNeed,
      waterNeed: waterNeed ?? this.waterNeed,
      shelterNeed: shelterNeed ?? this.shelterNeed,
      urgencyScore: urgencyScore ?? this.urgencyScore,
      missingInfoFields: missingInfoFields ?? this.missingInfoFields,
      verifiedInfoFields: verifiedInfoFields ?? this.verifiedInfoFields,
      priorityReasons: priorityReasons ?? this.priorityReasons,
      status: status ?? this.status,
      recommendedAction: recommendedAction ?? this.recommendedAction,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        "id": id,
        "title": title,
        "personOrFamilyName": personOrFamilyName,
        "category": category,
        "locationLabel": locationLabel,
        "contactInfo": contactInfo,
        "affectedPeople": affectedPeople,
        "severity": severity,
        "medicalUrgency": medicalUrgency.name,
        "immediateSafetyRisk": immediateSafetyRisk,
        "vulnerablePeople": vulnerablePeople,
        "foodNeed": foodNeed,
        "waterNeed": waterNeed,
        "shelterNeed": shelterNeed,
        "urgencyScore": urgencyScore,
        "missingInfoFields": missingInfoFields,
        "verifiedInfoFields": verifiedInfoFields,
        "priorityReasons": priorityReasons,
        "status": status.name,
        "recommendedAction": recommendedAction,
        "createdAt": createdAt.toIso8601String(),
      };

  factory ReliefRequest.fromMap(Map<String, dynamic> m) => ReliefRequest(
        id: m["id"] as String,
        title: m["title"] as String,
        personOrFamilyName: (m["personOrFamilyName"] as String?) ?? "",
        category: (m["category"] as String?) ?? "General",
        locationLabel: (m["locationLabel"] as String?) ?? "",
        contactInfo: (m["contactInfo"] as String?) ?? "",
        affectedPeople: (m["affectedPeople"] as int?) ?? 0,
        severity: (m["severity"] as int?) ?? 1,
        medicalUrgency: MedicalUrgency.values.firstWhere(
          (e) => e.name == m["medicalUrgency"],
          orElse: () => MedicalUrgency.none,
        ),
        immediateSafetyRisk: (m["immediateSafetyRisk"] as bool?) ?? false,
        vulnerablePeople: (m["vulnerablePeople"] as bool?) ?? false,
        foodNeed: (m["foodNeed"] as bool?) ?? false,
        waterNeed: (m["waterNeed"] as bool?) ?? false,
        shelterNeed: (m["shelterNeed"] as bool?) ?? false,
        urgencyScore: (m["urgencyScore"] as int?) ?? 0,
        missingInfoFields: List<String>.from((m["missingInfoFields"] as List?) ?? const []),
        verifiedInfoFields: List<String>.from((m["verifiedInfoFields"] as List?) ?? const []),
        priorityReasons: List<String>.from((m["priorityReasons"] as List?) ?? const []),
        status: RequestStatus.values.firstWhere((e) => e.name == m["status"], orElse: () => RequestStatus.newReport),
        recommendedAction: (m["recommendedAction"] as String?) ?? "",
        createdAt: DateTime.parse(m["createdAt"] as String),
      );
}
