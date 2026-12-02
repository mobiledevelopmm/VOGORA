
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/services/style_profile_service.dart';
import '../auth/widgets/fashion_background.dart';
import '../body measurements/body_measurements_page.dart';
import '../body measurements/cubit/body_measurements_cubit.dart';
import 'cubit/choose_undertone_cubit.dart';
import 'cubit/choose_undertone_state.dart';

class ChooseUndertonePage extends StatelessWidget {
  final bool isEditing;

  const ChooseUndertonePage({
    super.key,
    this.isEditing = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChooseUndertoneCubit(
        StyleProfileService(),
      )..loadSavedUndertone(),
      child: _ChooseUndertoneView(
        isEditing: isEditing,
      ),
    );
  }
}

class _ChooseUndertoneView extends StatefulWidget {
  final bool isEditing;

  const _ChooseUndertoneView({
    required this.isEditing,
  });

  @override
  State<_ChooseUndertoneView> createState() =>
      _ChooseUndertoneViewState();
}

class _ChooseUndertoneViewState extends State<_ChooseUndertoneView> {
  static const Color berry = Color(0xFF91475B);
  static const Color espresso = Color(0xFF29211F);
  static const Color secondary = Color(0xFF796B65);
  static const Color cream = Color(0xFFFFFAF5);

  final List<_UndertoneOption> undertones = [
    _UndertoneOption(
      name: 'Cool',
      description: 'Pink, red or bluish undertones',
      detail: 'Colors like lavender, blue and rose may suit you.',
      icon: Icons.ac_unit_rounded,
      background: const Color(0xFFE9EDF8),
      accent: const Color(0xFF7186B5),
      palette: const [
        Color(0xFFB8C8E5),
        Color(0xFF899CC5),
        Color(0xFFD5B9D8),
        Color(0xFFE7C5CC),
      ],
    ),
    _UndertoneOption(
      name: 'Warm',
      description: 'Golden, yellow or peach undertones',
      detail: 'Colors like coral, olive and warm beige may suit you.',
      icon: Icons.wb_sunny_rounded,
      background: const Color(0xFFF9E9DA),
      accent: const Color(0xFFB8794A),
      palette: const [
        Color(0xFFE6AD83),
        Color(0xFFD18B65),
        Color(0xFFB5A16E),
        Color(0xFFE9D1A7),
      ],
    ),
    _UndertoneOption(
      name: 'Neutral',
      description: 'A balance of cool and warm undertones',
      detail: 'You may enjoy a balanced mix of soft colors.',
      icon: Icons.balance_rounded,
      background: const Color(0xFFE9EDE5),
      accent: const Color(0xFF75866D),
      palette: const [
        Color(0xFFB5BDAA),
        Color(0xFFC9B6A6),
        Color(0xFFD6B7B5),
        Color(0xFFAAA99B),
      ],
    ),
  ];

  Future<void> _continue() async {
    final cubit = context.read<ChooseUndertoneCubit>();
    final undertone = cubit.state.selectedUndertone;

    if (undertone == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please choose your undertone first.'),
          backgroundColor: berry,
        ),
      );
      return;
    }

    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => BodyMeasurementsCubit(
            StyleProfileService(),
          ),
          child: BodyMeasurementsPage(
            undertone: undertone,
            isEditing: widget.isEditing,
          ),
        ),
      ),
    );

    if (!mounted) return;

    if (widget.isEditing && result == true) {
      Navigator.of(context).pop(true);
    }
  }

  void _showUndertoneGuide() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.88,
          ),
          decoration: const BoxDecoration(
            color: cream,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(21, 12, 21, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD8C9C2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 19),
                  Row(
                    children: [
                      Container(
                        width: 47,
                        height: 47,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2DFDB),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Icon(
                          Icons.palette_outlined,
                          color: berry,
                          size: 25,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'UNDERTONE GUIDE',
                              style: TextStyle(
                                color: berry,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.4,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Find Your Undertone',
                              style: TextStyle(
                                color: espresso,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: secondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 13),
                  const Text(
                    'Not sure which undertone you have? '
                        'Try these simple checks in natural daylight '
                        'to help you make a choice.',
                    style: TextStyle(
                      color: secondary,
                      fontSize: 12,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _guideCard(
                    number: '01',
                    title: 'Check Your Veins',
                    description:
                    'Look at the veins on the inside of your wrist.',
                    points: const [
                      _GuidePoint(
                        color: Color(0xFF7186B5),
                        title: 'Blue or Purple',
                        subtitle: 'Usually Cool',
                      ),
                      _GuidePoint(
                        color: Color(0xFF84966B),
                        title: 'Green',
                        subtitle: 'Usually Warm',
                      ),
                      _GuidePoint(
                        color: Color(0xFFB39A85),
                        title: 'A mix of both',
                        subtitle: 'Usually Neutral',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _guideCard(
                    number: '02',
                    title: 'Try Gold and Silver',
                    description:
                    'Think about which jewelry makes your skin '
                        'look more naturally radiant.',
                    points: const [
                      _GuidePoint(
                        color: Color(0xFFB7C4D8),
                        title: 'Silver Jewelry',
                        subtitle: 'Usually Cool',
                      ),
                      _GuidePoint(
                        color: Color(0xFFD9B66E),
                        title: 'Gold Jewelry',
                        subtitle: 'Usually Warm',
                      ),
                      _GuidePoint(
                        color: Color(0xFFB8A99A),
                        title: 'Both look good',
                        subtitle: 'Usually Neutral',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _guideCard(
                    number: '03',
                    title: 'Look in Natural Light',
                    description:
                    'Without makeup, look at your skin near a '
                        'window during daylight. Avoid colored lighting.',
                    points: const [
                      _GuidePoint(
                        color: Color(0xFFD6A0A9),
                        title: 'Pink or Rosy',
                        subtitle: 'Often Cool',
                      ),
                      _GuidePoint(
                        color: Color(0xFFE2BE81),
                        title: 'Golden or Yellow',
                        subtitle: 'Often Warm',
                      ),
                      _GuidePoint(
                        color: Color(0xFFB9AD9C),
                        title: 'Neither is obvious',
                        subtitle: 'Possibly Neutral',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1E8DE),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.lightbulb_outline_rounded,
                              color: berry,
                              size: 18,
                            ),
                            SizedBox(width: 7),
                            Text(
                              'A little tip',
                              style: TextStyle(
                                color: espresso,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 7),
                        Text(
                          'Your skin tone and undertone are different. '
                              'Skin tone describes how light or deep your '
                              'skin looks, while undertone describes the '
                              'subtle color beneath your skin.',
                          style: TextStyle(
                            color: secondary,
                            fontSize: 11,
                            height: 1.55,
                          ),
                        ),
                        SizedBox(height: 7),
                        Text(
                          'These tests are only general guides. '
                              'No single test can determine your undertone '
                              'perfectly. Compare the results together.',
                          style: TextStyle(
                            color: secondary,
                            fontSize: 10,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 49,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: berry,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Got It',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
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

  Widget _guideCard({
    required String number,
    required String title,
    required String description,
    required List<_GuidePoint> points,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFEDE1DC),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 29,
                height: 29,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E3DF),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  number,
                  style: const TextStyle(
                    color: berry,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: espresso,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              color: secondary,
              fontSize: 10,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          ...points.map(
                (point) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(
                children: [
                  Container(
                    width: 13,
                    height: 13,
                    decoration: BoxDecoration(
                      color: point.color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFD8CEC8),
                        width: 0.7,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      point.title,
                      style: const TextStyle(
                        color: espresso,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    point.subtitle,
                    style: const TextStyle(
                      color: secondary,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ChooseUndertoneCubit, ChooseUndertoneState>(
      listenWhen: (previous, current) =>
      previous.status != current.status &&
          current.status == ChooseUndertoneStatus.failure,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.errorMessage ?? 'Something went wrong.'),
            backgroundColor: berry,
          ),
        );
      },
      child: FashionBackground(
        overlayOpacity: 0.90,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Center(
                          child: Text(
                            'VOGORA',
                            style: TextStyle(
                              color: berry,
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Center(
                          child: Icon(
                            Icons.palette_outlined,
                            color: berry,
                            size: 43,
                          ),
                        ),
                        const SizedBox(height: 13),
                        Text(
                          widget.isEditing
                              ? 'Update Your\nColor Story'
                              : 'Discover Your\nPerfect Color Story',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: espresso,
                            fontSize: 27,
                            height: 1.2,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          widget.isEditing
                              ? 'Update your undertone to refresh your personal style profile.'
                              : 'Choose your skin undertone to help us suggest colors that complement your look.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: secondary,
                            fontSize: 13,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 25),
                        BlocBuilder<ChooseUndertoneCubit, ChooseUndertoneState>(
                          builder: (context, state) {
                            if (state.status == ChooseUndertoneStatus.loading) {
                              return const Padding(
                                padding: EdgeInsets.all(35),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: berry,
                                  ),
                                ),
                              );
                            }

                            return Column(
                              children: undertones.map(
                                    (option) => Padding(
                                  padding: const EdgeInsets.only(bottom: 13),
                                  child: _buildUndertoneCard(
                                    option,
                                    state.selectedUndertone,
                                  ),
                                ),
                              ).toList(),
                            );
                          },
                        ),
                        const SizedBox(height: 5),
                        const Center(
                          child: Text(
                            'Not sure? You can explore and change your choice later.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: secondary,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _buildContinueButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.85),
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFE8DAD5),
              ),
            ),
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: espresso,
                size: 17,
              ),
            ),
          ),
          const Spacer(),
          Text(
            widget.isEditing
                ? 'EDIT STYLE PROFILE'
                : 'STYLE PERSONALIZATION',
            style: const TextStyle(
              color: secondary,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: _showUndertoneGuide,
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: const Color(0xFFE8DAD5),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.help_outline_rounded,
                    size: 16,
                    color: berry,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'Guide',
                    style: TextStyle(
                      color: berry,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUndertoneCard(
      _UndertoneOption option,
      String? selectedUndertone,
      ) {
    final isSelected = selectedUndertone == option.name;

    return GestureDetector(
      onTap: () {
        context.read<ChooseUndertoneCubit>().selectUndertone(option.name);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: option.background.withValues(
            alpha: isSelected ? 1 : 0.78,
          ),
          borderRadius: BorderRadius.circular(21),
          border: Border.all(
            color: isSelected
                ? option.accent
                : Colors.white.withValues(alpha: 0.9),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: option.accent.withValues(alpha: 0.09),
              blurRadius: 13,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 53,
              height: 53,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                option.icon,
                color: option.accent,
                size: 27,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.name,
                    style: TextStyle(
                      color: option.accent,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    option.description,
                    style: const TextStyle(
                      color: espresso,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: option.palette.map((color) {
                      return Container(
                        width: 18,
                        height: 18,
                        margin: const EdgeInsets.only(right: 5),
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white,
                            width: 1.5,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    option.detail,
                    style: const TextStyle(
                      color: secondary,
                      fontSize: 9,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 5),
            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.circle_outlined,
              color: isSelected ? option.accent : Colors.black26,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContinueButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 18),
      child: SizedBox(
        width: double.infinity,
        height: 53,
        child: BlocBuilder<ChooseUndertoneCubit, ChooseUndertoneState>(
          builder: (context, state) {
            final isSaving =
                state.status == ChooseUndertoneStatus.saving;
            final isLoading =
                state.status == ChooseUndertoneStatus.loading;

            return ElevatedButton(
              onPressed: isSaving || isLoading ? null : _continue,
              style: ElevatedButton.styleFrom(
                backgroundColor: berry,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: isSaving
                  ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
                  : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.isEditing
                        ? 'SAVE & CONTINUE'
                        : 'CONTINUE',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(width: 9),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _GuidePoint {
  final Color color;
  final String title;
  final String subtitle;

  const _GuidePoint({
    required this.color,
    required this.title,
    required this.subtitle,
  });
}

class _UndertoneOption {
  final String name;
  final String description;
  final String detail;
  final IconData icon;
  final Color background;
  final Color accent;
  final List<Color> palette;

  const _UndertoneOption({
    required this.name,
    required this.description,
    required this.detail,
    required this.icon,
    required this.background,
    required this.accent,
    required this.palette,
  });
}
