import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../theme/app_colors.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _nameController = TextEditingController();
  final _userService = UserService();

  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile(String uid) async {
    setState(() => _isSaving = true);

    try {
      await _userService.updateDisplayName(uid, _nameController.text);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully!')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to update profile.')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('My Account')),
      body: user == null
          ? const Center(child: Text('Please log in to view your account.'))
          : StreamBuilder(
              stream: _userService.watchProfile(user.uid),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Unable to load profile.'));
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final data = snapshot.data!.data();

                if (data == null) {
                  return const Center(child: Text('Profile not found.'));
                }

                final displayName = data['displayName'] as String? ?? '';

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.all(24),
                      children: [
                        const Icon(
                          Icons.account_circle,
                          size: 90,
                          color: AppColors.primary,
                        ),
                        const SizedBox(height: 16),

                        const Text(
                          'My Account',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 32),

                        TextFormField(
                          initialValue: user.email ?? '',
                          readOnly: true,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            border: OutlineInputBorder(),
                          ),
                        ),

                        const SizedBox(height: 20),

                        TextFormField(
                          controller: _nameController,
                          maxLength: 100,
                          decoration: InputDecoration(
                            labelText: 'Display Name',
                            hintText: displayName.isEmpty
                                ? 'Enter your name'
                                : displayName,
                            border: const OutlineInputBorder(),
                          ),
                        ),

                        const SizedBox(height: 20),

                        ElevatedButton(
                          onPressed: _isSaving
                              ? null
                              : () => _saveProfile(user.uid),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                          ),
                          child: Text(_isSaving ? 'Saving...' : 'Save Profile'),
                        ),

                        const SizedBox(height: 16),

                        OutlinedButton(
                          onPressed: () async {
                            await AuthService().logout();

                            if (!context.mounted) return;

                            Navigator.of(context)
                                .popUntil((route) => route.isFirst);
                          },
                          child: const Text('Log Out'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
