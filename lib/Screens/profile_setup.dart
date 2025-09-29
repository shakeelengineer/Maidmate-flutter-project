import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../services/profile_service.dart';
import '../Family_member/set_location.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileSetup extends StatefulWidget {
  final String? role;

  const ProfileSetup({super.key, this.role});

  @override
  State<ProfileSetup> createState() => _ProfileSetupState();
}

class _ProfileSetupState extends State<ProfileSetup> {
  final _formKey = GlobalKey<FormState>();
  final MaidmateService _maidmateService = MaidmateService();
  final supabase = Supabase.instance.client;

  // Store field values
  String fullName = '';
  String phoneNumber = '';
  String email = '';
  String gender = '';
  String dateOfBirth = '';
  String address = '';

  // Controllers for read-only fields
  late TextEditingController _genderController;
  late TextEditingController _dobController;

  // Image picker
  File? _selectedImage;
  final ImagePicker _imagePicker = ImagePicker();
  bool _isLoading = false;
  bool _isEditing = false;
  String? _currentImageUrl;
  bool _hasExistingProfile = false;

  @override
  void initState() {
    super.initState();
    _genderController = TextEditingController();
    _dobController = TextEditingController();
    _loadExistingProfile();
  }

  Future<void> _loadExistingProfile() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = supabase.auth.currentUser;
      if (user != null) {
        // Check if profile exists in database
        final existingProfile = await supabase
            .from('maidmate')
            .select()
            .eq('user_id', user.id)
            .maybeSingle();

        if (existingProfile != null && mounted) {
          setState(() {
            fullName = existingProfile['full_name']?.toString() ?? '';
            phoneNumber = existingProfile['phone_number']?.toString() ?? '';
            email = existingProfile['email']?.toString() ?? user.email ?? '';
            gender = existingProfile['gender']?.toString() ?? '';
            dateOfBirth = existingProfile['date_of_birth']?.toString() ?? '';
            address = existingProfile['address']?.toString() ?? '';
            _currentImageUrl = existingProfile['profile_image_url']?.toString();

            _genderController.text = gender;
            _dobController.text = dateOfBirth;

            _isEditing = true;
            _hasExistingProfile = true;
          });
        } else {
          // No existing profile, set default email from auth
          setState(() {
            email = user.email ?? '';
            _hasExistingProfile = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading profile: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _genderController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      setState(() {
        _isLoading = true;
      });

      try {
        final user = supabase.auth.currentUser;
        if (user == null) {
          throw Exception('User not authenticated');
        }

        String? imageUrl = _currentImageUrl;

        // Upload new image if selected
        if (_selectedImage != null) {
          imageUrl = await _maidmateService.uploadProfileImage(_selectedImage!);
        }

        // Prepare profile data
        final profileData = {
          'user_id': user.id,
          'email': email,
          'full_name': fullName,
          'phone_number': phoneNumber,
          'gender': gender,
          'date_of_birth': dateOfBirth,
          'address': address,
          'profile_image_url': imageUrl,
          'role': widget.role,
          'updated_at': DateTime.now().toIso8601String(),
        };

        if (_hasExistingProfile) {
          // Update existing profile
          await supabase
              .from('maidmate')
              .update(profileData)
              .eq('user_id', user.id);
        } else {
          // Insert new profile
          profileData['created_at'] = DateTime.now().toIso8601String();
          await supabase.from('maidmate').insert(profileData);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile saved successfully!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );

          // Wait a bit before navigating to location setup
          await Future.delayed(const Duration(seconds: 2));
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => SetLocation(role: widget.role),
            ),
          );
        }

      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error saving profile: $e'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image != null && mounted) {
        setState(() {
          _selectedImage = File(image.path);
          _currentImageUrl = null; // Clear existing URL when new image is selected
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _selectDate() async {
    final DateTime initialDate = dateOfBirth.isNotEmpty
        ? _parseDate(dateOfBirth)
        : DateTime.now().subtract(const Duration(days: 365 * 25));

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF172A6A),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF172A6A),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        dateOfBirth =
        "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
        _dobController.text = dateOfBirth;
      });
    }
  }

  DateTime _parseDate(String dateString) {
    try {
      final parts = dateString.split('/');
      if (parts.length == 3) {
        return DateTime(
          int.parse(parts[2]),
          int.parse(parts[1]),
          int.parse(parts[0]),
        );
      }
    } catch (e) {
      print('Error parsing date: $e');
    }
    return DateTime.now().subtract(const Duration(days: 365 * 25));
  }

  Widget _buildProfileImage() {
    if (_selectedImage != null) {
      return Image.file(_selectedImage!, fit: BoxFit.cover);
    } else if (_currentImageUrl != null && _currentImageUrl!.isNotEmpty) {
      return Image.network(_currentImageUrl!, fit: BoxFit.cover);
    } else {
      return const Icon(Icons.person, size: 50, color: Colors.grey);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: const Color(0xFF172A6A),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
        ),
        title: Text(
          _isEditing ? 'Edit Profile' : 'Setup Profile',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Profile Picture
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.grey[300],
                      child: ClipOval(
                        child: _buildProfileImage(),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 3,
                      child: Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.teal,
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 18,
                          ),
                          onPressed: _isLoading ? null : _pickImage,
                          padding: const EdgeInsets.all(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Full Name Field
              TextFormField(
                initialValue: fullName,
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  labelStyle: const TextStyle(color: Colors.grey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                onChanged: (value) => fullName = value,
                onSaved: (value) => fullName = value ?? '',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your full name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Phone Number Field
              TextFormField(
                initialValue: phoneNumber,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  labelStyle: const TextStyle(color: Colors.grey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                onChanged: (value) => phoneNumber = value,
                onSaved: (value) => phoneNumber = value ?? '',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your phone number';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Email Address Field
              TextFormField(
                initialValue: email,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email Address',
                  labelStyle: const TextStyle(color: Colors.grey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                onChanged: (value) => email = value,
                onSaved: (value) => email = value ?? '',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email';
                  }
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Gender Field
              TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Gender',
                    labelStyle: const TextStyle(color: Colors.grey),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    suffixIcon: const Icon(Icons.arrow_drop_down),
                  ),
                  readOnly: true,
                  controller: _genderController,
                  onTap: _isLoading ? null : () {
                    showModalBottomSheet(
                      context: context,
                      builder: (context) => Container(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ListTile(
                              title: const Text('Male'),
                              onTap: () {
                                setState(() {
                                  gender = 'Male';
                                  _genderController.text = gender;
                                });
                                Navigator.pop(context);
                              },
                            ),
                            ListTile(
                              title: const Text('Female'),
                              onTap: () {
                                setState(() {
                                  gender = 'Female';
                                  _genderController.text = gender;
                                });
                                Navigator.pop(context);
                              },
                            ),
                            ListTile(
                              title: const Text('Other'),
                              onTap: () {
                                setState(() {
                                  gender = 'Other';
                                  _genderController.text = gender;
                                });
                                Navigator.pop(context);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  validator: (value) {
                    if (gender.isEmpty) {
                      return 'Please select your gender';
                    }
                    return null;
                  }
              ),

              const SizedBox(height: 16),

              // Date of Birth Field
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Date of Birth',
                  labelStyle: const TextStyle(color: Colors.grey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  suffixIcon: const Icon(Icons.calendar_today),
                ),
                readOnly: true,
                controller: _dobController,
                onTap: _isLoading ? null : _selectDate,
                validator: (value) {
                  if (dateOfBirth.isEmpty) {
                    return 'Please select your date of birth';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Address Field
              TextFormField(
                initialValue: address,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Address',
                  labelStyle: const TextStyle(color: Colors.grey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                onChanged: (value) => address = value,
                onSaved: (value) => address = value ?? '',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your address';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 40),

              // Save Changes Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveChanges,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow.shade600,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 2,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : Text(
                    _isEditing ? 'Update Profile' : 'Save Profile',
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}