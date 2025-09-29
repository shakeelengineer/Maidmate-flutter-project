// ProfileService.dart
import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<Map<String, dynamic>?> fetchCurrentUserProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    try {
      final data = await _client
          .from('maidmate')
          .select()
          .eq('user_id', user.id)
          .single();

      return data as Map<String, dynamic>?;
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST116') {
        print('No profile found for user. Falling back to auth metadata.');
        final meta = _client.auth.currentUser?.userMetadata ?? {};
        return {
          'user_id': user.id,
          'full_name': meta['full_name'] as String?,
          'profile_image_url': meta['avatar_url'] as String?, // Map auth metadata to correct column
          'email': meta['email'] as String?,
        };
      }
      print('Error fetching profile: ${e.message}');
      rethrow;
    }
  }

  Future<String> uploadAvatarAndGetUrl({required File file}) async {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('User must be logged in to upload an avatar.');

    try {
      final String fileName = '${user.id}/avatar_${DateTime.now().millisecondsSinceEpoch}.${file.path.split('.').last}';

      await _client.storage.from('profile-images').upload(
        fileName,
        file,
        fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
      );

      final String publicUrl = _client.storage.from('profile-images').getPublicUrl(fileName);
      return publicUrl;
    } catch (e) {
      print('Error uploading avatar: $e');
      rethrow;
    }
  }

  Future<void> updateDisplayName(String name) async {
    try {
      await _client.auth.updateUser(
        UserAttributes(
          data: {'full_name': name},
        ),
      );
    } catch (e) {
      print('Error updating display name in Auth: $e');
      rethrow;
    }
  }

  Future<void> updateProfile({
    required String fullName,
    String? avatarUrl,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    try {
      await _client
          .from('maidmate')
          .upsert({
        'user_id': user.id,
        'full_name': fullName,
        'profile_image_url': avatarUrl, // Use the correct column name from your table
        'email': user.email ?? '', // Add email field - required by your table
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'user_id');
    } catch (e) {
      print('Error updating profile: $e');
      rethrow;
    }
  }

  Future<void> updateProfileWithoutAvatar({required String fullName}) async {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    try {
      await _client
          .from('maidmate')
          .upsert({
        'user_id': user.id,
        'full_name': fullName,
        'email': user.email ?? '', // Add email field - required by your table
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'user_id');
    } catch (e) {
      print('Error updating profile: $e');
      rethrow;
    }
  }
}