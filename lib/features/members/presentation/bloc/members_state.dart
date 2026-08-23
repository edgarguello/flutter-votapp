part of 'members_bloc.dart';

sealed class MembersState extends Equatable {
  const MembersState();
  @override
  List<Object?> get props => [];
}

final class MembersLoading extends MembersState {
  const MembersLoading();
}

final class MembersFailure extends MembersState {
  final String message;
  const MembersFailure(this.message);
  @override
  List<Object?> get props => [message];
}

final class MembersLoaded extends MembersState {
  final List<Member> members;
  final Viewer viewer;

  /// Values the sector picker offers, per category. Derived from the roll so a
  /// coordinator can only build sectors that actually match somebody.
  final Map<String, List<String>> categoryValues;

  /// Surfaced as a snackbar, not as a screen: a rejected role change must not
  /// wipe the list the coordinator is working through.
  final String? errorMessage;

  const MembersLoaded({
    required this.members,
    required this.viewer,
    required this.categoryValues,
    this.errorMessage,
  });

  /// Whoever is waiting for a role goes first: they are the ones who need
  /// something done, and the reason a coordinator opens this screen.
  List<Member> get pending =>
      members.where((member) => member.needsRole).toList();

  List<Member> get assigned {
    final rest = members.where((member) => !member.needsRole).toList()
      ..sort((a, b) {
        final byRole = b.role.index.compareTo(a.role.index);
        return byRole != 0 ? byRole : a.displayName.compareTo(b.displayName);
      });
    return rest;
  }

  MembersLoaded copyWith({
    List<Member>? members,
    Map<String, List<String>>? categoryValues,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MembersLoaded(
      members: members ?? this.members,
      viewer: viewer,
      categoryValues: categoryValues ?? this.categoryValues,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [members, viewer, categoryValues, errorMessage];
}
