import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io';

class MaidmateService {
  final SupabaseClient supabase = Supabase.instance.client;

  // Create or update maidmate profile
  Future<void> upsertMaidmateProfile({
    required String email,
    required String fullName,
    required String phoneNumber,
    required String gender,
    required String dateOfBirth,
    required String address,
    String? imageUrl,
    String? role,
  }) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('User not authenticated');
    }

    try {
      await supabase.from('maidmate').upsert({
        'user_id': user.id,
        'email': email,
        'full_name': fullName,
        'phone_number': phoneNumber,
        'gender': gender,
        'date_of_birth': dateOfBirth,
        'address': address,
        'profile_image_url': imageUrl,
        'role': role,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Database error: $e');
    }
  }

  // Upload profile image to public bucket
  Future<String?> uploadProfileImage(File imageFile) async {
    final user = supabase.auth.currentUser;
    if (user == null) {
      throw Exception('User must be authenticated to upload images');
    }

    final String fileName =
        'user_${user.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';

    try {
      // Upload to storage (returns the file path, not a response object)
      final path = await supabase.storage
          .from('profile-images')
          .upload(fileName, imageFile,
          fileOptions: const FileOptions(
            upsert: true,
            cacheControl: '3600',
          ));

      // Get public URL for the uploaded file
      final publicUrl =
      supabase.storage.from('profile-images').getPublicUrl(path);

      return publicUrl;
    } catch (e) {
      print('Error uploading image: $e');
      rethrow;
    }
  }

  // Get existing maidmate profile data
  Future<Map<String, dynamic>?> getMaidmateProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) return null;

    try {
      final response = await supabase
          .from('maidmate')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();

      return response;
    } catch (e) {
      print('Error fetching profile: $e');
      return null;
    }
  }

  // Check if user already has a profile
  Future<bool> hasMaidmateProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) return false;

    try {
      final response = await supabase
          .from('maidmate')
          .select('user_id')
          .eq('user_id', user.id);

      return response.isNotEmpty;
    } catch (e) {
      print('Error checking profile existence: $e');
      return false;
    }
  }
}
