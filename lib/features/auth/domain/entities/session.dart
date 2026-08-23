import 'package:equatable/equatable.dart';

import 'viewer.dart';

/// Where a person stands right now. The app is a different app in each of
/// these, so they are separate types rather than flags on one object.
sealed class Session extends Equatable {
  const Session();
  @override
  List<Object?> get props => [];
}

/// Nobody signed in.
final class SignedOut extends Session {
  const SignedOut();
}

/// Signed in, but not a member of this election yet. Self-registration creates
/// the account; joining an election is a separate step.
final class NotAMember extends Session {
  final String uid;
  final String email;
  const NotAMember({required this.uid, required this.email});
  @override
  List<Object?> get props => [uid, email];
}

/// Signed in and part of the election. The role may still be noRole, which the
/// gate turns into the waiting screen — that is the state everyone lands in.
final class SignedIn extends Session {
  final Viewer viewer;
  const SignedIn(this.viewer);
  @override
  List<Object?> get props => [viewer];
}
