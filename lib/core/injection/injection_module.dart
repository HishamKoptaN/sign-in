import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';
import '../../sign_in/data/data_sources/sign_in_api.dart';

@module
abstract class InjectionModule {
  //! signInRemDataSrc
  @lazySingleton
  SignInRemDataSrc signInRemDataSrc(FirebaseAuth auth) =>
      SignInRemDataSrc(firebaseAuth: auth);
  //! signInApi
  @lazySingleton
  SignInApi signInApi(Dio dio) => SignInApi(dio);
}
