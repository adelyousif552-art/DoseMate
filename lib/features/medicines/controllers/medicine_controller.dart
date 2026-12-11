
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../core/database/database_helper.dart';
import '../../../core/services/notification_service.dart';
import '../models/medicine_model.dart';

class MedicineController extends GetxController {
  // Medicines state
  final medicines = <Medicine>[].obs;
  final isLoading = false.obs;

  // History state
  final history = <Map<String, dynamic>>[].obs;
  final isHistoryLoading = false.obs;

  @override
  void onInit() {
    super.onInit();

    loadMedicines();
    loadHistory();
  }

  // Convert saved time into hour and minute
  Map<String, int> _parseTime(String time) {
    final normalized = time
        .trim()
        .toUpperCase()
        .replaceAll('\u202F', ' ');

    final regex = RegExp(
      r'^(\d{1,2}):(\d{2})\s*(AM|PM|ص|م)?$',
    );

    final match = regex.firstMatch(normalized);

    if (match == null) {
      throw FormatException('Invalid medicine time: $time');
    }

    int hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final period = match.group(3);

    if (minute < 0 || minute > 59) {
      throw FormatException('Invalid medicine time: $time');
    }

    // Validate 12-hour format
    if (period != null) {
      if (hour < 1 || hour > 12) {
        throw FormatException('Invalid medicine time: $time');
      }

      if (period == 'PM' || period == 'م') {
        if (hour < 12) hour += 12;
      } else {
        if (hour == 12) hour = 0;
      }
    } else {
      // Validate 24-hour format
      if (hour < 0 || hour > 23) {
        throw FormatException('Invalid medicine time: $time');
      }
    }

    return {
      'hour': hour,
      'minute': minute,
    };
  }

  // Schedule medicine reminder
  Future<void> _scheduleReminder(Medicine medicine) async {
    try {
      if (medicine.id == null) return;

      final parsedTime = _parseTime(medicine.time);

      await NotificationService.instance.scheduleDailyNotification(
        id: medicine.id!,
        medicineName: medicine.name,
        dose: medicine.dose,
        hour: parsedTime['hour']!,
        minute: parsedTime['minute']!,
      );

      debugPrint('Reminder scheduled for ${medicine.name}');
    } catch (e) {
      debugPrint('SCHEDULE REMINDER ERROR: $e');
    }
  }

  // Cancel medicine reminder
  Future<void> _cancelReminder(int id) async {
    try {
      await NotificationService.instance.cancelNotification(id);

      debugPrint('Reminder cancelled: $id');
    } catch (e) {
      debugPrint('CANCEL REMINDER ERROR: $e');
    }
  }

  // Load medicines from SQLite
  Future<void> loadMedicines() async {
    try {
      isLoading.value = true;

      final data = await DatabaseHelper.instance.getMedicines();

      medicines.assignAll(
        data.map((item) => Medicine.fromMap(item)).toList(),
      );

      // Restore reminders after app restart
      for (final medicine in medicines) {
        await _scheduleReminder(medicine);
      }
    } catch (e) {
      debugPrint('LOAD MEDICINES ERROR: $e');

      Get.snackbar(
        'Error',
        'Could not load medicines',
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Add medicine
  Future<void> addMedicine(Medicine medicine) async {
    try {
      final id = await DatabaseHelper.instance.insertMedicine(
        medicine.toMap(),
      );

      final savedMedicine = Medicine(
        id: id,
        name: medicine.name,
        dose: medicine.dose,
        time: medicine.time,
        notes: medicine.notes,
      );

      medicines.insert(0, savedMedicine);

      await _scheduleReminder(savedMedicine);

      Get.back();

      Get.snackbar(
        'Success',
        'Medicine added successfully',
      );
    } catch (e, stackTrace) {
      debugPrint('ADD MEDICINE ERROR: $e');
      debugPrint('$stackTrace');

      Get.snackbar(
        'Error',
        'Could not add medicine',
      );
    }
  }

  // Update medicine
  Future<void> updateMedicine(Medicine medicine) async {
    try {
      final id = medicine.id;

      if (id == null) {
        throw Exception('Medicine ID cannot be null');
      }

      await DatabaseHelper.instance.updateMedicine(
        id,
        medicine.toMap(),
      );

      final index = medicines.indexWhere(
        (item) => item.id == id,
      );

      if (index != -1) {
        medicines[index] = medicine;
      }

      await _cancelReminder(id);
      await _scheduleReminder(medicine);

      Get.back();

      Get.snackbar(
        'Success',
        'Medicine updated successfully',
      );
    } catch (e) {
      debugPrint('UPDATE MEDICINE ERROR: $e');

      Get.snackbar(
        'Error',
        'Could not update medicine',
      );
    }
  }

  // Delete medicine
  Future<void> deleteMedicine(int id) async {
    try {
      await DatabaseHelper.instance.deleteMedicine(id);

      medicines.removeWhere(
        (item) => item.id == id,
      );

      await _cancelReminder(id);

      Get.snackbar(
        'Success',
        'Medicine deleted successfully',
      );
    } catch (e) {
      debugPrint('DELETE MEDICINE ERROR: $e');

      Get.snackbar(
        'Error',
        'Could not delete medicine',
      );
    }
  }

  // Load medicine history
  Future<void> loadHistory() async {
    try {
      isHistoryLoading.value = true;

      final data = await DatabaseHelper.instance.getHistory();

      history.assignAll(data);
    } catch (e) {
      debugPrint('LOAD HISTORY ERROR: $e');
    } finally {
      isHistoryLoading.value = false;
    }
  }

  // Record medicine as taken
  Future<void> recordTaken(Medicine medicine) async {
    try {
      await DatabaseHelper.instance.insertHistory({
        'medicine_id': medicine.id,
        'medicine_name': medicine.name,
        'dose': medicine.dose,
        'scheduled_time': medicine.time,
        'taken_at': DateTime.now().toIso8601String(),
      });

      await loadHistory();

      Get.snackbar(
        'Success',
        '${medicine.name} marked as taken!',
      );
    } catch (e) {
      debugPrint('RECORD TAKEN ERROR: $e');

      Get.snackbar(
        'Error',
        'Could not record this dose',
      );
    }
  }

  // Delete history record
  Future<void> removeHistory(int id) async {
    try {
      await DatabaseHelper.instance.deleteHistory(id);

      await loadHistory();

      Get.snackbar(
        'Success',
        'History record deleted',
      );
    } catch (e) {
      debugPrint('DELETE HISTORY ERROR: $e');

      Get.snackbar(
        'Error',
        'Could not delete history record',
      );
    }
  }
}
