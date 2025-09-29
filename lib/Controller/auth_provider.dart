import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum UserRole { owner, caregiver, admin }

class AuthProvider extends ChangeNotifier {
  User? _user;
  UserRole? _userRole;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;

  UserRole? get userRole => _userRole;

  bool get isLoading => _isLoading;

  String? get error => _error;

  bool get isAuthenticated => _user != null;

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  UserRole? _parseRole(String? roleString) {
    if (roleString == null) return null;

    switch (roleString.toLowerCase()) {
      case 'owner':
      case 'house_owner':
        return UserRole.owner;
      case 'caregiver':
        return UserRole.caregiver;
      case 'admin':
        return UserRole.admin;
      default:
        return null;
    }
  }

  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
    required String gender,
  }) async {
    setLoading(true);
    setError(null);

    try {
      print('=== STARTING SIGNUP PROCESS ===');
      print('Email: $email');

      final response = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName,
          'email': email,
          'gender': gender,
        },
      );

      print('Signup response received');
      print('User: ${response.user?.id}');
      print('Session: ${response.session != null}');

      if (response.user != null) {
        _user = response.user;
        setError(null);
        notifyListeners();
        print('✅ User signed up successfully: ${response.user!.id}');

        // Wait for the auth state to propagate
        await Future.delayed(Duration(milliseconds: 500));
      } else {
        throw AuthException('Signup failed: No user returned');
      }
    } on AuthException catch (e) {
      print('❌ AuthException during signup: ${e.message}');
      setError(_mapSignupErrorMessage(e.message));
    } catch (e) {
      print('❌ Unexpected error during signup: $e');
      setError('An unexpected error occurred during signup. Please try again.');
    } finally {
      setLoading(false);
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    setLoading(true);
    setError(null);

    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null && response.session != null) {
        await _handleSuccessfulAuth(response.user!, response.session!);
      } else {
        throw AuthException('Login failed: No session created');
      }
    } on AuthException catch (e) {
      setError(_mapLoginErrorMessage(e.message));
    } catch (e) {
      setError('An unexpected error occurred. Please try again.');
    } finally {
      setLoading(false);
    }
  }

  Future<void> signInWithGoogle() async {
    setLoading(true);
    setError(null);

    try {
      print('=== STARTING GOOGLE SIGN-IN ===');

      // Updated Google Sign-In configuration
      final GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile'],
      );

      // Clear any previous sign-in
      await googleSignIn.signOut();

      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        print('Google sign-in cancelled by user');
        setError(null);
        setLoading(false);
        return;
      }

      print('Google user obtained: ${googleUser.email}');

      final GoogleSignInAuthentication googleAuth = await googleUser
          .authentication;

      if (googleAuth.idToken == null) {
        throw Exception('No ID token received from Google');
      }

      print('Google auth tokens obtained');

      final response = await Supabase.instance.client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: googleAuth.idToken!,
        accessToken: googleAuth.accessToken,
      );

      print('Supabase auth response: ${response.user?.id}');

      if (response.user != null) {
        _user = response.user;
        setError(null);
        notifyListeners();
        print('✅ Google sign-in successful: ${response.user!.id}');

        // Wait for auth state to settle
        await Future.delayed(Duration(milliseconds: 1000));
      } else {
        throw Exception('Google sign-in failed - no user returned');
      }
    } on AuthException catch (e) {
      print('❌ AuthException during Google sign-in: ${e.message}');
      setError('Authentication error: ${e.message}');
    } catch (e) {
      print('❌ Google Sign-In error: $e');
      setError(
          'Google Sign-In failed. Please try again or use email and password.');
    } finally {
      setLoading(false);
    }
  }

  Future<void> signOut() async {
    setLoading(true);

    try {
      await Supabase.instance.client.auth.signOut();
      _user = null;
      _userRole = null;
      notifyListeners();
    } catch (e) {
      setError('Error signing out. Please try again.');
    } finally {
      setLoading(false);
    }
  }

  Future<void> _handleSuccessfulAuth(User user, Session session) async {
    try {
      final userData = await _getUserData(user.id);

      _user = user;
      if (userData != null) {
        _userRole = _parseRole(userData['role']);
      }
      setError(null);
      notifyListeners();
    } catch (e) {
      setError('Error retrieving user data. Please try again.');
    }
  }

  Future<Map<String, dynamic>?> _getUserData(String userId) async {
    try {
      final response = await Supabase.instance.client
          .from('maidmate')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      return response;
    } catch (e) {
      try {
        final response = await Supabase.instance.client
            .from('family_members')
            .select()
            .eq('user_id', userId)
            .maybeSingle();

        return response;
      } catch (e) {
        return null;
      }
    }
  }

  String _mapSignupErrorMessage(String message) {
    switch (message) {
      case 'Password should be at least 6 characters':
        return 'Password must be at least 6 characters long.';
      case 'Invalid email':
        return 'Please enter a valid email address.';
      case 'User already registered':
        return 'A user with this email already exists.';
      default:
        return message;
    }
  }

  String _mapLoginErrorMessage(String message) {
    switch (message) {
      case 'Invalid login credentials':
        return 'Invalid email or password. Please check your credentials.';
      case 'Email not confirmed':
        return 'Please check your email and click the confirmation link before logging in.';
      case 'Too many requests':
        return 'Too many login attempts. Please try again later.';
      case 'Invalid email':
        return 'Please enter a valid email address.';
      default:
        return message;
    }
  }

  bool get canAccessAdmin => _userRole == UserRole.admin;

  bool get canAccessOwner => _userRole == UserRole.owner;

  bool get canAccessCaregiver => _userRole == UserRole.caregiver;
}