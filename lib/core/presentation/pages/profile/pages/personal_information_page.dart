
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/cubit/auth_cubit.dart';
import '../../auth/cubit/auth_state.dart';
import '../../auth/widgets/fashion_background.dart';

class PersonalInformationPage extends StatefulWidget {
  const PersonalInformationPage({super.key});

  @override
  State<PersonalInformationPage> createState() =>
      _PersonalInformationPageState();
}

class _PersonalInformationPageState
    extends State<PersonalInformationPage> {
  static const Color espresso = Color(0xFF29211F);
  static const Color berry = Color(0xFF91475B);
  static const Color coral = Color(0xFFFF5E62);
  static const Color dustyRose = Color(0xFFD7AAA5);
  static const Color ivory = Color(0xFFFFFAF5);
  static const Color softRose = Color(0xFFF7E9E7);

  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String _selectedGender = 'Female';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    final state = context.read<AuthCubit>().state;

    _nameController.text = state.userName ?? '';
    _ageController.text = state.userAge?.toString() ?? '';
    _selectedGender = state.userGender ?? 'Female';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  void _dismissKeyboard() {
    FocusScope.of(context).unfocus();
  }

  Future<void> _saveChanges() async {
    _dismissKeyboard();

    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) return;

    final ageText = _ageController.text.trim();
    final int? age = ageText.isEmpty ? null : int.tryParse(ageText);

    setState(() {
      _isSaving = true;
    });

    try {
      await context.read<AuthCubit>().updatePersonalInfo(
        name: _nameController.text.trim(),
        gender: _selectedGender,
        age: age,
      );

      if (!mounted) return;

      final state = context.read<AuthCubit>().state;

      if (state.status == AuthStatus.authenticated) {
        // Return to Profile Page after successful update.
        Navigator.pop(context, true);
      } else {
        setState(() {
          _isSaving = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              state.errorMessage ??
                  'Unable to update your information. Please try again.',
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to update your information. Please try again.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = context.select(
          (AuthCubit cubit) => cubit.state.userEmail ?? '',
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GestureDetector(
        onTap: _dismissKeyboard,
        behavior: HitTestBehavior.translucent,
        child: FashionBackground(
          overlayOpacity: 0.90,
          child: SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 35),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildIntro(),
                          const SizedBox(height: 30),

                          _buildSectionLabel('PERSONAL DETAILS'),
                          const SizedBox(height: 15),

                          _buildNameField(),
                          const SizedBox(height: 20),

                          _buildGenderSelector(),
                          const SizedBox(height: 20),

                          _buildAgeField(),
                          const SizedBox(height: 30),

                          _buildSectionLabel('ACCOUNT'),
                          const SizedBox(height: 15),

                          _buildEmailField(email),
                          const SizedBox(height: 35),

                          _buildSaveButton(),
                          const SizedBox(height: 10),

                          _buildCancelButton(),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 22, 8),
      child: Row(
        children: [
          InkWell(
            onTap: _isSaving
                ? null
                : () {
              _dismissKeyboard();
              Navigator.pop(context, false);
            },
            borderRadius: BorderRadius.circular(30),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: ivory.withValues(alpha: 0.85),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: espresso,
                size: 21,
              ),
            ),
          ),
          const Spacer(),
          const Text(
            'EDIT PROFILE',
            style: TextStyle(
              color: berry,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 2.2,
            ),
          ),
        ],
      ),
    );
  }

  // INTRO
  Widget _buildIntro() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'YOUR PROFILE',
          style: TextStyle(
            color: berry,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.8,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Make it yours.',
          style: TextStyle(
            color: espresso,
            fontSize: 32,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.1,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Keep your personal details up to date.',
          style: TextStyle(
            color: espresso.withValues(alpha: 0.65),
            fontSize: 13,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 20),
        Container(
          width: 48,
          height: 3,
          decoration: BoxDecoration(
            color: coral,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
      ],
    );
  }

  // SECTION LABEL
  Widget _buildSectionLabel(String label) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: berry,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.8,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            height: 1,
            color: dustyRose.withValues(alpha: 0.45),
          ),
        ),
      ],
    );
  }

  // NAME FIELD
  Widget _buildNameField() {
    return _buildFieldContainer(
      title: 'FULL NAME',
      child: TextFormField(
        controller: _nameController,
        keyboardType: TextInputType.name,
        textCapitalization: TextCapitalization.words,
        style: _inputTextStyle(),
        decoration: _inputDecoration(
          hint: 'Enter your full name',
          icon: Icons.person_outline_rounded,
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter your name.';
          }
          return null;
        },
      ),
    );
  }

  // AGE FIELD
  Widget _buildAgeField() {
    return _buildFieldContainer(
      title: 'AGE',
      trailing: 'OPTIONAL',
      child: TextFormField(
        controller: _ageController,
        keyboardType: TextInputType.number,
        style: _inputTextStyle(),
        decoration: _inputDecoration(
          hint: 'Enter your age',
          icon: Icons.cake_outlined,
        ),
        validator: (value) {
          final text = value?.trim() ?? '';

          if (text.isEmpty) return null;

          final age = int.tryParse(text);

          if (age == null || age < 1 || age > 120) {
            return 'Enter an age between 1 and 120.';
          }

          return null;
        },
      ),
    );
  }

  // GENDER SELECTOR
  Widget _buildGenderSelector() {
    return _buildFieldContainer(
      title: 'GENDER',
      child: Row(
        children: [
          Expanded(
            child: _genderOption('Female', Icons.female_rounded),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _genderOption('Male', Icons.male_rounded),
          ),
        ],
      ),
    );
  }

  Widget _genderOption(String gender, IconData icon) {
    final selected = _selectedGender == gender;

    return InkWell(
      onTap: _isSaving
          ? null
          : () {
        setState(() {
          _selectedGender = gender;
        });
      },
      borderRadius: BorderRadius.circular(15),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: selected ? berry : softRose.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected
                ? berry
                : dustyRose.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 21,
              color: selected ? ivory : berry,
            ),
            const SizedBox(width: 7),
            Text(
              gender,
              style: TextStyle(
                color: selected ? ivory : espresso,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (selected) ...[
              const SizedBox(width: 6),
              const Icon(
                Icons.check_circle_rounded,
                color: ivory,
                size: 15,
              ),
            ],
          ],
        ),
      ),
    );
  }

  // EMAIL FIELD
  Widget _buildEmailField(String email) {
    return _buildFieldContainer(
      title: 'EMAIL ADDRESS',
      trailing: 'VERIFIED ACCOUNT',
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 16,
        ),
        decoration: BoxDecoration(
          color: softRose.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: dustyRose.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.mail_outline_rounded,
              color: berry,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                email.isEmpty ? 'No email available' : email,
                style: TextStyle(
                  color: espresso.withValues(alpha: 0.75),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(
              Icons.lock_outline_rounded,
              color: dustyRose,
              size: 17,
            ),
          ],
        ),
      ),
    );
  }

  // FIELD CONTAINER
  Widget _buildFieldContainer({
    required String title,
    required Widget child,
    String? trailing,
  }) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: ivory.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: dustyRose.withValues(alpha: 0.32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: berry,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                ),
              ),
              const Spacer(),
              if (trailing != null)
                Text(
                  trailing,
                  style: TextStyle(
                    color: espresso.withValues(alpha: 0.42),
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 13),
          child,
        ],
      ),
    );
  }

  // INPUT STYLE
  TextStyle _inputTextStyle() {
    return const TextStyle(
      color: espresso,
      fontSize: 14,
      fontWeight: FontWeight.w600,
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: espresso.withValues(alpha: 0.38),
        fontSize: 13,
        fontWeight: FontWeight.w400,
      ),
      prefixIcon: Icon(
        icon,
        color: berry,
        size: 20,
      ),
      filled: true,
      fillColor: softRose.withValues(alpha: 0.65),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: dustyRose.withValues(alpha: 0.35),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: berry,
          width: 1.3,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.redAccent,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.redAccent,
          width: 1.2,
        ),
      ),
    );
  }

  // SAVE BUTTON
  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _isSaving ? null : _saveChanges,
        style: ElevatedButton.styleFrom(
          backgroundColor: berry,
          foregroundColor: ivory,
          disabledBackgroundColor: dustyRose,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: _isSaving
            ? const SizedBox(
          width: 21,
          height: 21,
          child: CircularProgressIndicator(
            color: ivory,
            strokeWidth: 2,
          ),
        )
            : const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'SAVE CHANGES',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              ),
            ),
            SizedBox(width: 10),
            Icon(
              Icons.arrow_forward_rounded,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  // CANCEL BUTTON
  Widget _buildCancelButton() {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: TextButton(
        onPressed: _isSaving
            ? null
            : () {
          _dismissKeyboard();
          Navigator.pop(context, false);
        },
        child: const Text(
          'CANCEL',
          style: TextStyle(
            color: berry,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}
