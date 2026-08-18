// Firestore collection and field names. Never hardcode these strings elsewhere.

// Collections
const kSuperUsersCollection = 'superUsers';
const kElectionsCollection = 'elections';
const kMembersCollection = 'members';
const kVotersCollection = 'voters';
const kCategoriesCollection = 'categories';
const kCustomColumnsCollection = 'customColumns';

// Shared fields
const kIdField = 'id';
const kUidField = 'uid';
const kEmailField = 'email';
const kFirstNameField = 'firstName';
const kLastNameField = 'lastName';
const kCreatedAtField = 'createdAt';
const kUpdatedAtField = 'updatedAt';

// Election fields
const kNameField = 'name';
const kDescriptionField = 'description';
const kStatusField = 'status';
const kCreatedByField = 'createdBy';

// Member fields
const kRoleField = 'role';
const kAssignedSectorField = 'assignedSector';
const kActiveField = 'active';
const kInvitedByField = 'invitedBy';

// Voter fields
const kNationalIdField = 'nationalId';
const kCareerField = 'career';
const kCampusField = 'campus';
const kPhoneField = 'phone';
const kCustomDataField = 'customData';
const kAssignedToIdField = 'assignedToId';
const kVoteStatusField = 'voteStatus';
const kUpdatedByIdField = 'updatedById';

// Category fields
const kValuesField = 'values';
const kEditableField = 'editable';

// Custom column fields
const kLabelField = 'label';
const kFieldKeyField = 'fieldKey';
const kTypeField = 'type';
const kOptionsField = 'options';
const kEditableByField = 'editableBy';
const kOrderField = 'order';

// Query limits — the voter roll can hold thousands of records.
const kVotersPageSize = 50;
