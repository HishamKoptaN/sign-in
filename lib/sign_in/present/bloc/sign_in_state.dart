import 'package:error/error.dart';
import 'package:form_inputs/form_inputs.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:formz/formz.dart';
part 'sign_in_state.freezed.dart';

@freezed
class SignInState with _$SignInState {
  const factory SignInState.initial() = _Initial;
  const factory SignInState.loading() = _Loading;
  const factory SignInState.loaded({
    required EmailInput email,
    required LoginPasswordInput password,
    required bool obscureText,
    required FormzSubmissionStatus formzSubmissionStatus,
  }) = _Loaded;
  const factory SignInState.success({required String token}) = _Success;
  const factory SignInState.linkSent() = _LinkSent;
  const factory SignInState.failure({required ApiErrorModel apiErrorModel}) =
      _Failure;
}
