import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class UserDataSource {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  // Fetch all users from Firestore
  Future<List<Map<String, dynamic>>> fetchUsers() async {
    try {
      debugPrint('📡 Fetching users from Firestore...');
      final query = await firestore.collection('users').get();
      debugPrint(
        '✅ Successfully fetched ${query.docs.length} users from Firestore',
      );

      return query.docs.map((doc) {
        final data = doc.data();
        data['uid'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      debugPrint('❌ ERROR fetching users: $e');
      rethrow;
    }
  }

  // Invite a new user: creates a pending invite (not a user account).
  // When the person signs up with this email they receive the invited role.
  // Invite doc id = lowercase email so Firestore rules can verify it at signup.
  Future<void> addUser(Map<String, dynamic> user) async {
    try {
      final email = (user['email'] as String? ?? '').trim().toLowerCase();
      if (email.isEmpty) throw Exception('Email is required for invite');

      await firestore.collection('user_invites').doc(email).set({
        'email': email,
        'role': user['role'] ?? 'user',
        'displayName': user['displayName'],
        'isActive': user['isActive'] ?? true,
        'createdAt': (user['createdAt'] ?? DateTime.now().toIso8601String())
            .toString(),
      });
      debugPrint('✅ Invite created for: $email');
    } catch (e) {
      debugPrint('❌ ERROR creating invite: $e');
      rethrow;
    }
  }

  // Update user information
  Future<void> updateUser(String uid, Map<String, dynamic> updatedData) async {
    try {
      await firestore.collection('users').doc(uid).update(updatedData);
      debugPrint('✅ User updated: $uid');
    } catch (e) {
      debugPrint('❌ ERROR updating user: $e');
      rethrow;
    }
  }

  // Delete a user from Firestore
  Future<void> deleteUser(String uid) async {
    try {
      await firestore.collection('users').doc(uid).delete();
      debugPrint('✅ User deleted: $uid');
    } catch (e) {
      debugPrint('❌ ERROR deleting user: $e');
      rethrow;
    }
  }

  // Toggle user active status
  Future<void> toggleUserStatus(String uid, bool isActive) async {
    try {
      await firestore.collection('users').doc(uid).update({
        'isActive': isActive,
      });
      debugPrint(
        '✅ User status updated: $uid -> ${isActive ? "Active" : "Inactive"}',
      );
    } catch (e) {
      debugPrint('❌ ERROR toggling user status: $e');
      rethrow;
    }
  }
}
