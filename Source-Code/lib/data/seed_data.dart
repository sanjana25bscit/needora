import "../models/relief_request.dart";
import "../models/readiness_guide.dart";
import "../models/triage.dart";
import "../models/prioritization_engine.dart";

/// Offline seed data for first-launch hydration.
class SeedData {
  static final DateTime _now = DateTime(2026, 12, 20, 9, 0);

  static List<ReliefRequest> reliefRequests() {
    final items = <ReliefRequest>[
      ReliefRequest(
        id: "rr-med-001",
        title: "Insulin needed for diabetic elder",
        personOrFamilyName: "Lakshmi Narayanan",
        category: "Medical",
        locationLabel: "Riverside Shelter, Block B",
        contactInfo: "+91-98400-11201",
        affectedPeople: 2,
        severity: 5,
        medicalUrgency: MedicalUrgency.critical,
        immediateSafetyRisk: false,
        vulnerablePeople: true,
        foodNeed: false,
        waterNeed: true,
        shelterNeed: false,
        urgencyScore: 0,
        missingInfoFields: const ["accessStatus", "headcount"],
        verifiedInfoFields: const ["medicalNeed", "hazard"],
        status: RequestStatus.newReport,
        recommendedAction: "",
        createdAt: _now.subtract(const Duration(hours: 2)),
      ),
      ReliefRequest(
        id: "rr-wash-001",
        title: "No clean drinking water for 12 families",
        personOrFamilyName: "North Ward Residents",
        category: "Water & Sanitation",
        locationLabel: "North Ward Community Hall",
        contactInfo: "+91-98400-22190",
        affectedPeople: 42,
        severity: 4,
        medicalUrgency: MedicalUrgency.moderate,
        immediateSafetyRisk: false,
        vulnerablePeople: true,
        foodNeed: true,
        waterNeed: true,
        shelterNeed: false,
        urgencyScore: 0,
        missingInfoFields: const ["medicalNeed", "hazard"],
        verifiedInfoFields: const ["accessStatus", "headcount"],
        status: RequestStatus.inReview,
        recommendedAction: "",
        createdAt: _now.subtract(const Duration(hours: 5)),
      ),
      ReliefRequest(
        id: "rr-shel-001",
        title: "Roof collapsed after storm, family displaced",
        personOrFamilyName: "Ramesh Kumar Family",
        category: "Shelter",
        locationLabel: "Hilltop Lane, House 14",
        contactInfo: "+91-98400-33045",
        affectedPeople: 6,
        severity: 4,
        medicalUrgency: MedicalUrgency.low,
        immediateSafetyRisk: true,
        vulnerablePeople: true,
        foodNeed: true,
        waterNeed: true,
        shelterNeed: true,
        urgencyScore: 0,
        missingInfoFields: const ["headcount", "medicalNeed"],
        verifiedInfoFields: const ["accessStatus", "hazard"],
        status: RequestStatus.newReport,
        recommendedAction: "",
        createdAt: _now.subtract(const Duration(hours: 1)),
      ),
      ReliefRequest(
        id: "rr-pwr-001",
        title: "Power line down blocking road access",
        personOrFamilyName: "Market Road Ward Office",
        category: "Power/Access",
        locationLabel: "Market Road crossing",
        contactInfo: "",
        affectedPeople: 18,
        severity: 5,
        medicalUrgency: MedicalUrgency.none,
        immediateSafetyRisk: true,
        vulnerablePeople: false,
        foodNeed: false,
        waterNeed: false,
        shelterNeed: false,
        urgencyScore: 0,
        missingInfoFields: const ["headcount"],
        verifiedInfoFields: const ["accessStatus", "hazard", "medicalNeed"],
        status: RequestStatus.inReview,
        recommendedAction: "",
        createdAt: _now.subtract(const Duration(minutes: 45)),
      ),
      ReliefRequest(
        id: "rr-vuln-001",
        title: "Wheelchair user stranded on 2nd floor",
        personOrFamilyName: "Anonymous Caller",
        category: "Vulnerable Group",
        locationLabel: "",
        contactInfo: "",
        affectedPeople: 1,
        severity: 5,
        medicalUrgency: MedicalUrgency.high,
        immediateSafetyRisk: true,
        vulnerablePeople: true,
        foodNeed: false,
        waterNeed: false,
        shelterNeed: false,
        urgencyScore: 0,
        missingInfoFields: const ["accessStatus", "hazard", "medicalNeed"],
        verifiedInfoFields: const ["headcount"],
        status: RequestStatus.newReport,
        recommendedAction: "",
        createdAt: _now.subtract(const Duration(minutes: 30)),
      ),
      ReliefRequest(
        id: "rr-med-002",
        title: "Minor cuts reported, first aid requested",
        personOrFamilyName: "East School Relief Desk",
        category: "Medical",
        locationLabel: "East School Gym",
        contactInfo: "+91-98400-88712",
        affectedPeople: 3,
        severity: 2,
        medicalUrgency: MedicalUrgency.low,
        immediateSafetyRisk: false,
        vulnerablePeople: false,
        foodNeed: false,
        waterNeed: true,
        shelterNeed: false,
        urgencyScore: 0,
        missingInfoFields: const [],
        verifiedInfoFields: const ["accessStatus", "headcount", "medicalNeed", "hazard"],
        status: RequestStatus.ready,
        recommendedAction: "",
        createdAt: _now.subtract(const Duration(days: 1)),
      ),
      ReliefRequest(
        id: "rr-food-001",
        title: "Dry rations delivered to community kitchen",
        personOrFamilyName: "South Lake Relief Center",
        category: "Food",
        locationLabel: "South Lake High School",
        contactInfo: "+91-98400-55410",
        affectedPeople: 25,
        severity: 1,
        medicalUrgency: MedicalUrgency.none,
        immediateSafetyRisk: false,
        vulnerablePeople: false,
        foodNeed: true,
        waterNeed: true,
        shelterNeed: false,
        urgencyScore: 0,
        missingInfoFields: const [],
        verifiedInfoFields: const ["accessStatus", "headcount", "medicalNeed", "hazard"],
        status: RequestStatus.resolved,
        recommendedAction: "",
        createdAt: _now.subtract(const Duration(days: 2)),
      ),
    ];
    return items.map(PrioritizationEngine.applyTo).toList();
  }

  static List<ReadinessGuide> readinessGuides() => const [
    ReadinessGuide(
      id: "guide-flood-1",
      title: "Floods: Prevention & Safe Response",
      kind: GuideKind.prevention,
      category: "Floods",
      summary: "Reduce flood damage before heavy rain and stay safe around moving water.",
      items: [
        ChecklistItem(id: "fl1", label: "Clear drains, gutters, and nearby debris"),
        ChecklistItem(id: "fl2", label: "Move valuables, documents, and chemicals above floor level"),
        ChecklistItem(id: "fl3", label: "Avoid walking or driving through moving floodwater"),
        ChecklistItem(id: "fl4", label: "Verify passable access routes before dispatching help"),
      ],
    ),
    ReadinessGuide(
      id: "guide-quake-1",
      title: "Earthquakes: Drop, Cover & Hold On",
      kind: GuideKind.appropriateAction,
      category: "Earthquakes",
      summary: "Immediate life-safety actions and post-quake structural checks.",
      items: [
        ChecklistItem(id: "eq1", label: "Drop, Cover, and Hold On away from glass and heavy shelves"),
        ChecklistItem(id: "eq2", label: "Expect aftershocks and stay clear of damaged structures"),
        ChecklistItem(id: "eq3", label: "Check for gas leaks and downed power lines before re-entry"),
        ChecklistItem(id: "eq4", label: "Record injuries, headcount, and blocked exits clearly"),
      ],
    ),
    ReadinessGuide(
      id: "guide-cyclone-1",
      title: "Cyclones: High-Wind Readiness",
      kind: GuideKind.readiness,
      category: "Cyclones",
      summary: "Secure shelters, backup lighting, and offline communication ahead of landfall.",
      items: [
        ChecklistItem(id: "cy1", label: "Secure loose outdoor items and reinforce shutters/doors"),
        ChecklistItem(id: "cy2", label: "Charge power banks, flashlights, and backup radios"),
        ChecklistItem(id: "cy3", label: "Identify the nearest cyclone shelter and evacuation route"),
        ChecklistItem(id: "cy4", label: "Store offline emergency contacts for family and ward desk"),
      ],
    ),
    ReadinessGuide(
      id: "guide-fire-1",
      title: "Fires: Evacuation & Hazard Control",
      kind: GuideKind.appropriateAction,
      category: "Fires",
      summary: "Evacuate low under smoke and keep bystanders away from active heat or gas hazards.",
      items: [
        ChecklistItem(id: "fr1", label: "Alert others and exit low below smoke via the nearest safe stair"),
        ChecklistItem(id: "fr2", label: "Never use elevators during a fire or smoke event"),
        ChecklistItem(id: "fr3", label: "Call emergency services and give exact building landmark"),
        ChecklistItem(id: "fr4", label: "Account for everyone at a safe assembly point"),
      ],
    ),
    ReadinessGuide(
      id: "guide-ready-1",
      title: "Emergency Preparedness Kit",
      kind: GuideKind.readiness,
      category: "Preparedness",
      summary: "Essential 72-hour household kit so you can respond quickly and safely.",
      items: [
        ChecklistItem(id: "r1", label: "Water (3-day supply) and non-perishable food"),
        ChecklistItem(id: "r2", label: "First-aid kit and personal medications"),
        ChecklistItem(id: "r3", label: "Flashlight, batteries, whistle, and power bank"),
        ChecklistItem(id: "r4", label: "Copies of IDs, prescriptions, and important documents"),
      ],
    ),
    ReadinessGuide(
      id: "playbook-verify-before-dispatch",
      title: "Verify Before Dispatch",
      kind: GuideKind.appropriateAction,
      category: "Preparedness",
      summary: "Close critical information gaps before sending responders into uncertain conditions.",
      items: [
        ChecklistItem(id: "vb1", label: "Confirm exact location, landmark, and callback contact"),
        ChecklistItem(id: "vb2", label: "Verify headcount and vulnerable persons"),
        ChecklistItem(id: "vb3", label: "Screen for injuries, medications, and urgent care"),
        ChecklistItem(id: "vb4", label: "Confirm access route and record who verified it"),
      ],
    ),
    ReadinessGuide(
      id: "playbook-high-risk-hazard-screening",
      title: "High-Risk Hazard Screening",
      kind: GuideKind.prevention,
      category: "Preparedness",
      summary: "Screen for hazards that change safety or dispatch priority.",
      items: [
        ChecklistItem(id: "hz1", label: "Check for fire, smoke, or gas smell"),
        ChecklistItem(id: "hz2", label: "Check for floodwater, strong current, or contamination"),
        ChecklistItem(id: "hz3", label: "Check for structural collapse or downed power lines"),
        ChecklistItem(id: "hz4", label: "Flag unknown hazards as caution — do not assume safe"),
      ],
    ),
  ];

  static List<TriageScenario> triageScenarios() => const [
    TriageScenario(
      id: "scn-1",
      title: "Flooded street report",
      situation:
          "A caller reports water rising on a street. They mention two families but are unsure if anyone is injured and do not know if the road is passable.",
      choices: [
        TriageChoice(
          id: "c1",
          label: "Dispatch immediately without asking more questions",
          isAppropriate: false,
          feedback:
              "Unsafe assumption: missing access, medical, and headcount info can send responders into danger or to the wrong need.",
        ),
        TriageChoice(
          id: "c2",
          label: "Confirm location, headcount, medical need, and access status, then prioritize",
          isAppropriate: true,
          feedback:
              "Appropriate: verifies critical fields before dispatch and reduces information-gap risk.",
        ),
        TriageChoice(
          id: "c3",
          label: "Mark as low priority because no injuries were mentioned",
          isAppropriate: false,
          feedback:
              "Unsafe assumption: 'not mentioned' is not 'none'. Medical need is unknown and must be checked.",
        ),
      ],
      recommendedAction: "Collect missing critical info (medical need, access status confirmation) before dispatch.",
    ),
    TriageScenario(
      id: "scn-2",
      title: "Power line down",
      situation:
          "A power line is down near a market. People are nearby. The caller confirms location and hazard but does not know if anyone is hurt or how many people are present.",
      choices: [
        TriageChoice(
          id: "c1",
          label: "Tell people to move the line so traffic can pass",
          isAppropriate: false,
          feedback:
              "Unsafe: live electrical hazards can kill. Never instruct untrained people to handle lines.",
        ),
        TriageChoice(
          id: "c2",
          label: "Treat as high hazard, keep people clear, confirm headcount/medical need, escalate to utility/emergency services",
          isAppropriate: true,
          feedback:
              "Appropriate: prioritizes life safety, preserves verified hazard info, and closes info gaps.",
        ),
        TriageChoice(
          id: "c3",
          label: "Wait for another report before acting",
          isAppropriate: false,
          feedback:
              "Unsafe delay: confirmed hazard with unknown medical impact should be escalated promptly.",
        ),
      ],
      recommendedAction: "Keep area clear and escalate immediately while collecting headcount and medical need.",
    ),
    TriageScenario(
      id: "scn-3",
      title: "Stranded vulnerable person",
      situation:
          "A wheelchair user is reported stranded on an upper floor during smoke smell. Exact location is unclear and access route is unknown.",
      choices: [
        TriageChoice(
          id: "c1",
          label: "Assume they can self-evacuate because no fire is confirmed",
          isAppropriate: false,
          feedback:
              "Unsafe assumption: smoke indicates hazard risk; mobility limits and unknown access increase urgency.",
        ),
        TriageChoice(
          id: "c2",
          label: "Get precise location/access status, flag hazard and medical need unknown, dispatch rescue support",
          isAppropriate: true,
          feedback:
              "Appropriate: treats unknown hazard/access as caution flags and prioritizes vulnerable-person rescue.",
        ),
        TriageChoice(
          id: "c3",
          label: "Collect only name and callback number",
          isAppropriate: false,
          feedback:
              "Insufficient: responders need precise location, access status, and hazard/medical info to act safely.",
        ),
      ],
      recommendedAction: "Confirm exact location and access path now; dispatch rescue with hazard caution.",
    ),
    TriageScenario(
      id: "scn-4",
      title: "Aftershock shelter triage",
      situation:
          "After an earthquake aftershock, one community hall reports cracked walls with 30 people inside, while another hall requests extra blankets.",
      choices: [
        TriageChoice(
          id: "c1",
          label: "Deliver blankets first because the request list is already complete",
          isAppropriate: false,
          feedback:
              "Incorrect priority: structural damage affecting 30 people is an immediate life-safety risk.",
        ),
        TriageChoice(
          id: "c2",
          label: "Prioritize structural hazard evacuation for the 30 people while verifying injuries and access",
          isAppropriate: true,
          feedback:
              "Appropriate: immediate safety risk and large affected group take priority over routine supplies.",
        ),
        TriageChoice(
          id: "c3",
          label: "Wait until morning inspection before notifying anyone",
          isAppropriate: false,
          feedback:
              "Unsafe delay: aftershocks can worsen structural instability rapidly.",
        ),
      ],
      recommendedAction: "Evacuate occupants to a safe open area, verify injuries, and flag structural hazard.",
    ),
  ];
}
