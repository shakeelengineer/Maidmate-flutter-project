import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

class SignupService {
  Future<AuthResponse> signUpUser({
    required String name,
    required String email,
    required String password,
    required String gender,
  }) async {
    print('Signing up user: $email');

    try {
      final AuthResponse response = await supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': name,
          'gender': gender,
        },
      );

      print('Signup response - User: ${response.user?.id}, Session: ${response.session != null}');

      return response;
    } on AuthException catch (e) {
      print('AuthException during signup: ${e.message}');
      if (e.message.contains('User already registered')) {
        throw DuplicateEmailException();
      }
      throw AuthException(_mapSignupErrorMessage(e.message));
    } catch (e) {
      print('Unexpected error during signup: $e');
      throw Exception('An unexpected error occurred during signup. Please try again.');
    }
  }

  Future<void> insertUserData({
    required String userId,
    required String name,
    required String email,
    required String gender,
    required String role,
  }) async {
    print('=== DEBUGGING USER INSERT ===');
    print('User ID: $userId');
    print('Email: $email');
    print('Role: $role');
    print('Gender: "$gender"');
    print('Name: "$name"');

    try {
      // Validate inputs
      if (userId.isEmpty) {
        throw Exception('User ID cannot be empty');
      }

      if (email.isEmpty) {
        throw Exception('Email cannot be empty');
      }

      // Check if user already exists
      final existingUser = await supabase
          .from('maidmate')
          .select('id')
          .eq('user_id', userId)
          .maybeSingle();

      if (existingUser != null) {
        print('User already exists in database, updating role...');
        await supabase
            .from('maidmate')
            .update({
          'role': role,
          'updated_at': DateTime.now().toIso8601String(),
        })
            .eq('user_id', userId);
        print('✅ User role updated successfully');
        return;
      }

      // Insert new user data
      final insertData = {
        'user_id': userId,
        'full_name': name.isNotEmpty ? name : null,
        'email': email,
        'gender': gender.isNotEmpty ? gender : null,
        'role': role,
        'registration_date': DateTime.now().toIso8601String(),
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      print('Inserting data: $insertData');

      await supabase.from('maidmate').insert(insertData);

      print('✅ User data inserted into maidmate table successfully');

    } on PostgrestException catch (e) {
      print('❌ PostgrestException: ${e.message}');
      print('Error details: ${e.details}');
      print('Error hint: ${e.hint}');

      if (e.message.contains('duplicate key')) {
        print('Duplicate user detected, updating instead...');
        try {
          await supabase
              .from('maidmate')
              .update({
            'role': role,
            'updated_at': DateTime.now().toIso8601String(),
          })
              .eq('user_id', userId);
          print('✅ User role updated successfully');
          return;
        } catch (updateError) {
          print('❌ Error updating user role: $updateError');
          throw Exception('Failed to update user role');
        }
      } else if (e.message.contains('foreign key')) {
        throw Exception('Authentication session invalid. Please sign up again.');
      } else {
        throw Exception('Database error: ${e.message}');
      }
    } catch (e) {
      print('❌ Error inserting into maidmate table: $e');
      throw Exception('Failed to save user data: $e');
    }
  }

  // Helper method to check authentication status
  Future<bool> checkAuthStatus() async {
    try {
      final user = supabase.auth.currentUser;
      final session = supabase.auth.currentSession;

      print('=== AUTH STATUS CHECK ===');
      print('User exists: ${user != null}');
      print('Session exists: ${session != null}');
      print('Session valid: ${session?.accessToken != null}');

      return user != null && session != null;
    } catch (e) {
      print('Error checking auth status: $e');
      return false;
    }
  }

  // Helper method to wait for auth state
  Future<User?> waitForAuthState({int maxAttempts = 10}) async {
    for (int i = 0; i < maxAttempts; i++) {
      final user = supabase.auth.currentUser;
      if (user != null) {
        print('✅ Auth state settled after ${i + 1} attempts');
        return user;
      }
      print('Waiting for auth state... attempt ${i + 1}');
      await Future.delayed(Duration(milliseconds: 500));
    }
    print('❌ Auth state never settled after $maxAttempts attempts');
    return null;
  }

  String _mapSignupErrorMessage(String message) {
    switch (message) {
      case 'Password should be at least 6 characters':
        return 'Password must be at least 6 characters long.';
      case 'Invalid email':
        return 'Please enter a valid email address.';
      default:
        return message;
    }
  }
}

class DuplicateEmailException implements Exception {
  final String message = 'This email is already registered';
}