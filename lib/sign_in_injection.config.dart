// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:dio/dio.dart' as _i361;
import 'package:firebase_auth/firebase_auth.dart' as _i59;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart'
    as _i161;

import 'core/injection/injection_module.dart' as _i670;
import 'sign_in/data/data_sources/sign_in_api.dart' as _i852;
import 'sign_in/data/repo_imp/login_repo_impl.dart' as _i253;
import 'sign_in/domain/repo/sign_in_repo.dart' as _i654;
import 'sign_in/domain/use_cases/sign_in_use_cases.dart' as _i67;
import 'sign_in/present/bloc/sign_in_bloc.dart' as _i560;

// initializes the registration of main-scope dependencies inside of GetIt
_i174.GetIt initSignInInjection(
  _i174.GetIt getIt, {
  String? environment,
  _i526.EnvironmentFilter? environmentFilter,
}) {
  final gh = _i526.GetItHelper(getIt, environment, environmentFilter);
  final injectionModule = _$InjectionModule();
  gh.lazySingleton<_i852.SignInApi>(
    () => injectionModule.signInApi(gh<_i361.Dio>()),
  );
  gh.lazySingleton<_i852.SignInRemDataSrc>(
    () => injectionModule.signInRemDataSrc(gh<_i59.FirebaseAuth>()),
  );
  gh.lazySingleton<_i654.SignInRepo>(
    () => _i253.SignInRepoImpl(
      loginRemDataSrc: gh<_i852.SignInRemDataSrc>(),
      loginApi: gh<_i852.SignInApi>(),
      networkInfo: gh<_i161.InternetConnection>(),
    ),
  );
  gh.lazySingleton<_i67.SignInUseCases>(
    () => _i67.SignInUseCases(signInRepo: gh<_i654.SignInRepo>()),
  );
  gh.factory<_i560.SignInBloc>(
    () => _i560.SignInBloc(signInUseCases: gh<_i67.SignInUseCases>()),
  );
  return getIt;
}

class _$InjectionModule extends _i670.InjectionModule {}
