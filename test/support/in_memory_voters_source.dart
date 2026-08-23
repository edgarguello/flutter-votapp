import 'dart:async';

import 'package:rxdart/rxdart.dart';

import 'package:votapp/features/auth/domain/entities/viewer.dart';
import 'package:votapp/features/voters/domain/entities/voter.dart';
import 'package:votapp/features/voters/data/sources/voters_source.dart';

/// Test double for the Firestore source: the same contract, backed by a list
/// that republishes on every write, so the bloc can be exercised without a
/// network or an emulator.
class InMemoryVotersSource implements VotersSource {
  late final BehaviorSubject<List<Voter>> _subject =
      BehaviorSubject.seeded(_seed());

  @override
  Stream<List<Voter>> watch({
    required String electionId,
    required Viewer viewer,
  }) =>
      _subject.stream.map(
        (voters) => voters.where((v) => _withinCeiling(v, viewer)).toList(),
      );

  /// Mirrors the query the Firestore source builds from viewer.sectors.
  bool _withinCeiling(Voter voter, Viewer viewer) {
    if (viewer.seesWholeRoll) return true;
    if (viewer.sectors.isEmpty) return false;
    return viewer.sectors.any(
      (sector) => sector.entries.every(
        (condition) => switch (condition.key) {
          'career' => voter.career == condition.value,
          'campus' => voter.campus == condition.value,
          _ => voter.customData[condition.key] == condition.value,
        },
      ),
    );
  }

  List<Voter> get current => _subject.value;

  void _replace(String voterId, Voter Function(Voter) update) {
    _subject.add([
      for (final voter in current)
        if (voter.id == voterId) update(voter) else voter,
    ]);
  }

  @override
  Future<void> setVoteOption({
    required String electionId,
    required String voterId,
    required String? voteOptionId,
    required Viewer actor,
  }) async {
    final actorId = actor.uid;
    final actorName = actor.displayName;
    _replace(voterId, (voter) {
      // Clearing the mark undoes the assignment it created — but only that one.
      // If a coordinator typed this person in by hand, they stay.
      if (voteOptionId == null) {
        if (!voter.wasAutoAssigned(actorId)) {
          return voter.copyWith(
            clearVoteOption: true,
            updatedByName: actorName,
            updatedAt: DateTime.now(),
          );
        }

        // ids and names are parallel lists, so the name has to go by index.
        final index = voter.assignedToIds.indexOf(actorId);
        final ids = [...voter.assignedToIds]..removeAt(index);
        final names = [...voter.assignedToNames]..removeAt(index);

        return voter.copyWith(
          clearVoteOption: true,
          assignedToIds: ids,
          assignedToNames: names,
          autoAssignedIds:
              voter.autoAssignedIds.where((id) => id != actorId).toList(),
          updatedByName: actorName,
          updatedAt: DateTime.now(),
        );
      }

      final takingCharge = !voter.assignedToIds.contains(actorId);
      return voter.copyWith(
        voteOptionId: voteOptionId,
        assignedToIds: takingCharge
            ? [...voter.assignedToIds, actorId]
            : voter.assignedToIds,
        assignedToNames: takingCharge
            ? [...voter.assignedToNames, actorName]
            : voter.assignedToNames,
        autoAssignedIds: takingCharge
            ? [...voter.autoAssignedIds, actorId]
            : voter.autoAssignedIds,
        updatedByName: actorName,
        updatedAt: DateTime.now(),
      );
    });
  }

  @override
  Future<void> addToCharge({
    required String electionId,
    required String voterId,
    required String memberId,
    required String memberName,
    required Viewer actor,
  }) async {
    final actorName = actor.displayName;
    _replace(voterId, (voter) {
      if (voter.assignedToIds.contains(memberId)) return voter;
      // Added by hand: deliberately not recorded in autoAssignedIds, so
      // clearing a vote option later will not take it away.
      return voter.copyWith(
        assignedToIds: [...voter.assignedToIds, memberId],
        assignedToNames: [...voter.assignedToNames, memberName],
        updatedByName: actorName,
        updatedAt: DateTime.now(),
      );
    });
  }

  @override
  Future<void> removeFromCharge({
    required String electionId,
    required String voterId,
    required String memberId,
    required String memberName,
    required Viewer actor,
  }) async {
    _replace(voterId, (voter) {
      final index = voter.assignedToIds.indexOf(memberId);
      if (index < 0) return voter;
      return voter.copyWith(
        assignedToIds: [...voter.assignedToIds]..removeAt(index),
        assignedToNames: [...voter.assignedToNames]..removeAt(index),
        autoAssignedIds:
            voter.autoAssignedIds.where((id) => id != memberId).toList(),
        updatedByName: actor.displayName,
        updatedAt: DateTime.now(),
      );
    });
  }

  @override
  Future<void> updateField({
    required String electionId,
    required String voterId,
    required String fieldKey,
    required String value,
    required Viewer actor,
  }) async {
    final actorName = actor.displayName;
    _replace(voterId, (voter) {
      if (fieldKey == 'phone') {
        return voter.copyWith(
          phone: value,
          updatedByName: actorName,
          updatedAt: DateTime.now(),
        );
      }
      return voter.copyWith(
        customData: {...voter.customData, fieldKey: value},
        updatedByName: actorName,
        updatedAt: DateTime.now(),
      );
    });
  }

  Future<void> dispose() => _subject.close();

  static List<Voter> _seed() {
    const rows = <(String, String, String, String, String)>[
      ('3970943', 'ACEVEDO PERALTA', 'Juan Manuel', 'IIN', 'Central'),
      ('4927090', 'ACOSTA BRITOZ', 'Alen Emanuel', 'IIN', 'Central'),
      ('5148024', 'ACOSTA FARIÑA', 'Rudy Francisco', 'IIN', 'Central'),
      ('4997922', 'ACOSTA GONZALEZ', 'Hermes Elías', 'IIN', 'Central'),
      ('5115959', 'ACOSTA SEGOVIA', 'Isaías Josué', 'IIN', 'Villarrica'),
      ('5230937', 'ACOSTA YUDIS', 'Roberto Daniel', 'IIN', 'Villarrica'),
      ('5216914', 'ACUÑA GONZALEZ', 'Eduardo', 'Medicina', 'Central'),
      ('5393431', 'AGÜERO VERA', 'Manuel Antonio', 'Medicina', 'Central'),
      ('5986275', 'AGUILERA BOGADO', 'Carlos José', 'IIN', 'Central'),
      ('5164916', 'AGUILERA DURAND', 'Juan Ezequiel', 'IIN', 'San Pedro'),
      ('4484570', 'ALBRECHT CUEVAS', 'Mateo Giulliano', 'Medicina', 'Central'),
      ('5103782', 'ALCARAZ ESTIGARRIBIA', 'Jonathan', 'Medicina', 'San Pedro'),
      ('5900426', 'ALCARAZ SILVA', 'Alan Fabrizio', 'IIN', 'Central'),
      ('6068140', 'ALDERETE ZARATE', 'Alejandro Rubén', 'IIN', 'Villarrica'),
      ('6882104', 'ALFONSO BENITEZ', 'Matías Livio Marcelino', 'Medicina', 'Central'),
      ('6329260', 'ALLO COLLANTE', 'Enrique Gabriel', 'IIN', 'Central'),
      ('5771203', 'ALMADA RIVEROS', 'Nadia Belén', 'Medicina', 'Central'),
      ('4890337', 'AMARILLA OJEDA', 'Cynthia Raquel', 'IIN', 'San Pedro'),
      ('6014882', 'AQUINO MARTINEZ', 'Fabiola Andrea', 'Medicina', 'Villarrica'),
      ('5527419', 'ARANDA CABRERA', 'Diego Armando', 'IIN', 'Central'),
      ('6203775', 'AREVALOS PAREDES', 'Lucía Fernanda', 'Medicina', 'Central'),
      ('5388120', 'AYALA GIMENEZ', 'Rodrigo Nicolás', 'IIN', 'Central'),
      ('6455901', 'BAEZ SANABRIA', 'Camila Rocío', 'Medicina', 'San Pedro'),
      ('5093644', 'BALBUENA ORTIZ', 'Marcos Antonio', 'IIN', 'Villarrica'),
    ];

    const phones = <int, String>{
      2: '0981 234 567',
      3: '0985 771 002',
      8: '0971 445 118',
      12: '0982 330 947',
      15: '0976 118 220',
    };
    const inCharge = <int, (String, String)>{
      2: ('u_alvaro', 'Álvaro Benítez'),
      3: ('u_atilio', 'Atilio'),
      4: ('u_emiliano', 'Emiliano'),
      7: ('u_atilio', 'Atilio'),
      8: ('u_atilio', 'Atilio'),
      12: ('u_atilio', 'Atilio'),
      15: ('u_atilio', 'Atilio'),
    };
    const marks = <int, String>{
      2: 'opt_1',
      3: 'opt_0',
      4: 'opt_0',
      7: 'opt_1',
      8: 'opt_0',
      10: 'opt_3',
      12: 'opt_1',
      15: 'opt_0',
      16: 'opt_2',
      20: 'opt_2',
    };
    const notes = <int, String>{
      2: 'Contactar después de las 18h',
      10: 'No quiere que lo llamen',
      16: 'Interesado, pidió información del programa',
    };
    const groups = <int, String>{
      2: 'Deportes',
      4: 'Académico',
      10: 'Ninguno',
      16: 'Cultural',
      20: 'Deportes',
    };

    return [
      for (final (index, row) in rows.indexed)
        Voter(
          id: 'v_$index',
          number: index + 1,
          nationalId: row.$1,
          lastName: row.$2,
          firstName: row.$3,
          career: row.$4,
          campus: row.$5,
          phone: phones[index],
          customData: {
            'obs': notes[index] ?? '',
            'interestGroup': groups[index] ?? '',
          },
          assignedToIds:
              inCharge[index] == null ? const [] : [inCharge[index]!.$1],
          assignedToNames:
              inCharge[index] == null ? const [] : [inCharge[index]!.$2],
          voteOptionId: marks[index],
          updatedByName: marks[index] == null ? null : 'Atilio',
          updatedAt: marks[index] == null
              ? null
              : DateTime.now().subtract(Duration(hours: index + 1)),
        ),
    ];
  }
}
