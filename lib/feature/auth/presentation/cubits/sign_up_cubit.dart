import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/helpers/firebase_helper.dart';
import 'sign_up_state.dart';

class SignUpCubit extends Cubit<SignUpState> {
  SignUpCubit() : super(const SignUpInitial());

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? _validateEmail(String email) {
    if (email.isEmpty) return 'Email is required';
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      return 'Enter a valid email';
    }
    return null;
  }

  String? _validatePassword(String password) {
    if (password.isEmpty) return 'Password is required';
    if (password.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  void signUp(String email, String password, String confirmPassword) async {
    final cleanEmail = email.trim();

    final emailError = _validateEmail(cleanEmail);
    if (emailError != null) {
      emit(SignUpError(
        email: cleanEmail,
        password: '',
        confirmPassword: '',
        errorMessage: emailError,
      ));
      return;
    }

    final passwordError = _validatePassword(password);
    if (passwordError != null) {
      emit(SignUpError(
        email: cleanEmail,
        password: '',
        confirmPassword: '',
        errorMessage: passwordError,
      ));
      return;
    }

    if (password != confirmPassword) {
      emit(SignUpError(
        email: cleanEmail,
        password: '',
        confirmPassword: '',
        errorMessage: 'Passwords do not match.',
      ));
      return;
    }

    emit(
      SignUpLoading(
        email: cleanEmail,
        password: '',
        confirmPassword: '',
      ),
    );

    try {
      // First, check if user was invited by admin (invite doc id = lowercase email)
      String? preAssignedRole;
      String? preAssignedDisplayName;
      bool? preAssignedIsActive;
      DateTime? preAssignedCreatedAt;
      String? inviteDocId;
      final emailKey = cleanEmail.toLowerCase();

      try {
        debugPrint('🔍 Checking for invite with email: $emailKey');
        final inviteDoc = await _firestore
            .collection('user_invites')
            .doc(emailKey)
            .get();

        if (inviteDoc.exists) {
          final invite = inviteDoc.data() ?? {};
          inviteDocId = inviteDoc.id;

          preAssignedRole = invite['role'];
          preAssignedDisplayName = invite['displayName'];
          preAssignedIsActive = invite['isActive'];
          final createdAtString = invite['createdAt'];
          preAssignedCreatedAt = createdAtString != null
              ? DateTime.parse(createdAtString)
              : null;

          debugPrint('✅ Found invite with role: $preAssignedRole');
        } else {
          debugPrint('ℹ️ No invite found for email: $emailKey');
        }
      } catch (e) {
        debugPrint('⚠️ Error checking for invite: $e');
      }

      // Create Firebase Auth account
      await FirebaseHelper.signUpWithEmailAndPassword(cleanEmail, password);

      // Get the newly created user
      final user = FirebaseHelper.getCurrentUser();

      if (user != null) {
        // Create user document.
        // Self-signup defaults to 'customer'; staff/admin roles require an invite
        // (enforced by Firestore rules).
        await _firestore.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'email': emailKey,
          'role': preAssignedRole ?? 'customer',
          'isActive': preAssignedIsActive ?? true,
          'createdAt': (preAssignedCreatedAt ?? DateTime.now()).toIso8601String(),
          'displayName': preAssignedDisplayName,
        });

        // Consume the invite so it can't be reused
        if (inviteDocId != null) {
          try {
            await _firestore
                .collection('user_invites')
                .doc(inviteDocId)
                .delete();
            debugPrint('🗑️ Invite $inviteDocId consumed');
          } catch (e) {
            debugPrint('⚠️ Non-critical: Failed to delete invite: $e');
          }
        }
      }

      emit(SignUpSuccess());
    } catch (error) {
      emit(
        SignUpError(
          email: cleanEmail,
          password: '',
          confirmPassword: '',
          errorMessage: error.toString(),
        ),
      );
    }
  }

  void resetToInitial() {
    emit(const SignUpInitial());
  }
}
