import 'package:flutter_test/flutter_test.dart';
import 'package:votapp/core/constants/role_constants.dart';
import 'package:votapp/features/auth/domain/entities/viewer.dart';
import 'package:votapp/features/election_config/data/repositories/config_repository_impl.dart';
import 'package:votapp/features/election_config/domain/use_cases/get_election_config.dart';
import 'package:votapp/features/voters/data/repositories/voters_repository_impl.dart';
import 'package:votapp/features/voters/domain/entities/voter.dart';
import 'package:votapp/features/voters/domain/use_cases/add_to_charge.dart';
import 'package:votapp/features/voters/domain/use_cases/get_voters.dart';
import 'package:votapp/features/voters/domain/use_cases/remove_from_charge.dart';
import 'package:votapp/features/voters/domain/use_cases/set_vote_option.dart';
import 'package:votapp/features/voters/domain/use_cases/update_voter_field.dart';
import 'package:votapp/features/voters/presentation/bloc/voters_bloc.dart';

import '../../support/in_memory_config_source.dart';
import '../../support/in_memory_voters_source.dart';

const punter = Viewer(
  uid: 'u_atilio',
  displayName: 'Atilio Ramírez',
  role: Role.punter,
  sectors: [
    {'career': 'IIN', 'campus': 'Central'},
    {'career': 'Medicina'},
  ],
);

const coordinator = Viewer(
  uid: 'u_coord',
  displayName: 'Rocío Coordinadora',
  role: Role.coordinator,
  sectors: [],
);

VotersBloc buildBloc(Viewer viewer, InMemoryVotersSource source) {
  final votersRepo = VotersRepositoryImpl(source);
  final configRepo = ConfigRepositoryImpl(InMemoryConfigSource());
  return VotersBloc(
    getVoters: GetVoters(votersRepo),
    getElectionConfig: GetElectionConfig(configRepo),
    setVoteOption: SetVoteOption(votersRepo),
    addToCharge: AddToCharge(votersRepo),
    removeFromCharge: RemoveFromCharge(votersRepo),
    updateVoterField: UpdateVoterField(votersRepo),
    electionId: 'e1',
    viewer: viewer,
  );
}

Future<VotersLoaded> loadedState(VotersBloc bloc) async {
  bloc.add(const LoadVoters());
  return await bloc.stream.firstWhere((state) => state is VotersLoaded)
      as VotersLoaded;
}

void main() {
  late InMemoryVotersSource source;

  setUp(() => source = InMemoryVotersSource());
  tearDown(() => source.dispose());

  group('access ceiling', () {
    test('a punter only receives voters inside their sectors', () async {
      final bloc = buildBloc(punter, source);
      final state = await loadedState(bloc);

      // Sectors are IIN+Central and Medicina (any campus). An IIN voter in
      // Villarrica falls outside both and must never reach the client.
      expect(
        state.allVoters.any((v) => v.career == 'IIN' && v.campus == 'Villarrica'),
        isFalse,
      );
      expect(state.allVoters.any((v) => v.career == 'Medicina'), isTrue);
      await bloc.close();
    });

    test('a coordinator receives the whole roll', () async {
      final bloc = buildBloc(coordinator, source);
      final state = await loadedState(bloc);
      expect(state.allVoters.length, source.current.length);
      await bloc.close();
    });
  });

  group('counts', () {
    test('a punter without permission does not see them', () async {
      final bloc = buildBloc(punter, source);
      final state = await loadedState(bloc);
      expect(state.showsCounts, isFalse);
      await bloc.close();
    });

    test('a punter granted the permission does', () async {
      final bloc = buildBloc(
        const Viewer(
          uid: 'u_p2',
          displayName: 'Puntero Con Conteos',
          role: Role.punter,
          sectors: [
            {'career': 'Medicina'}
          ],
          canViewCounts: true,
        ),
        source,
      );
      final state = await loadedState(bloc);
      expect(state.showsCounts, isTrue);
      await bloc.close();
    });

    test('counts cover the whole ceiling, not the filtered view', () async {
      final bloc = buildBloc(coordinator, source);
      final before = await loadedState(bloc);
      final total = before.counts.values.fold(0, (sum, n) => sum + n);

      bloc.add(const FilterChanged(VotersFilter(career: 'Medicina')));
      final after =
          await bloc.stream.firstWhere((s) => s is VotersLoaded && s.filter.isActive)
              as VotersLoaded;

      expect(after.visibleVoters.length, lessThan(after.allVoters.length));
      expect(after.counts.values.fold(0, (sum, n) => sum + n), total);
      await bloc.close();
    });
  });

  group('marking takes charge', () {
    test('setting an option assigns the actor in the same write', () async {
      final bloc = buildBloc(punter, source);
      final initial = await loadedState(bloc);
      final target =
          initial.allVoters.firstWhere((v) => v.voteOptionId == null);
      expect(target.isHandledBy(punter.uid), isFalse);

      bloc.add(SetVoterOption(voterId: target.id, voteOptionId: 'opt_0'));

      final after = await bloc.stream.firstWhere((state) =>
          state is VotersLoaded &&
          state.allVoters
              .firstWhere((v) => v.id == target.id)
              .voteOptionId ==
              'opt_0') as VotersLoaded;

      final updated = after.allVoters.firstWhere((v) => v.id == target.id);
      expect(updated.isHandledBy(punter.uid), isTrue,
          reason: 'marking must take charge of the voter');
      expect(updated.assignedToNames, contains(punter.displayName));
      expect(updated.updatedByName, punter.displayName);
      await bloc.close();
    });

    test('clearing the mark also undoes the assignment it created', () async {
      final bloc = buildBloc(punter, source);
      final initial = await loadedState(bloc);
      final target =
          initial.allVoters.firstWhere((v) => v.voteOptionId == null);

      bloc.add(SetVoterOption(voterId: target.id, voteOptionId: 'opt_0'));
      final marked = await bloc.stream.firstWhere((state) =>
          state is VotersLoaded &&
          state.allVoters
              .firstWhere((v) => v.id == target.id)
              .isHandledBy(punter.uid)) as VotersLoaded;
      expect(marked.allVoters.firstWhere((v) => v.id == target.id)
          .assignedToNames, contains(punter.displayName));

      bloc.add(SetVoterOption(voterId: target.id, voteOptionId: null));
      final cleared = await bloc.stream.firstWhere((state) =>
          state is VotersLoaded &&
          state.allVoters.firstWhere((v) => v.id == target.id).voteOptionId ==
              null) as VotersLoaded;

      final voter = cleared.allVoters.firstWhere((v) => v.id == target.id);
      expect(voter.isHandledBy(punter.uid), isFalse,
          reason: 'undoing the mark must undo the automatic assignment');
      expect(voter.assignedToNames, isNot(contains(punter.displayName)));
      await bloc.close();
    });

    test('clearing the mark keeps an assignment made by hand', () async {
      final bloc = buildBloc(punter, source);
      final initial = await loadedState(bloc);
      final target =
          initial.allVoters.firstWhere((v) => v.voteOptionId == null);

      // Added by hand first, then marked: the name predates the mark and must
      // survive it.
      bloc.add(AddSelfToCharge(target.id));
      await bloc.stream.firstWhere((state) =>
          state is VotersLoaded &&
          state.allVoters
              .firstWhere((v) => v.id == target.id)
              .isHandledBy(punter.uid));

      bloc.add(SetVoterOption(voterId: target.id, voteOptionId: 'opt_0'));
      await bloc.stream.firstWhere((state) =>
          state is VotersLoaded &&
          state.allVoters.firstWhere((v) => v.id == target.id).voteOptionId ==
              'opt_0');

      bloc.add(SetVoterOption(voterId: target.id, voteOptionId: null));
      final cleared = await bloc.stream.firstWhere((state) =>
          state is VotersLoaded &&
          state.allVoters.firstWhere((v) => v.id == target.id).voteOptionId ==
              null) as VotersLoaded;

      expect(
        cleared.allVoters.firstWhere((v) => v.id == target.id)
            .isHandledBy(punter.uid),
        isTrue,
        reason: 'a name put there by hand is not undone by clearing the mark',
      );
      await bloc.close();
    });

    test('clearing the option leaves the roll unmarked', () async {
      final bloc = buildBloc(punter, source);
      final initial = await loadedState(bloc);
      final target =
          initial.allVoters.firstWhere((v) => v.voteOptionId != null);

      bloc.add(SetVoterOption(voterId: target.id, voteOptionId: null));

      final after = await bloc.stream.firstWhere((state) =>
          state is VotersLoaded &&
          state.allVoters.firstWhere((v) => v.id == target.id).voteOptionId ==
              null) as VotersLoaded;

      expect(
        after.allVoters.firstWhere((v) => v.id == target.id).voteOptionId,
        isNull,
      );
      await bloc.close();
    });
  });

  group('who may edit what', () {
    test('a punter cannot edit the phone', () async {
      final bloc = buildBloc(punter, source);
      final initial = await loadedState(bloc);
      final target = initial.allVoters.first;

      bloc.add(EditVoterField(
          voterId: target.id, fieldKey: 'phone', value: '0999 000 000'));

      final next = await bloc.stream.first;
      expect(next, isA<VotersError>());
      await bloc.close();
    });

    test('a punter can edit OBS', () async {
      final bloc = buildBloc(punter, source);
      final initial = await loadedState(bloc);
      final target = initial.allVoters.first;

      bloc.add(EditVoterField(
          voterId: target.id, fieldKey: 'obs', value: 'Llamar el martes'));

      final after = await bloc.stream.firstWhere((state) =>
              state is VotersLoaded &&
              state.allVoters.firstWhere((v) => v.id == target.id)
                      .customData['obs'] ==
                  'Llamar el martes')
          as VotersLoaded;

      expect(after.allVoters.first.customData['obs'], 'Llamar el martes');
      await bloc.close();
    });

    test('a coordinator can edit the phone', () async {
      final bloc = buildBloc(coordinator, source);
      final initial = await loadedState(bloc);
      final target = initial.allVoters.first;

      bloc.add(EditVoterField(
          voterId: target.id, fieldKey: 'phone', value: '0999 000 000'));

      final after = await bloc.stream.firstWhere((state) =>
          state is VotersLoaded &&
          state.allVoters.firstWhere((v) => v.id == target.id).phone ==
              '0999 000 000') as VotersLoaded;

      expect(after.allVoters.first.phone, '0999 000 000');
      await bloc.close();
    });
  });

  group('a cargo de', () {
    test('a punter may add only themselves', () async {
      final votersRepo = VotersRepositoryImpl(source);
      final useCase = AddToCharge(votersRepo);

      final other = await useCase.execute(
        electionId: 'e1',
        voterId: 'v_0',
        memberId: 'u_someone_else',
        memberName: 'Otro Puntero',
        actor: punter,
      );
      expect(other.isLeft(), isTrue,
          reason: 'the guard belongs in the use case, not only in the UI');

      final self = await useCase.execute(
        electionId: 'e1',
        voterId: 'v_0',
        memberId: punter.uid,
        memberName: punter.displayName,
        actor: punter,
      );
      expect(self.isRight(), isTrue);
    });

    test('a punter may take themselves off, but not somebody else', () async {
      final useCase = RemoveFromCharge(VotersRepositoryImpl(source));

      final other = await useCase.execute(
        electionId: 'e1',
        voterId: 'v_2',
        memberId: 'u_alvaro',
        memberName: 'Álvaro Benítez',
        actor: punter,
      );
      expect(other.isLeft(), isTrue);

      final self = await useCase.execute(
        electionId: 'e1',
        voterId: 'v_2',
        memberId: punter.uid,
        memberName: punter.displayName,
        actor: punter,
      );
      expect(self.isRight(), isTrue);
    });

    test('a coordinator may remove anyone, and the name goes with the uid',
        () async {
      final bloc = buildBloc(coordinator, source);
      await loadedState(bloc);

      // v_2 starts assigned to Álvaro Benítez in the seed.
      bloc.add(const UnassignMemberFromVoter(
        voterId: 'v_2',
        memberId: 'u_alvaro',
        memberName: 'Álvaro Benítez',
      ));

      final after = await bloc.stream.firstWhere((state) =>
          state is VotersLoaded &&
          !state.allVoters
              .firstWhere((v) => v.id == 'v_2')
              .isHandledBy('u_alvaro')) as VotersLoaded;

      final voter = after.allVoters.firstWhere((v) => v.id == 'v_2');
      expect(voter.assignedToNames, isNot(contains('Álvaro Benítez')),
          reason: 'ids and names are parallel lists and must stay in step');
      await bloc.close();
    });

    test('a coordinator may add anyone', () async {
      final result = await AddToCharge(VotersRepositoryImpl(source)).execute(
        electionId: 'e1',
        voterId: 'v_0',
        memberId: 'u_someone_else',
        memberName: 'Otro Puntero',
        actor: coordinator,
      );
      expect(result.isRight(), isTrue);
    });
  });

  group('filtering', () {
    test('search matches name or national id', () async {
      final bloc = buildBloc(coordinator, source);
      await loadedState(bloc);

      bloc.add(const FilterChanged(VotersFilter(search: '5148024')));
      final byId = await bloc.stream
          .firstWhere((s) => s is VotersLoaded && s.filter.search.isNotEmpty)
          as VotersLoaded;

      expect(byId.visibleVoters.length, 1);
      expect(byId.visibleVoters.first.lastName, 'ACOSTA FARIÑA');
      await bloc.close();
    });

    test('clearing filters restores the full view', () async {
      final bloc = buildBloc(coordinator, source);
      final initial = await loadedState(bloc);

      bloc.add(const FilterChanged(VotersFilter(campus: 'San Pedro')));
      await bloc.stream.firstWhere((s) => s is VotersLoaded && s.filter.isActive);

      bloc.add(const ClearFilters());
      final cleared = await bloc.stream
          .firstWhere((s) => s is VotersLoaded && !s.filter.isActive)
          as VotersLoaded;

      expect(cleared.visibleVoters.length, initial.allVoters.length);
      await bloc.close();
    });
  });
}
