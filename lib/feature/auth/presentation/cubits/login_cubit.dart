import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/helpers/firebase_helper.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(const LoginInitial());

  void signIn(String email, String password) async {
    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty || password.isEmpty) {
      emit(const LoginError(
        email: '',
        password: '',
        errorMessage: 'Email and password cannot be empty.',
      ));
      return;
    }

    emit(LoginLoading(email: cleanEmail));

    try {
      await FirebaseHelper.signInWithEmailAndPassword(cleanEmail, password);

      emit(LoginSuccess(
        email: cleanEmail,
        message: 'Login successful',
        isAdmin: false,
      ));
    } catch (e) {
      emit(LoginError(
        email: cleanEmail,
        password: '',
        errorMessage: e.toString(),
      ));
    }
  }

  void forgotPassword(String email) async {
    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty) {
      emit(const LoginError(
        email: '',
        password: '',
        errorMessage: 'Please enter your email to reset password.',
      ));
      return;
    }

    emit(LoginLoading(email: cleanEmail));

    try {
      await FirebaseHelper.sendPasswordReset(cleanEmail);
      emit(LoginSuccess(
        email: cleanEmail,
        message: 'Password reset email sent. Check your inbox!',
      ));
    } catch (e) {
      emit(LoginError(
        email: cleanEmail,
        password: '',
        errorMessage: e.toString(),
      ));
    }
  }

  void resetToInitial() {
    emit(const LoginInitial());
  }
}
