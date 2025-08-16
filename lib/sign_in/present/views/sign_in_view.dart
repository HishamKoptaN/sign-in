import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:formz/formz.dart';
import 'package:gap/gap.dart';
import '../../../sign_in.dart';
import '../bloc/sign_in_bloc.dart';
import '../bloc/sign_in_event.dart';
import '../bloc/sign_in_state.dart';

class SignInView extends StatelessWidget {
  final dynamic t;
  final void Function(String token)? onSuccess;
  final dynamic customToast;
  final dynamic toastType;
  final Widget? customLogoImage;
  const SignInView({
    super.key,
    required this.t,
    this.onSuccess,
    this.customToast,
    this.toastType,
    this.customLogoImage,
  });
  static const String routeName = "SignInView";
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocProvider(
        create: (context) => signInGetIt<SignInBloc>(),
        child: BlocConsumer<SignInBloc, SignInState>(
          listener: (context, state) {
            state.whenOrNull(
              success: (token) {
                onSuccess?.call(token);
              },
              linkSent: () {
                customToast.showToast(
                  key: const Key('reset_toast'),
                  context: context,
                  title:
                      "تم ارسال رابط أعادة تعين كلمة المرور الي البريد الالكتروني",
                  toastType: toastType.success,
                );
              },
              failure: (apiErrorModel) {
                customToast.showToast(
                  key: const Key('login_failure_toast'),
                  context: context,
                  title: apiErrorModel.error ?? '',
                  toastType: toastType.failure,
                );
              },
            );
          },
          builder: (context, state) {
            return state.maybeWhen(
              loaded: (email, password, obscureText, formzSubmissionStatus) {
                return Scaffold(
                  body: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Gap(40.h),
                          if (customLogoImage != null) ...[
                            customLogoImage!,
                            Gap(40.h),
                          ],
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Gap(40.h),
                              TextFormField(
                                key: const Key('email_field'),
                                onChanged: (v) {
                                  context.read<SignInBloc>().add(
                                    SignInEvent.updateData(email: v),
                                  );
                                },
                                keyboardType: TextInputType.emailAddress,
                                decoration: InputDecoration(
                                  hintText: t.email_hint,
                                ),
                              ),
                              Gap(10.h),
                              TextFormField(
                                key: const Key('password_field'),
                                onChanged: (v) {
                                  context.read<SignInBloc>().add(
                                    SignInEvent.updateData(password: v),
                                  );
                                },
                                obscureText: obscureText,
                                keyboardType: TextInputType.visiblePassword,
                                decoration: InputDecoration(
                                  hintText: t.password_hint,
                                  suffixIcon: InkWell(
                                    onTap: () {
                                      obscureText = !obscureText;
                                    },
                                    child: Icon(
                                      obscureText
                                          ? FontAwesomeIcons.eye
                                          : FontAwesomeIcons.eyeSlash,
                                    ),
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  TextButton(
                                    key: Key('forgot_password_button'),
                                    onPressed: () {
                                      if (email.isValid) {
                                        context.read<SignInBloc>().add(
                                          SignInEvent.resetPass(),
                                        );
                                      } else {
                                        customToast.showToast(
                                          key: Key('toast_button'),
                                          context: context,
                                          title: "أدخل البريد الالكتروني",
                                          toastType: toastType.failure,
                                        );
                                      }
                                    },
                                    child: const Text('نسيت كلمة المرور؟'),
                                  ),
                                ],
                              ),
                              Gap(20.h),
                              ElevatedButton(
                                key: const Key('login_button'),
                                onPressed: () {
                                  if (formzSubmissionStatus.isSuccess) {
                                    context.read<SignInBloc>().add(
                                      SignInEvent.fireSignIn(),
                                    );
                                  }
                                },
                                style: ButtonStyle(
                                  backgroundColor: WidgetStateProperty.all(
                                    formzSubmissionStatus.isInitial
                                        ? Colors.grey
                                        : null,
                                  ),
                                ),
                                child: formzSubmissionStatus.isInProgress
                                    ? const Padding(
                                        padding: EdgeInsets.all(8.0),
                                        child: Center(
                                          child: CircularProgressIndicator(
                                            backgroundColor: Colors.green,
                                            color: Colors.white,
                                          ),
                                        ),
                                      )
                                    : Text(t.login),
                              ),
                              Gap(70.h),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
              orElse: () {
                return SizedBox();
              },
            );
          },
        ),
      ),
    );
  }
}
