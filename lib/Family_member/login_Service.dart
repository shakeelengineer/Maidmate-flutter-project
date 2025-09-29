import 'package:supabase_flutter/supabase_flutter.dart';

class LoginService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<AuthResponse> loginUser(String email, String password) async {
    try {
      print('Attempting login for: $email');

      // Validate email format before making the request
      if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
        throw AuthException('Invalid email format');
      }

      // Handle admin login specially if needed
      if (email == 'admin@gmail.com') {
        print('Admin login detected');
        // You can add additional admin-specific validation here if needed
      }

      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      print('Login response - User: ${response.user?.id}, Session: ${response.session != null}');

      if (response.session == null || response.user == null) {
        throw AuthException('Login failed: No session created');
      }

      return response;
    } on AuthException catch (e) {
      print('AuthException in login: ${e.message}');
      throw AuthException(_mapErrorMessage(e.message));
    } catch (e) {
      print('Unexpected error in login: $e');
      throw Exception('An unexpected error occurred. Please try again.');
    }
  }

  // Method to check if user is admin
  Future<bool> isAdmin(String? userId, String email) async {
    try {
      // First check if it's the hardcoded admin email
      if (email == 'admin@gmail.com') {
        return true;
      }

      // Then check database for admin role
      if (userId != null) {
        final response = await _supabase
            .from('maidmate')
            .select('role')
            .eq('user_id', userId)
            .maybeSingle();

        return response?['role'] == 'admin';
      }

      return false;
    } catch (e) {
      print('Error checking admin status: $e');
      // Fallback to email check if database query fails
      return email == 'admin@gmail.com';
    }
  }

  // Method to get user role
  Future<String?> getUserRole(String? userId, String email) async {
    try {
      // Check if it's the hardcoded admin first
      if (email == 'admin@gmail.com') {
        return 'admin';
      }

      // Then check database
      if (userId != null) {
        final response = await _supabase
            .from('maidmate')
            .select('role')
            .eq('user_id', userId)
            .maybeSingle();

        return response?['role'] as String?;
      }

      return null;
    } catch (e) {
      print('Error fetching user role: $e');
      // Fallback for admin
      if (email == 'admin@gmail.com') {
        return 'admin';
      }
      return null;
    }
  }

  String _mapErrorMessage(String message) {
    switch (message) {
      case 'Invalid login credentials':
        return 'Invalid email or password. Please check your credentials.';
      case 'Email not confirmed':
        return 'Please check your email and click the confirmation link before logging in.';
      case 'Too many requests':
        return 'Too many login attempts. Please try again later.';
      case 'Invalid email':
      case 'Invalid email format':
        return 'Please enter a valid email address.';
      default:
        return message;
    }
  }
}