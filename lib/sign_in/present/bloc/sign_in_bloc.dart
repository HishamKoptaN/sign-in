import 'dart:developer';
import 'package:error/error.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:form_inputs/form_inputs.dart';
import 'package:formz/formz.dart';
import '../../data/models/fire_sign_in_req_body_model.dart';
import '../../data/models/sign_in_req_body_model.dart';
import '../../domain/use_cases/sign_in_use_cases.dart';
import 'sign_in_event.dart';
import 'sign_in_state.dart';
import 'package:injectable/injectable.dart';

@injectable
class SignInBloc extends Bloc<SignInEvent, SignInState> {
  final SignInUseCases signInUseCases;
  EmailInput? _email;
  LoginPasswordInput? _password;
  bool? _obscureText;
  SignInBloc({required this.signInUseCases})
    : super(
        const SignInState.loaded(
          email: EmailInput.pure(),
          password: LoginPasswordInput.pure(),
          formzSubmissionStatus: FormzSubmissionStatus.initial,
          obscureText: false,
        ),
      ) {
    on<SignInEvent>((event, emit) async {
      await event.when(
        fireSignIn: () async {
          emitCustomLoaded(
            emit: emit,
            formzSubmissionStatus: FormzSubmissionStatus.inProgress,
          );
          final result = await signInUseCases.fireSignIn(
            fireSignInReqBodyModel: FireSignInReqBodyModel(
              email: _email?.value,
              password: _password?.value,
            ),
          );
          await result.fold(
            (firebaseFailure) {
              emitFailure(
                emit: emit,
                apiErrorModel: mapFailureToError(
                  firebaseFailure: firebaseFailure,
                ),
              );
            },
            (userCredential) async {
              await userCredential.user?.getIdToken().then((idToken) async {
                log(idToken!);
                final res = await signInUseCases.authToken(
                  signInReqBodyModel: SignInReqBodyModel(idToken: idToken),
                );
                await res.when(
                  success: (res) async {
                    // await getIt<AuthInterceptor>().updateToken();
                    emit(SignInState.success(token: res?.token ?? ''));
                  },
                  failure: (apiErrorModel) async {
                    emitFailure(emit: emit, apiErrorModel: apiErrorModel);
                  },
                );
              });
            },
          );
        },
        updateData: (email, password, obscureText) {
          if (email != null) {
            _email = EmailInput.dirty(email);
          }
          if (password != null) {
            _password = LoginPasswordInput.dirty(password);
          }
          if (obscureText != null) {
            _obscureText = obscureText;
          }
          emitCustomLoaded(emit: emit);
        },
        resetPass: () {},
      );
    });
  }
  ApiErrorModel mapFailureToError({required FirebaseFailure firebaseFailure}) {
    if (firebaseFailure is ExistedAccountFailure) {
      return ApiErrorModel(error: 'Account already exists');
    } else if (firebaseFailure is WrongPasswordFailure) {
      return ApiErrorModel(error: 'Incorrect password');
    } else if (firebaseFailure is OfflineFailure) {
      return ApiErrorModel(error: 'No internet connection');
    } else {
      return ApiErrorModel(error: 'Unknown error occurred');
    }
  }

  void emitFailure({
    required Emitter<SignInState> emit,
    required ApiErrorModel apiErrorModel,
  }) {
    emit(SignInState.failure(apiErrorModel: apiErrorModel));
    emitCustomLoaded(emit: emit);
  }

  void emitCustomLoaded({
    required Emitter<SignInState> emit,
    FormzSubmissionStatus? formzSubmissionStatus,
  }) {
    return emit(
      SignInState.loaded(
        email: _email ?? const EmailInput.pure(),
        password: _password ??= const LoginPasswordInput.pure(),
        obscureText: _obscureText ?? false,
        formzSubmissionStatus:
            formzSubmissionStatus ??
            (Formz.validate([
                  _email ?? const EmailInput.pure(),
                  _password ?? const LoginPasswordInput.pure(),
                ])
                ? FormzSubmissionStatus.success
                : FormzSubmissionStatus.initial),
      ),
    );
  }
}
