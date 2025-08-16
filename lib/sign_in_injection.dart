import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'sign_in_injection.config.dart';

late final GetIt signInGetIt;

@InjectableInit(
  initializerName: 'initSignInInjection',
  preferRelativeImports: true,
  asExtension: false,
)
void configureSignInDependencies({required GetIt instance}) {
  signInGetIt = instance;
  initSignInInjection(instance);
}
