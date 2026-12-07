
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import 'package:untitled/core/presentation/pages/profile/pages/personal_information_page.dart';

import '../auth/cubit/auth_cubit.dart';
import '../auth/cubit/auth_state.dart';
import '../auth/widgets/fashion_background.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const Color espresso = Color(0xFF29211F);
  static const Color coral = Color(0xFFFF5E62);
  static const Color peach = Color(0xFFFF9966);
  static const Color berry = Color(0xFF91475B);
  static const Color dustyRose = Color(0xFFD7AAA5);
  static const Color ivory = Color(0xFFFFFAF5);
  static const Color softRose = Color(0xFFF7E9E7);

  Future<void> _openEditInformation() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const PersonalInformationPage(),
      ),
    );

    // AuthCubit emits updated data after a successful save.
    // BlocConsumer rebuilds this page automatically.
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.unauthenticated) {
          context.go('/login');
        }
      },
      builder: (context, state) {
        return FashionBackground(
          overlayOpacity: 0.88,
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),

                  const SizedBox(height: 25),

                  _buildProfileCard(
                    userName: state.userName ?? 'User',
                    userEmail: state.userEmail ?? '',
                    photoUrl: state.photoUrl,
                    isUploadingPhoto: state.isUploadingPhoto,
                  ),

                  const SizedBox(height: 30),

                  _buildInformationSection(state),

                  const SizedBox(height: 32),

                  _buildLogoutSection(context, state),

                  const SizedBox(height: 30),

                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 35,
                          height: 1,
                          color: dustyRose.withValues(alpha: 0.7),
                        ),
                        const SizedBox(height: 13),
                        Text(
                          'VOGORA  •  YOUR PERSONAL STYLE',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                            color: espresso.withValues(alpha: 0.45),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ================= HEADER =================

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MY ACCOUNT',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 2.5,
                  fontWeight: FontWeight.w800,
                  color: berry,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'My Profile',
                style: TextStyle(
                  fontSize: 29,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                  color: espresso,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 8),

        TextButton.icon(
          onPressed: _openEditInformation,
          style: TextButton.styleFrom(
            foregroundColor: berry,
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 9,
            ),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: const Icon(
            Icons.edit_outlined,
            size: 25,
          ),
          label: const Text(
            '',
          ),
        ),
      ],
    );
  }

  // ================= PROFILE CARD =================

  Widget _buildProfileCard({
    required String userName,
    required String userEmail,
    String? photoUrl,
    required bool isUploadingPhoto,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            berry,
            Color(0xFFAD6570),
            dustyRose,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: berry.withValues(alpha: 0.18),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [

              GestureDetector(
                onTap: isUploadingPhoto ? null : _pickProfilePhoto,
                child: Stack(
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: ivory,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: ivory.withValues(alpha: 0.8),
                          width: 3,
                        ),
                      ),
                      child: ClipOval(
                        child: photoUrl != null && photoUrl.isNotEmpty
                            ? Image.network(
                          photoUrl,
                          width: 76,
                          height: 76,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;

                            return const Center(
                              child: SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: berry,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.person_rounded,
                              size: 40,
                              color: berry,
                            );
                          },
                        )
                            : const Icon(
                          Icons.person_rounded,
                          size: 40,
                          color: berry,
                        ),
                      ),
                    ),

                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 25,
                        height: 25,
                        decoration: BoxDecoration(
                          color: coral,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: ivory,
                            width: 2,
                          ),
                        ),
                        child: isUploadingPhoto
                            ? const Padding(
                          padding: EdgeInsets.all(5),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                            : const Icon(
                          Icons.camera_alt_rounded,
                          size: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 17),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ivory,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 7),
                    if (userEmail.isNotEmpty)
                      Text(
                        userEmail,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: ivory.withValues(alpha: 0.85),
                          fontSize: 11,
                          height: 1.4,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 23),

          Container(
            height: 1,
            color: ivory.withValues(alpha: 0.22),
          ),

          const SizedBox(height: 17),

          const Row(
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                color: peach,
                size: 19,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Your personal style journey starts here.',
                  style: TextStyle(
                    color: ivory,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= INFORMATION =================

  Widget _buildInformationSection(AuthState state) {
    final name = state.userName?.trim();
    final email = state.userEmail?.trim();
    final gender = state.userGender?.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: ivory.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: dustyRose.withValues(alpha: 0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: espresso.withValues(alpha: 0.035),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildInformationRow(
            label: 'Full Name',
            value: name == null || name.isEmpty
                ? 'Not added'
                : name,
            icon: Icons.person_outline_rounded,
          ),

          _buildInformationDivider(),

          _buildInformationRow(
            label: 'Email Address',
            value: email == null || email.isEmpty
                ? 'Not available'
                : email,
            icon: Icons.mail_outline_rounded,
            locked: true,
          ),

          _buildInformationDivider(),

          _buildInformationRow(
            label: 'Gender',
            value: gender == null || gender.isEmpty
                ? 'Not selected'
                : gender,
            icon: Icons.wc_rounded,
          ),

          _buildInformationDivider(),

          _buildInformationRow(
            label: 'Age',
            value: state.userAge?.toString() ?? 'Not added',
            icon: Icons.cake_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildInformationRow({
    required String label,
    required String value,
    required IconData icon,
    bool locked = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 17),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: softRose,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: berry,
              size: 20,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: berry.withValues(alpha: 0.8),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: espresso,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          if (locked)
            Icon(
              Icons.lock_outline_rounded,
              size: 16,
              color: dustyRose.withValues(alpha: 0.9),
            ),
        ],
      ),
    );
  }

  Widget _buildInformationDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: dustyRose.withValues(alpha: 0.25),
    );
  }

  Future<void> _pickProfilePhoto() async {
    if (context.read<AuthCubit>().state.isUploadingPhoto) {
      return;
    }

    try {
      final picker = ImagePicker();

      final image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
      );

      if (image == null || !mounted) return;

      await context.read<AuthCubit>().uploadProfilePhoto(image);

      if (!mounted) return;

      final currentState = context.read<AuthCubit>().state;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            currentState.photoUrl != null &&
                !currentState.isUploadingPhoto &&
                currentState.errorMessage == null
                ? 'Profile photo updated successfully!'
                : currentState.errorMessage ??
                'Unable to upload profile photo.',
          ),
          backgroundColor: berry,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to select profile photo.'),
        ),
      );
    }
  }

  // ================= LOGOUT =================

  Widget _buildLogoutSection(
      BuildContext context,
      AuthState state,
      ) {
    final isLoading = state.status == AuthStatus.loading;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ACCOUNT',
          style: TextStyle(
            color: berry,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.5,
          ),
        ),

        const SizedBox(height: 15),

        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: ivory.withValues(alpha: 0.93),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: coral.withValues(alpha: 0.25),
            ),
          ),
          child: InkWell(
            onTap: isLoading
                ? null
                : () => _confirmLogout(context),
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 18,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.logout_rounded,
                    color: coral,
                    size: 21,
                  ),

                  const SizedBox(width: 14),

                  const Expanded(
                    child: Text(
                      'Log Out',
                      style: TextStyle(
                        color: coral,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),

                  if (isLoading)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: coral,
                      ),
                    )
                  else
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: coral,
                      size: 14,
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ================= LOGOUT CONFIRMATION =================

  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: ivory,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Log Out?',
            style: TextStyle(
              color: espresso,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: const Text(
            'Are you sure you want to log out of your account?',
            style: TextStyle(
              color: espresso,
              fontSize: 13,
            ),
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: berry,
                      side: const BorderSide(
                        color: dustyRose,
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(dialogContext, false);
                    },
                    child: const Text('Cancel'),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: coral,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                      ),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(dialogContext, true);
                    },
                    child: const Text('Log Out'),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );

    if (shouldLogout == true && context.mounted) {
      await context.read<AuthCubit>().logout();
    }
  }
}
