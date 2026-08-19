/// Election-scoped role. Read from /elections/{id}/members/{uid},
/// never from Firebase Auth custom claims.
///
/// superUser is NOT part of this enum — it is a global identity determined by
/// the existence of /superUsers/{uid}, and it bypasses every check here.
enum Role {
  noRole,
  punter,
  coordinator,
  admin;

  static Role fromName(String? value) => Role.values.firstWhere(
        (role) => role.name == value,
        orElse: () => Role.noRole,
      );

  /// Hierarchy check: admin satisfies coordinator, coordinator satisfies punter.
  bool satisfies(Role required) => index >= required.index;

  /// Roles this role may grant to another member. A role can never grant its
  /// own level or above, so nobody can promote a peer to their own position:
  /// only the superUser creates admins.
  List<Role> get grantableRoles => switch (this) {
        Role.admin => const [Role.noRole, Role.punter, Role.coordinator],
        Role.coordinator => const [Role.noRole, Role.punter],
        Role.punter || Role.noRole => const [],
      };

  bool canGrant(Role target) => grantableRoles.contains(target);

  /// Whether this role sees the members screen at all.
  bool get canManageMembers => grantableRoles.isNotEmpty;
}

/// Lifecycle of an election.
enum ElectionStatus {
  setup,
  active,
  closed;

  static ElectionStatus fromName(String? value) =>
      ElectionStatus.values.firstWhere(
        (status) => status.name == value,
        orElse: () => ElectionStatus.setup,
      );
}
