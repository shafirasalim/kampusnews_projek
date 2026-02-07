import 'package:flutter/material.dart';
import 'package:projek_mediakampus/features/support/view/support_view.dart';
import 'package:provider/provider.dart';

import '../../auth/view/login_view.dart';
import '../../auth/view/signup_view.dart';
import '../../auth/viewmodel/auth_viewmodel.dart';
import '../viewmodel/profile_viewmodel.dart';
import 'edit_profile.dart';
import '../../history/view/reading_history_view.dart';
import '../../saved/view/saved_news_view.dart';



class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthViewModel>();
      final profileVm = context.read<ProfileViewModel>();

      if (auth.isLoggedIn) {
        profileVm.loadProfile();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final profileVm = context.watch<ProfileViewModel>();

    // 🔐 AMAN: trigger ulang saat login berubah ke logged in
    if (auth.isLoggedIn && !profileVm.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        profileVm.loadProfile();
      });
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: const Text(
          'KampusNews',
          style: TextStyle(color: Colors.white),
        ),
        leading: const Icon(Icons.arrow_back, color: Colors.white),
      ),
      body: profileVm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 24),

                  auth.isLoggedIn
                      ? _profileLoggedIn(profileVm)
                      : _profileGuest(context),

                  if (auth.isLoggedIn) ...[
                    const SizedBox(height: 16),
                    _editProfileCard(context),
                  ],

                  const SizedBox(height: 24),

                  _menuList(context, auth),
                ],
              ),
            ),
    );
  }

  // =========================
  // PROFILE LOGIN
  // =========================
  Widget _profileLoggedIn(ProfileViewModel profileVm) {
    return Column(
      children: [
        CircleAvatar(
          radius: 45,
          backgroundColor: Colors.grey,
          child: profileVm.photoUrl != null &&
                  profileVm.photoUrl!.isNotEmpty
              ? ClipOval(
                  child: Image.network(
                    profileVm.photoUrl!,
                    width: 90,
                    height: 90,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) {
                      return const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 40,
                      );
                    },
                  ),
                )
              : const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 40,
                ),
        ),

        const SizedBox(height: 12),

        Text(
          profileVm.fullNameController.text,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          'NIM. ${profileVm.nimController.text}',
          style: const TextStyle(fontSize: 12),
        ),

        if (profileVm.bioController.text.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            profileVm.bioController.text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],

        if (profileVm.websiteController.text.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            profileVm.websiteController.text,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.blue,
            ),
          ),
        ],
      ],
    );
  }

  // =========================
  // EDIT PROFILE CARD
  // =========================
  Widget _editProfileCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const EditProfileView()),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.15),
                blurRadius: 6,
              ),
            ],
          ),
          child: const Row(
            children: [
              Icon(Icons.edit, color: Colors.blue),
              SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Edit Profile',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 14),
            ],
          ),
        ),
      ),
    );
  }

  // =========================
  // PROFILE GUEST
  // =========================
  Widget _profileGuest(BuildContext context) {
    return Column(
      children: [
        const CircleAvatar(
          radius: 45,
          backgroundColor: Colors.grey,
          child: Icon(
            Icons.person,
            color: Colors.white,
            size: 40,
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LoginView()),
            );
          },
          child: const Text('LOGIN'),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SignupView()),
            );
          },
          child: const Text(
            'Don\'t have an account? Sign Up',
            style: TextStyle(color: Colors.blue),
          ),
        ),
      ],
    );
  }

  // =========================
  // MENU LIST
  // =========================
  Widget _menuList(BuildContext context, AuthViewModel auth) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _menuItem(
            Icons.bookmark, 
            'Saved News',
              onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SavedNewsView()),
              );
            },
            ),
          _menuItem(
            Icons.history, 
            'Reading History',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ReadingHistoryView(),
                ),
              );
            },
            ),
          _menuItem(
            Icons.settings,
            'Help & Support',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SupportView()),
              );
            },
          ),
          if (auth.isLoggedIn)
            _menuItem(
              Icons.logout,
              'Keluar',
              textColor: Colors.red,
              onTap: () async {
                await auth.logout();
                context.read<ProfileViewModel>().resetProfile();
              },
            ),
        ],
      ),
    );
  }

  Widget _menuItem(
    IconData icon,
    String title, {
    Color? textColor,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.15),
              blurRadius: 6,
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: textColor ?? Colors.blue),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(color: textColor),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14),
          ],
        ),
      ),
    );
  }
}
