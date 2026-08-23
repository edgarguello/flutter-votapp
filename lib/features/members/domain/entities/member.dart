import 'package:equatable/equatable.dart';

import '../../../../core/constants/role_constants.dart';

/// A person inside one election. The same human can be a member of several
/// elections with a different role in each, so this is always election-scoped.
class Member extends Equatable {
  final String uid;
  final String email;
  final String firstName;
  final String lastName;
  final Role role;

  /// Access ceiling for punters: a list of sectors, each a map of
  /// categoryId -> value. Conditions AND inside a sector, OR across sectors.
  final List<Map<String, String>> sectors;

  final bool canViewCounts;
  final bool active;

  const Member({
    required this.uid,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
    this.sectors = const [],
    this.canViewCounts = false,
    this.active = true,
  });

  String get fullName => '$firstName $lastName'.trim();

  String get displayName => fullName.isEmpty ? email : fullName;

  /// Newly registered members land here and can do nothing until someone acts.
  bool get needsRole => role == Role.noRole;

  Member copyWith({
    Role? role,
    List<Map<String, String>>? sectors,
    bool? canViewCounts,
    bool? active,
  }) {
    return Member(
      uid: uid,
      email: email,
      firstName: firstName,
      lastName: lastName,
      role: role ?? this.role,
      sectors: sectors ?? this.sectors,
      canViewCounts: canViewCounts ?? this.canViewCounts,
      active: active ?? this.active,
    );
  }

  @override
  List<Object?> get props =>
      [uid, email, firstName, lastName, role, sectors, canViewCounts, active];
}
