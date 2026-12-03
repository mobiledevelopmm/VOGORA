
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../auth/cubit/auth_cubit.dart';
import '../auth/widgets/fashion_background.dart';
import 'body_shape_result_page.dart';
import 'cubit/body_measurements_cubit.dart';
import 'cubit/body_measurements_state.dart';

class BodyMeasurementsPage extends StatefulWidget {
  final String undertone;
  final bool isEditing;

  const BodyMeasurementsPage({
    super.key,
    required this.undertone,
    this.isEditing = false,
  });

  @override
  State<BodyMeasurementsPage> createState() =>
      _BodyMeasurementsPageState();
}

class _BodyMeasurementsPageState extends State<BodyMeasurementsPage> {
  static const Color coral = Color(0xFFFF5E62);
  static const Color berry = Color(0xFF91475B);
  static const Color espresso = Color(0xFF29211F);
  static const Color secondary = Color(0xFF796B65);
  static const Color softRose = Color(0xFFF7E9E7);

  final _formKey = GlobalKey<FormState>();

  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _shoulderController = TextEditingController();
  final _bustController = TextEditingController();
  final _waistController = TextEditingController();
  final _hipController = TextEditingController();

  String _heightUnit = 'cm';
  String _weightUnit = 'kg';
  String _shoulderUnit = 'cm';
  String _bustUnit = 'cm';
  String _waistUnit = 'cm';
  String _hipUnit = 'cm';

  @override
  void initState() {
    super.initState();

    if (widget.isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadSavedMeasurements();
      });
    }
  }

  Future<void> _loadSavedMeasurements() async {
    final cubit = context.read<BodyMeasurementsCubit>();

    await cubit.loadSavedMeasurements();

    if (!mounted) return;

    final state = cubit.state;

    setState(() {
      _heightController.text = state.height?.toString() ?? '';
      _weightController.text = state.weight?.toString() ?? '';
      _shoulderController.text = state.shoulder?.toString() ?? '';
      _bustController.text = state.bust?.toString() ?? '';
      _waistController.text = state.waist?.toString() ?? '';
      _hipController.text = state.hip?.toString() ?? '';

      _heightUnit = state.heightUnit ?? 'cm';
      _weightUnit = state.weightUnit ?? 'kg';
      _shoulderUnit = state.shoulderUnit ?? 'cm';
      _bustUnit = state.bustUnit ?? 'cm';
      _waistUnit = state.waistUnit ?? 'cm';
      _hipUnit = state.hipUnit ?? 'cm';
    });
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    _shoulderController.dispose();
    _bustController.dispose();
    _waistController.dispose();
    _hipController.dispose();
    super.dispose();
  }

  // Convert the entered value when its unit changes.
  void _changeUnit({
    required TextEditingController controller,
    required String oldUnit,
    required String newUnit,
  }) {
    if (oldUnit == newUnit) return;

    final value = double.tryParse(controller.text);

    if (value != null && value > 0) {
      double converted = value;

      if (oldUnit == 'cm' && newUnit == 'in') {
        converted = value / 2.54;
      } else if (oldUnit == 'in' && newUnit == 'cm') {
        converted = value * 2.54;
      } else if (oldUnit == 'kg' && newUnit == 'lb') {
        converted = value * 2.20462;
      } else if (oldUnit == 'lb' && newUnit == 'kg') {
        converted = value / 2.20462;
      }

      controller.text = converted.toStringAsFixed(1);
    }
  }

  void _updateUnit({
    required String newUnit,
    required String oldUnit,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
  }) {
    if (newUnit == oldUnit) return;

    _changeUnit(
      controller: controller,
      oldUnit: oldUnit,
      newUnit: newUnit,
    );

    setState(() {
      onChanged(newUnit);
    });
  }

  String? _validateMeasurement(
      String? value, {
        required bool isRequired,
      }) {
    if (value == null || value.trim().isEmpty) {
      return isRequired ? 'This measurement is required' : null;
    }

    final number = double.tryParse(value);

    if (number == null || number <= 0) {
      return 'Enter a valid measurement';
    }

    return null;
  }

  Future<void> _onCalculate() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final cubit = context.read<BodyMeasurementsCubit>();

    final gender =
        context.read<AuthCubit>().state.userGender ?? 'Female';

    final success = await cubit.calculateAndSave(
      gender: gender,
      undertone: widget.undertone,
      height: double.tryParse(_heightController.text) ?? 0.0,
      weight: double.tryParse(_weightController.text) ?? 0.0,
      shoulder: double.tryParse(_shoulderController.text) ?? 0.0,
      bust: double.parse(_bustController.text),
      waist: double.parse(_waistController.text),
      hip: double.parse(_hipController.text),
      heightUnit: _heightUnit,
      weightUnit: _weightUnit,
      shoulderUnit: _shoulderUnit,
      bustUnit: _bustUnit,
      waistUnit: _waistUnit,
      hipUnit: _hipUnit,
    );

    if (!mounted || !success) return;

    final bodyShape = cubit.state.bodyShape;

    if (bodyShape == null) return;

    if (widget.isEditing) {
      Navigator.of(context, rootNavigator: true).pop(true);
      return;
    }

    Navigator.of(context, rootNavigator: true).pushReplacement(
      MaterialPageRoute(
        builder: (_) => BodyShapeResultPage(
          bodyShape: bodyShape,
          gender: gender,
          undertone: widget.undertone,
          showHomeButton: !widget.isEditing,
        ),
      ),
    );
  }

  // Individual measurement field with its own unit selector.
  Widget _buildMeasurementField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required bool isRequired,
    required String selectedUnit,
    required List<String> availableUnits,
    required ValueChanged<String> onUnitChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: espresso,
                      ),
                    ),
                  ),
                  if (isRequired)
                    const Text(
                      ' *',
                      style: TextStyle(
                        color: coral,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  else
                    const Padding(
                      padding: EdgeInsets.only(left: 6),
                      child: Text(
                        'Optional',
                        style: TextStyle(
                          color: secondary,
                          fontSize: 10,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: availableUnits.map((unit) {
                final isSelected = selectedUnit == unit;

                return Padding(
                  padding: const EdgeInsets.only(left: 5),
                  child: GestureDetector(
                    onTap: () {
                      _updateUnit(
                        newUnit: unit,
                        oldUnit: selectedUnit,
                        controller: controller,
                        onChanged: onUnitChanged,
                      );
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? berry : Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? berry
                              : const Color(0xFFE9D9D6),
                        ),
                      ),
                      child: Text(
                        unit,
                        style: TextStyle(
                          color: isSelected ? Colors.white : secondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
          ),
          inputFormatters: [
            FilteringTextInputFormatter.allow(
              RegExp(r'^\d*\.?\d*'),
            ),
          ],
          validator: (value) => _validateMeasurement(
            value,
            isRequired: isRequired,
          ),
          decoration: InputDecoration(
            hintText: hint,
            suffixText: selectedUnit,
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.85),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 15,
            ),
            hintStyle: const TextStyle(
              color: Color(0xFFB4A7A2),
              fontSize: 12,
            ),
            suffixStyle: const TextStyle(
              color: berry,
              fontWeight: FontWeight.w700,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(
                color: Color(0xFFE9D9D6),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(
                color: Color(0xFFE9D9D6),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(
                color: berry,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: coral),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: espresso,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 11,
            color: secondary,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final gender =
        context.watch<AuthCubit>().state.userGender ?? 'Female';

    final isMale = gender.toLowerCase() == 'male';

    return BlocListener<BodyMeasurementsCubit, BodyMeasurementsState>(
      listener: (context, state) {
        if (state.status == BodyMeasurementsStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.errorMessage ?? 'Something went wrong.',
              ),
              backgroundColor: coral,
            ),
          );
        }
      },
      child: FashionBackground(
        overlayOpacity: 0.88,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: berry,
                            size: 20,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            widget.isEditing
                                ? 'EDIT BODY PROFILE'
                                : 'BODY MEASUREMENTS',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: berry,
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        22,
                        12,
                        22,
                        28,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Introduction
                            Text(
                              widget.isEditing
                                  ? 'Update Your\nBody Profile'
                                  : 'Let’s Find Your\nBody Shape',
                              style: const TextStyle(
                                color: espresso,
                                fontSize: 27,
                                height: 1.2,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 9),
                            Text(
                              widget.isEditing
                                  ? 'Update your measurements to keep your '
                                  'personal style profile accurate.'
                                  : 'Enter your body measurements to discover '
                                  'the styles that complement your shape.',
                              style: const TextStyle(
                                color: secondary,
                                fontSize: 12,
                                height: 1.6,
                              ),
                            ),

                            const SizedBox(height: 20),

                            // Gender and undertone
                            Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: softRose.withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(17),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.checkroom_rounded,
                                    color: berry,
                                    size: 25,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          gender,
                                          style: const TextStyle(
                                            color: espresso,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          'Undertone: ${widget.undertone}',
                                          style: const TextStyle(
                                            color: secondary,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 25),

                            // Additional measurements
                            _buildSectionTitle(
                              'Additional Information',
                              'You can skip these if you do not know them.',
                            ),

                            const SizedBox(height: 15),

                            _buildMeasurementField(
                              label: 'Height',
                              hint: 'Enter your height',
                              controller: _heightController,
                              isRequired: false,
                              selectedUnit: _heightUnit,
                              availableUnits: const ['cm', 'in'],
                              onUnitChanged: (value) {
                                _heightUnit = value;
                              },
                            ),

                            const SizedBox(height: 15),

                            _buildMeasurementField(
                              label: 'Weight',
                              hint: 'Enter your weight',
                              controller: _weightController,
                              isRequired: false,
                              selectedUnit: _weightUnit,
                              availableUnits: const ['kg', 'lb'],
                              onUnitChanged: (value) {
                                _weightUnit = value;
                              },
                            ),

                            const SizedBox(height: 15),

                            _buildMeasurementField(
                              label: 'Shoulder',
                              hint: 'Enter shoulder measurement',
                              controller: _shoulderController,
                              isRequired: false,
                              selectedUnit: _shoulderUnit,
                              availableUnits: const ['cm', 'in'],
                              onUnitChanged: (value) {
                                _shoulderUnit = value;
                              },
                            ),

                            const SizedBox(height: 25),

                            // Required measurements
                            _buildSectionTitle(
                              'Body Shape Measurements',
                              'These three measurements are required.',
                            ),

                            const SizedBox(height: 15),

                            _buildMeasurementField(
                              label: isMale ? 'Chest' : 'Bust',
                              hint:
                              'Enter your ${isMale ? 'chest' : 'bust'} measurement',
                              controller: _bustController,
                              isRequired: true,
                              selectedUnit: _bustUnit,
                              availableUnits: const ['cm', 'in'],
                              onUnitChanged: (value) {
                                _bustUnit = value;
                              },
                            ),

                            const SizedBox(height: 15),

                            _buildMeasurementField(
                              label: 'Waist',
                              hint: 'Enter your waist measurement',
                              controller: _waistController,
                              isRequired: true,
                              selectedUnit: _waistUnit,
                              availableUnits: const ['cm', 'in'],
                              onUnitChanged: (value) {
                                _waistUnit = value;
                              },
                            ),

                            const SizedBox(height: 15),

                            _buildMeasurementField(
                              label: 'Hip',
                              hint: 'Enter your hip measurement',
                              controller: _hipController,
                              isRequired: true,
                              selectedUnit: _hipUnit,
                              availableUnits: const ['cm', 'in'],
                              onUnitChanged: (value) {
                                _hipUnit = value;
                              },
                            ),

                            const SizedBox(height: 13),

                            const Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.info_outline_rounded,
                                  color: berry,
                                  size: 16,
                                ),
                                SizedBox(width: 7),
                                Expanded(
                                  child: Text(
                                    'Bust/Chest, Waist and Hip are required '
                                        'to calculate your body shape.',
                                    style: TextStyle(
                                      color: secondary,
                                      fontSize: 10,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 28),

                            // Save / Calculate button
                            BlocBuilder<
                                BodyMeasurementsCubit,
                                BodyMeasurementsState>(
                              builder: (context, state) {
                                final isSaving =
                                    state.status ==
                                        BodyMeasurementsStatus.saving;

                                final isLoading =
                                    state.status ==
                                        BodyMeasurementsStatus.loading;

                                final isBusy = isSaving || isLoading;

                                return SizedBox(
                                  width: double.infinity,
                                  height: 54,
                                  child: ElevatedButton(
                                    onPressed:
                                    isBusy ? null : _onCalculate,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: berry,
                                      foregroundColor: Colors.white,
                                      disabledBackgroundColor:
                                      berry.withValues(alpha: 0.7),
                                      elevation: 3,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                        BorderRadius.circular(16),
                                      ),
                                    ),
                                    child: isBusy
                                        ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child:
                                      CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: Colors.white,
                                      ),
                                    )
                                        : Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          widget.isEditing
                                              ? 'Save Changes'
                                              : 'Calculate My Body Shape',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight:
                                            FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(width: 9),
                                        const Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 19,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: 12),

                            const Center(
                              child: Text(
                                'Your measurements are used for styling recommendations.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: secondary,
                                  fontSize: 9,
                                ),
                              ),
                            ),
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
      ),
    );
  }
}