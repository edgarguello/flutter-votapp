import 'package:equatable/equatable.dart';

/// One person in the voter roll. The fixed fields come from the imported file
/// and are read-only in the app; only phone, customData, the vote option and
/// who is in charge can change.
class Voter extends Equatable {
  final String id;
  final int number;
  final String nationalId;
  final String firstName;
  final String lastName;
  final String career;
  final String campus;
  final String? phone;

  /// Admin-defined columns, keyed by CustomColumn.fieldKey. Includes 'obs'.
  final Map<String, String> customData;

  final List<String> assignedToIds;

  /// Subset of assignedToIds that got there by marking rather than by hand.
  /// Undoing a mark removes only these: a name a coordinator typed in must
  /// survive someone clearing the vote option.
  final List<String> autoAssignedIds;

  /// Display names for assignedToIds, denormalized so the table does not have
  /// to resolve a member document per row.
  final List<String> assignedToNames;

  final String? voteOptionId;
  final String? updatedByName;
  final DateTime? updatedAt;

  const Voter({
    required this.id,
    required this.number,
    required this.nationalId,
    required this.firstName,
    required this.lastName,
    required this.career,
    required this.campus,
    this.phone,
    this.customData = const {},
    this.assignedToIds = const [],
    this.autoAssignedIds = const [],
    this.assignedToNames = const [],
    this.voteOptionId,
    this.updatedByName,
    this.updatedAt,
  });

  String get fullName => '$lastName, $firstName';

  bool isHandledBy(String uid) => assignedToIds.contains(uid);

  bool wasAutoAssigned(String uid) => autoAssignedIds.contains(uid);

  Voter copyWith({
    String? phone,
    Map<String, String>? customData,
    List<String>? assignedToIds,
    List<String>? autoAssignedIds,
    List<String>? assignedToNames,
    String? voteOptionId,
    bool clearVoteOption = false,
    String? updatedByName,
    DateTime? updatedAt,
  }) {
    return Voter(
      id: id,
      number: number,
      nationalId: nationalId,
      firstName: firstName,
      lastName: lastName,
      career: career,
      campus: campus,
      phone: phone ?? this.phone,
      customData: customData ?? this.customData,
      assignedToIds: assignedToIds ?? this.assignedToIds,
      autoAssignedIds: autoAssignedIds ?? this.autoAssignedIds,
      assignedToNames: assignedToNames ?? this.assignedToNames,
      voteOptionId: clearVoteOption ? null : (voteOptionId ?? this.voteOptionId),
      updatedByName: updatedByName ?? this.updatedByName,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        number,
        nationalId,
        firstName,
        lastName,
        career,
        campus,
        phone,
        customData,
        assignedToIds,
        autoAssignedIds,
        assignedToNames,
        voteOptionId,
        updatedByName,
        updatedAt,
      ];
}

/// What the user is looking at right now, inside their access ceiling.
class VotersFilter extends Equatable {
  final String search;
  final String? career;
  final String? campus;
  final String? voteOptionId;

  const VotersFilter({
    this.search = '',
    this.career,
    this.campus,
    this.voteOptionId,
  });

  bool get isActive =>
      search.isNotEmpty ||
      career != null ||
      campus != null ||
      voteOptionId != null;

  VotersFilter copyWith({
    String? search,
    String? career,
    String? campus,
    String? voteOptionId,
    bool clearCareer = false,
    bool clearCampus = false,
    bool clearVoteOption = false,
  }) {
    return VotersFilter(
      search: search ?? this.search,
      career: clearCareer ? null : (career ?? this.career),
      campus: clearCampus ? null : (campus ?? this.campus),
      voteOptionId:
          clearVoteOption ? null : (voteOptionId ?? this.voteOptionId),
    );
  }

  @override
  List<Object?> get props => [search, career, campus, voteOptionId];
}
