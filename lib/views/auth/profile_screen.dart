import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/firestore_service.dart';
import '../../models/user_model.dart';
import '../../controller/auth_controller.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firestoreService = FirestoreService();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  bool _loading = true;
  bool _updating = false;

  UserModel? _currentUser;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  /// Fetch user info from mock service
  Future<void> _loadUser() async {
    final auth = context.read<AuthController>();
    final userId = auth.currentUserId;
    final email = auth.currentEmail;
    
    if (userId == null || email == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }

    try {
      // Try to get existing user from service
      var fetchedUser = await _firestoreService.getUser(userId);
      
      // If user doesn't exist, create a default one
      UserModel userToUse;
      if (fetchedUser == null) {
        userToUse = UserModel(
          id: userId,
          name: email.split('@')[0], // Use email prefix as default name
          email: email,
        );
        // Save it for future use
        await _firestoreService.addUser(userToUse);
      } else {
        userToUse = fetchedUser;
      }
      
      if (mounted) {
        setState(() {
          _currentUser = userToUse;
          _nameController.text = userToUse.name;
          _emailController.text = userToUse.email;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching profile: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Update user name in mock service
  Future<void> _updateUser() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthController>();
    final userId = auth.currentUserId;
    final email = auth.currentEmail;
    
    if (userId == null || email == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must be logged in to update your profile.')),
      );
      return;
    }

    setState(() => _updating = true);

    try {
      final updatedUser = UserModel(
        id: userId,
        name: _nameController.text.trim(),
        email: email, // Keep email from auth controller
      );

      await _firestoreService.updateUser(updatedUser);

      if (mounted) {
        setState(() {
          _currentUser = updatedUser;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _currentUser == null
              ? const Center(
                  child: Text('Unable to load profile. Please login.'),
                )
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      children: [
                        // Name
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Name',
                            border: OutlineInputBorder(),
                          ),
                          validator: (val) => val != null && val.trim().isNotEmpty
                              ? null
                              : 'Enter your name',
                        ),
                        const SizedBox(height: 16),

                        // Email (read-only)
                        TextFormField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            border: OutlineInputBorder(),
                          ),
                          readOnly: true,
                          enabled: false,
                        ),
                        const SizedBox(height: 24),

                        // Update button
                        _updating
                            ? const Center(child: CircularProgressIndicator())
                            : ElevatedButton(
                                onPressed: _updateUser,
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                ),
                                child: const Text('Update Profile'),
                              ),
                      ],
                    ),
                  ),
                ),
    );
  }
}
