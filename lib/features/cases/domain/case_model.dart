enum CaseStatus {
  open,
  underInvestigation,
  closed;

  String get displayName {
    switch (this) {
      case CaseStatus.open:
        return 'Open';
      case CaseStatus.underInvestigation:
        return 'Under Investigation';
      case CaseStatus.closed:
        return 'Closed';
    }
  }
}

enum CasePriority {
  low,
  medium,
  high;

  String get displayName {
    switch (this) {
      case CasePriority.low:
        return 'Low';
      case CasePriority.medium:
        return 'Medium';
      case CasePriority.high:
        return 'High';
    }
  }
}

class TimelineItem {
  final String date;
  final String event;

  TimelineItem({
    required this.date,
    required this.event,
  });

  Map<String, dynamic> toMap() {
    return {
      'date': date,
      'event': event,
    };
  }

  factory TimelineItem.fromMap(Map<String, dynamic> map) {
    return TimelineItem(
      date: map['date'] ?? '',
      event: map['event'] ?? '',
    );
  }
}

class AiAnalysisResult {
  final String executiveSummary;
  final List<String> keyFindings;
  final Map<String, String> entities;
  final List<String> ipcBnsSections;
  final List<String> recommendations;
  final String riskAssessment;
  final List<TimelineItem> timeline;

  AiAnalysisResult({
    required this.executiveSummary,
    required this.keyFindings,
    required this.entities,
    required this.ipcBnsSections,
    required this.recommendations,
    required this.riskAssessment,
    required this.timeline,
  });

  Map<String, dynamic> toMap() {
    return {
      'executiveSummary': executiveSummary,
      'keyFindings': keyFindings,
      'entities': entities,
      'ipcBnsSections': ipcBnsSections,
      'recommendations': recommendations,
      'riskAssessment': riskAssessment,
      'timeline': timeline.map((e) => e.toMap()).toList(),
    };
  }

  factory AiAnalysisResult.fromMap(Map<String, dynamic> map) {
    return AiAnalysisResult(
      executiveSummary: map['executiveSummary'] ?? '',
      keyFindings: List<String>.from(map['keyFindings'] ?? []),
      entities: Map<String, String>.from(map['entities'] ?? {}),
      ipcBnsSections: List<String>.from(map['ipcBnsSections'] ?? []),
      recommendations: List<String>.from(map['recommendations'] ?? []),
      riskAssessment: map['riskAssessment'] ?? '',
      timeline: (map['timeline'] as List?)
              ?.map((e) => TimelineItem.fromMap(Map<String, dynamic>.from(e)))
              .toList() ??
          [],
    );
  }

  factory AiAnalysisResult.empty() {
    return AiAnalysisResult(
      executiveSummary: '',
      keyFindings: [],
      entities: {},
      ipcBnsSections: [],
      recommendations: [],
      riskAssessment: '',
      timeline: [],
    );
  }
}

class CaseModel {
  final String caseId;
  final String title;
  final String description;
  final String crimeType;
  final String location;
  final DateTime incidentDate;
  final String victim;
  final String suspect;
  final CaseStatus status;
  final CasePriority priority;
  final String summary;
  final AiAnalysisResult? aiAnalysis;
  final DateTime createdAt;

  CaseModel({
    required this.caseId,
    required this.title,
    required this.description,
    required this.crimeType,
    required this.location,
    required this.incidentDate,
    required this.victim,
    required this.suspect,
    required this.status,
    required this.priority,
    required this.summary,
    this.aiAnalysis,
    required this.createdAt,
  });

  CaseModel copyWith({
    String? caseId,
    String? title,
    String? description,
    String? crimeType,
    String? location,
    DateTime? incidentDate,
    String? victim,
    String? suspect,
    CaseStatus? status,
    CasePriority? priority,
    String? summary,
    AiAnalysisResult? aiAnalysis,
    DateTime? createdAt,
  }) {
    return CaseModel(
      caseId: caseId ?? this.caseId,
      title: title ?? this.title,
      description: description ?? this.description,
      crimeType: crimeType ?? this.crimeType,
      location: location ?? this.location,
      incidentDate: incidentDate ?? this.incidentDate,
      victim: victim ?? this.victim,
      suspect: suspect ?? this.suspect,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      summary: summary ?? this.summary,
      aiAnalysis: aiAnalysis ?? this.aiAnalysis,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'caseId': caseId,
      'title': title,
      'description': description,
      'crimeType': crimeType,
      'location': location,
      'incidentDate': incidentDate.toIso8601String(),
      'victim': victim,
      'suspect': suspect,
      'status': status.name,
      'priority': priority.name,
      'summary': summary,
      'aiAnalysis': aiAnalysis?.toMap(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory CaseModel.fromMap(Map<String, dynamic> map) {
    // Helper to extract dates regardless of Firebase Timestamps or strings
    DateTime parseDate(dynamic value) {
      if (value == null) return DateTime.now();
      if (value is String) return DateTime.parse(value);
      // Handles firestore Timestamp if used
      try {
        return value.toDate();
      } catch (_) {
        return DateTime.now();
      }
    }

    CaseStatus parseStatus(String? status) {
      switch (status) {
        case 'underInvestigation':
          return CaseStatus.underInvestigation;
        case 'closed':
          return CaseStatus.closed;
        case 'open':
        default:
          return CaseStatus.open;
      }
    }

    CasePriority parsePriority(String? priority) {
      switch (priority) {
        case 'high':
          return CasePriority.high;
        case 'medium':
          return CasePriority.medium;
        case 'low':
        default:
          return CasePriority.low;
      }
    }

    return CaseModel(
      caseId: map['caseId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      crimeType: map['crimeType'] ?? '',
      location: map['location'] ?? '',
      incidentDate: parseDate(map['incidentDate']),
      victim: map['victim'] ?? '',
      suspect: map['suspect'] ?? '',
      status: parseStatus(map['status']),
      priority: parsePriority(map['priority']),
      summary: map['summary'] ?? '',
      aiAnalysis: map['aiAnalysis'] != null ? AiAnalysisResult.fromMap(Map<String, dynamic>.from(map['aiAnalysis'])) : null,
      createdAt: parseDate(map['createdAt']),
    );
  }
}
