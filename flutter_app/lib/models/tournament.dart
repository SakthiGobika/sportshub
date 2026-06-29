/// Tournament model representing a sports tournament
class Tournament {
  final String id;
  final String name;
  final String sportType;
  final DateTime startDate;
  final DateTime? endDate;
  final int maxTeams;
  final int teamSize;
  final String description;
  final String? location;
  final String createdBy;
  final List<String>? registeredTeams;
  final String status; // 'upcoming', 'ongoing', 'completed'
  final DateTime createdAt;

  Tournament({
    required this.id,
    required this.name,
    required this.sportType,
    required this.startDate,
    this.endDate,
    required this.maxTeams,
    required this.teamSize,
    required this.description,
    this.location,
    required this.createdBy,
    this.registeredTeams,
    this.status = 'upcoming',
    required this.createdAt,
  });

  /// Create Tournament from JSON
  factory Tournament.fromJson(Map<String, dynamic> json) {
    return Tournament(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      sportType: json['sport_type'] ?? json['sportType'] ?? '',
      startDate: json['start_date'] != null
          ? DateTime.parse(json['start_date'])
          : DateTime.now(),
      endDate: json['end_date'] != null
          ? DateTime.parse(json['end_date'])
          : null,
      maxTeams: json['max_teams'] ?? json['maxTeams'] ?? 0,
      teamSize: json['team_size'] ?? json['teamSize'] ?? 0,
      description: json['description'] ?? '',
      location: json['location'],
      createdBy: json['created_by'] ?? json['createdBy'] ?? '',
      registeredTeams: json['registered_teams'] != null
          ? List<String>.from(json['registered_teams'])
          : null,
      status: json['status'] ?? 'upcoming',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  /// Convert Tournament to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sport_type': sportType,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'max_teams': maxTeams,
      'team_size': teamSize,
      'description': description,
      'location': location,
      'created_by': createdBy,
      'registered_teams': registeredTeams,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Create a copy of Tournament with updated fields
  Tournament copyWith({
    String? id,
    String? name,
    String? sportType,
    DateTime? startDate,
    DateTime? endDate,
    int? maxTeams,
    int? teamSize,
    String? description,
    String? location,
    String? createdBy,
    List<String>? registeredTeams,
    String? status,
    DateTime? createdAt,
  }) {
    return Tournament(
      id: id ?? this.id,
      name: name ?? this.name,
      sportType: sportType ?? this.sportType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      maxTeams: maxTeams ?? this.maxTeams,
      teamSize: teamSize ?? this.teamSize,
      description: description ?? this.description,
      location: location ?? this.location,
      createdBy: createdBy ?? this.createdBy,
      registeredTeams: registeredTeams ?? this.registeredTeams,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Check if tournament is upcoming
  bool get isUpcoming => status == 'upcoming' && startDate.isAfter(DateTime.now());

  /// Check if tournament is ongoing
  bool get isOngoing => status == 'ongoing' ||
      (startDate.isBefore(DateTime.now()) &&
          (endDate == null || endDate!.isAfter(DateTime.now())));

  /// Check if tournament is completed
  bool get isCompleted => status == 'completed' ||
      (endDate != null && endDate!.isBefore(DateTime.now()));
}
