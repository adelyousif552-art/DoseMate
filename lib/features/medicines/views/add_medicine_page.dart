
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/medicine_controller.dart';
import '../models/medicine_model.dart';

class AddMedicinePage extends StatefulWidget {
  final Medicine? medicine;
  final String? initialName;

  const AddMedicinePage({
    super.key,
    this.medicine,
    this.initialName,
  });

  @override
  State<AddMedicinePage> createState() => _AddMedicinePageState();
}

class _AddMedicinePageState extends State<AddMedicinePage> {
  static const primary = Color(0xFF7561D8);
  static const dark = Color(0xFF29243D);
  static const background = Color(0xFFF8F7FC);

  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final doseController = TextEditingController();
  final notesController = TextEditingController();

  final medicineController = Get.find<MedicineController>();

  TimeOfDay selectedTime = const TimeOfDay(hour: 9, minute: 0);

  bool isSaving = false;

  bool get isEditing => widget.medicine != null;

  @override
  void initState() {
    super.initState();

    if (isEditing) {
      final medicine = widget.medicine!;

      nameController.text = medicine.name;
      doseController.text = medicine.dose;
      notesController.text = medicine.notes;

      final parts = medicine.time.split(':');

      selectedTime = TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
    } else {
      nameController.text = widget.initialName ?? '';
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    doseController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> pickTime() async {
    final result = await showTimePicker(
      context: context,
      initialTime: selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: dark,
            ),
          ),
          child: child!,
        );
      },
    );

    if (result != null) {
      setState(() {
        selectedTime = result;
      });
    }
  }

  Future<void> saveMedicine() async {
    if (isSaving) return;

    if (!formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    final time =
        '${selectedTime.hour.toString().padLeft(2, '0')}:'
        '${selectedTime.minute.toString().padLeft(2, '0')}';

    final medicine = Medicine(
      id: widget.medicine?.id,
      name: nameController.text.trim(),
      dose: doseController.text.trim(),
      time: time,
      notes: notesController.text.trim(),
    );

    try {
      if (isEditing) {
        await medicineController.updateMedicine(medicine);
      } else {
        await medicineController.addMedicine(medicine);
      }
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  Widget buildLabel(String title, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: dark,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }

  InputDecoration fieldDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: primary, size: 21),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: dark,
        elevation: 0,
        title: Text(
          isEditing ? 'Edit Medicine' : 'Add Medicine',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: Form(
        key: formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF8875E8),
                      Color(0xFF6550C7),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEditing
                                ? 'Update your medicine'
                                : 'Stay on track!',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            isEditing
                                ? 'Keep your medicine information up to date.'
                                : 'Add your medicine and set a daily reminder.',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.medication_rounded,
                      color: Colors.white,
                      size: 55,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              const Text(
                'Medicine Information',
                style: TextStyle(
                  color: dark,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              buildLabel('Medicine Name'),
              const SizedBox(height: 10),

              TextFormField(
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                decoration: fieldDecoration(
                  hint: 'Enter medicine name',
                  icon: Icons.medication_outlined,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter medicine name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 22),

              buildLabel(
                'Dose',
                subtitle: 'Enter the dose label as prescribed to you.',
              ),
              const SizedBox(height: 10),

              TextFormField(
                controller: doseController,
                decoration: fieldDecoration(
                  hint: 'Example: 500 mg',
                  icon: Icons.science_outlined,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter dose label';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 28),

              const Text(
                'Reminder Settings',
                style: TextStyle(
                  color: dark,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 18),

              buildLabel(
                'Reminder Time',
                subtitle: 'Choose when you want to be reminded.',
              ),
              const SizedBox(height: 10),

              InkWell(
                onTap: pickTime,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.access_time_rounded,
                          color: primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Daily Reminder',
                              style: TextStyle(
                                color: dark,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              selectedTime.format(context),
                              style: const TextStyle(
                                color: primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.edit_outlined,
                        color: primary,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              buildLabel(
                'Notes',
                subtitle: 'Add any extra information (optional).',
              ),
              const SizedBox(height: 10),

              TextFormField(
                controller: notesController,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: fieldDecoration(
                  hint: 'Write your notes here...',
                  icon: Icons.notes_rounded,
                ).copyWith(
                  alignLabelWithHint: true,
                ),
              ),

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: isSaving ? null : saveMedicine,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: primary.withOpacity(0.6),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(17),
                    ),
                  ),
                  child: isSaving
                      ? const SizedBox(
                          width: 23,
                          height: 23,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isEditing
                                  ? Icons.save_rounded
                                  : Icons.add_circle_outline_rounded,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              isEditing
                                  ? 'Save Changes'
                                  : 'Add Medicine',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 14),

              Center(
                child: Text(
                  'DoseMate • Your daily medication companion',
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
