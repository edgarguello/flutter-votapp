/// Election-scoped role. Read from /elections/{id}/members/{uid},
/// never from Firebase Auth custom claims.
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
