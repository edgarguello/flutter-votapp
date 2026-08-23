// Firestore collection and field names. Never hardcode these strings elsewhere.

abstract final class FirestoreCollections {
  static const superUsers = 'superUsers';
  static const elections = 'elections';

  // Subcollections of /elections/{electionId}
  static const members = 'members';
  static const voters = 'voters';
  static const categories = 'categories';
  static const customColumns = 'customColumns';
  static const voteOptions = 'voteOptions';
}

abstract final class FirestoreFields {
  // Shared
  static const id = 'id';
  static const uid = 'uid';
  static const email = 'email';
  static const firstName = 'firstName';
  static const lastName = 'lastName';
  static const createdAt = 'createdAt';
  static const updatedAt = 'updatedAt';

  // Election
  static const name = 'name';
  static const description = 'description';
  static const status = 'status';
  static const createdBy = 'createdBy';

  // Member
  static const role = 'role';
  // List of sectors a punter works. Each sector is a map of categoryId -> value,
  // e.g. [{ 'carrera': 'IIN', 'filial': 'Vca' }, { 'carrera': 'Medicina' }].
  // Within a sector the conditions are ANDed; across sectors they are ORed.
  // Empty list = no access to the roll.
  static const sectors = 'sectors';
  static const canViewCounts = 'canViewCounts';
  static const active = 'active';
  static const invitedBy = 'invitedBy';

  // Voter
  static const nationalId = 'nationalId';
  static const career = 'career';
  static const campus = 'campus';
  static const phone = 'phone';
  static const customData = 'customData';
  static const assignedToIds = 'assignedToIds';
  static const autoAssignedIds = 'autoAssignedIds';
  static const assignedToNames = 'assignedToNames';
  static const voteOptionId = 'voteOptionId';
  static const updatedById = 'updatedById';
  static const updatedByName = 'updatedByName';
  static const number = 'number';

  // Category
  static const values = 'values';
  static const editable = 'editable';

  // Vote option — per-election, admin-defined
  static const color = 'color';
  static const isDefault = 'isDefault';

  // Custom column
  static const label = 'label';
  static const fieldKey = 'fieldKey';
  static const type = 'type';
  static const options = 'options';
  static const editableBy = 'editableBy';
  static const order = 'order';
}

abstract final class QueryLimits {
  /// The voter roll can hold thousands of records — always paginate.
  static const votersPageSize = 50;
}
