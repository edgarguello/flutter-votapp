// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:cloud_firestore/cloud_firestore.dart' as _i974;
import 'package:firebase_auth/firebase_auth.dart' as _i59;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../../features/auth/data/repositories/auth_repository_impl.dart'
    as _i153;
import '../../features/auth/data/sources/auth_firebase_source.dart' as _i412;
import '../../features/auth/domain/entities/viewer.dart' as _i928;
import '../../features/auth/domain/repositories/auth_repository.dart' as _i787;
import '../../features/auth/domain/use_cases/auth_use_cases.dart' as _i336;
import '../../features/auth/presentation/bloc/auth_bloc.dart' as _i797;
import '../../features/election_config/data/repositories/config_repository_impl.dart'
    as _i608;
import '../../features/election_config/data/sources/config_firestore_source.dart'
    as _i879;
import '../../features/election_config/data/sources/config_source.dart'
    as _i399;
import '../../features/election_config/domain/repositories/config_repository.dart'
    as _i304;
import '../../features/election_config/domain/use_cases/get_election_config.dart'
    as _i801;
import '../../features/members/data/repositories/members_repository_impl.dart'
    as _i337;
import '../../features/members/data/sources/members_firestore_source.dart'
    as _i536;
import '../../features/members/data/sources/members_source.dart' as _i570;
import '../../features/members/domain/repositories/members_repository.dart'
    as _i29;
import '../../features/members/domain/use_cases/get_members.dart' as _i355;
import '../../features/members/domain/use_cases/grant_role.dart' as _i1068;
import '../../features/members/domain/use_cases/set_counts_permission.dart'
    as _i670;
import '../../features/members/domain/use_cases/set_member_sectors.dart'
    as _i803;
import '../../features/members/presentation/bloc/members_bloc.dart' as _i1027;
import '../../features/voters/data/repositories/voters_repository_impl.dart'
    as _i39;
import '../../features/voters/data/sources/voters_firestore_source.dart'
    as _i662;
import '../../features/voters/data/sources/voters_source.dart' as _i626;
import '../../features/voters/domain/repositories/voters_repository.dart'
    as _i557;
import '../../features/voters/domain/use_cases/add_to_charge.dart' as _i18;
import '../../features/voters/domain/use_cases/get_voters.dart' as _i460;
import '../../features/voters/domain/use_cases/remove_from_charge.dart'
    as _i100;
import '../../features/voters/domain/use_cases/set_vote_option.dart' as _i451;
import '../../features/voters/domain/use_cases/update_voter_field.dart'
    as _i838;
import '../../features/voters/presentation/bloc/voters_bloc.dart' as _i594;
import 'injection.dart' as _i464;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final firebaseModule = _$FirebaseModule();
    gh.lazySingleton<_i974.FirebaseFirestore>(() => firebaseModule.firestore);
    gh.lazySingleton<_i59.FirebaseAuth>(() => firebaseModule.firebaseAuth);
    gh.lazySingleton<_i412.AuthFirebaseSource>(
      () => _i412.AuthFirebaseSource(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
      ),
    );
    gh.lazySingleton<_i787.AuthRepository>(
      () => _i153.AuthRepositoryImpl(gh<_i412.AuthFirebaseSource>()),
    );
    gh.factory<_i336.WatchSession>(
      () => _i336.WatchSession(gh<_i787.AuthRepository>()),
    );
    gh.factory<_i336.SignIn>(() => _i336.SignIn(gh<_i787.AuthRepository>()));
    gh.factory<_i336.Register>(
      () => _i336.Register(gh<_i787.AuthRepository>()),
    );
    gh.factory<_i336.JoinElection>(
      () => _i336.JoinElection(gh<_i787.AuthRepository>()),
    );
    gh.factory<_i336.SignOut>(() => _i336.SignOut(gh<_i787.AuthRepository>()));
    gh.factoryParam<_i797.AuthBloc, String, dynamic>(
      (electionId, _) => _i797.AuthBloc(
        watchSession: gh<_i336.WatchSession>(),
        signIn: gh<_i336.SignIn>(),
        register: gh<_i336.Register>(),
        joinElection: gh<_i336.JoinElection>(),
        signOut: gh<_i336.SignOut>(),
        electionId: electionId,
      ),
    );
    gh.lazySingleton<_i399.ConfigSource>(
      () => _i879.ConfigFirestoreSource(gh<_i974.FirebaseFirestore>()),
    );
    gh.lazySingleton<_i570.MembersSource>(
      () => _i536.MembersFirestoreSource(gh<_i974.FirebaseFirestore>()),
    );
    gh.lazySingleton<_i304.ConfigRepository>(
      () => _i608.ConfigRepositoryImpl(gh<_i399.ConfigSource>()),
    );
    gh.lazySingleton<_i626.VotersSource>(
      () => _i662.VotersFirestoreSource(gh<_i974.FirebaseFirestore>()),
    );
    gh.factory<_i801.GetElectionConfig>(
      () => _i801.GetElectionConfig(gh<_i304.ConfigRepository>()),
    );
    gh.lazySingleton<_i29.MembersRepository>(
      () => _i337.MembersRepositoryImpl(gh<_i570.MembersSource>()),
    );
    gh.lazySingleton<_i557.VotersRepository>(
      () => _i39.VotersRepositoryImpl(gh<_i626.VotersSource>()),
    );
    gh.factory<_i355.GetMembers>(
      () => _i355.GetMembers(gh<_i29.MembersRepository>()),
    );
    gh.factory<_i1068.GrantRole>(
      () => _i1068.GrantRole(gh<_i29.MembersRepository>()),
    );
    gh.factory<_i670.SetCountsPermission>(
      () => _i670.SetCountsPermission(gh<_i29.MembersRepository>()),
    );
    gh.factory<_i803.SetMemberSectors>(
      () => _i803.SetMemberSectors(gh<_i29.MembersRepository>()),
    );
    gh.factory<_i18.AddToCharge>(
      () => _i18.AddToCharge(gh<_i557.VotersRepository>()),
    );
    gh.factory<_i460.GetVoters>(
      () => _i460.GetVoters(gh<_i557.VotersRepository>()),
    );
    gh.factory<_i100.RemoveFromCharge>(
      () => _i100.RemoveFromCharge(gh<_i557.VotersRepository>()),
    );
    gh.factory<_i451.SetVoteOption>(
      () => _i451.SetVoteOption(gh<_i557.VotersRepository>()),
    );
    gh.factory<_i838.UpdateVoterField>(
      () => _i838.UpdateVoterField(gh<_i557.VotersRepository>()),
    );
    gh.factoryParam<_i1027.MembersBloc, String, _i928.Viewer>(
      (electionId, viewer) => _i1027.MembersBloc(
        getMembers: gh<_i355.GetMembers>(),
        grantRole: gh<_i1068.GrantRole>(),
        setSectors: gh<_i803.SetMemberSectors>(),
        setCountsPermission: gh<_i670.SetCountsPermission>(),
        getVoters: gh<_i460.GetVoters>(),
        electionId: electionId,
        viewer: viewer,
      ),
    );
    gh.factoryParam<_i594.VotersBloc, String, _i928.Viewer>(
      (electionId, viewer) => _i594.VotersBloc(
        getVoters: gh<_i460.GetVoters>(),
        getElectionConfig: gh<_i801.GetElectionConfig>(),
        setVoteOption: gh<_i451.SetVoteOption>(),
        addToCharge: gh<_i18.AddToCharge>(),
        removeFromCharge: gh<_i100.RemoveFromCharge>(),
        updateVoterField: gh<_i838.UpdateVoterField>(),
        electionId: electionId,
        viewer: viewer,
      ),
    );
    return this;
  }
}

class _$FirebaseModule extends _i464.FirebaseModule {}
