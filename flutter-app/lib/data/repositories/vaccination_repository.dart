import 'package:medcin_app/config/api_config.dart';
import 'package:medcin_app/core/network/api_service.dart';
import 'package:medcin_app/domain/models/vaccination.dart';

class VaccinationData {
  final List<Vaccination> vaccinations;
  final List<VaccineScheduleItem> schedule;

  const VaccinationData({required this.vaccinations, required this.schedule});
}

class VaccinationRepository {
  static Future<VaccinationData> childData(int childId) async {
    final data = await ApiService.get(
        '${ApiConfig.childrenEndpoint}/$childId/vaccination-data');
    final map = (data as Map).cast<String, dynamic>();
    return VaccinationData(
      vaccinations: (map['vaccinations'] as List? ?? [])
          .map((e) => Vaccination.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
      schedule: (map['schedule'] as List? ?? [])
          .map((e) =>
              VaccineScheduleItem.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
    );
  }

  static Future<Vaccination> create({
    required int childId,
    required String vaccineName,
    String? scheduledDate,
    String? administeredDate,
    String status = 'scheduled',
  }) async {
    final data = await ApiService.post(
      ApiConfig.vaccinationsEndpoint,
      body: {
        'child_id': childId,
        'vaccine_name': vaccineName,
        if (scheduledDate != null && scheduledDate.isNotEmpty)
          'scheduled_date': scheduledDate,
        if (administeredDate != null && administeredDate.isNotEmpty)
          'administered_date': administeredDate,
        'status': status,
      },
    );
    return Vaccination.fromJson((data as Map).cast<String, dynamic>());
  }

  static Future<Vaccination> update(
    int id, {
    required String vaccineName,
    String? scheduledDate,
    String? administeredDate,
    bool clearAdministeredDate = false,
    required String status,
  }) async {
    final data = await ApiService.patch(
      '${ApiConfig.vaccinationsEndpoint}/$id',
      body: {
        'vaccine_name': vaccineName,
        if (scheduledDate != null && scheduledDate.isNotEmpty)
          'scheduled_date': scheduledDate,
        if (clearAdministeredDate)
          'administered_date': null
        else if (administeredDate != null && administeredDate.isNotEmpty)
          'administered_date': administeredDate,
        'status': status,
      },
    );
    return Vaccination.fromJson((data as Map).cast<String, dynamic>());
  }

  static Future<void> delete(int id) async {
    await ApiService.delete('${ApiConfig.vaccinationsEndpoint}/$id');
  }

  static String _fmtDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Marks a schedule vaccine as done (administered) on the given date.
  /// Reuses the exact "Vaccin · Dose" record when it exists, otherwise
  /// creates it (or updates the legacy matching record if already done).
  static Future<void> setScheduleDone({
    required int childId,
    required VaccineScheduleItem item,
    required List<Vaccination> vaccinations,
    required DateTime date,
  }) async {
    final canonical = vaccinationScheduleRecordName(item);
    final exact = vaccinations
        .where((v) =>
            v.vaccineName.toLowerCase().trim() == canonical.toLowerCase().trim())
        .toList();
    if (exact.isNotEmpty) {
      final record = exact.last;
      await update(
        record.id,
        vaccineName: record.vaccineName,
        scheduledDate: record.scheduledDate,
        administeredDate: _fmtDate(date),
        status: 'administered',
      );
      return;
    }

    if (item.isDone) {
      final legacy = findVaccinationForScheduleItem(item, vaccinations,
          administered: true);
      if (legacy != null) {
        await update(
          legacy.id,
          vaccineName: legacy.vaccineName,
          scheduledDate: legacy.scheduledDate,
          administeredDate: _fmtDate(date),
          status: 'administered',
        );
        return;
      }
    }

    await create(
      childId: childId,
      vaccineName: canonical,
      scheduledDate: item.dueDate,
      administeredDate: _fmtDate(date),
      status: 'administered',
    );
  }

  /// Marks a schedule vaccine as not done. Keeps the record but switches its
  /// status to `scheduled` so it no longer counts as administered.
  static Future<void> setScheduleNotDone({
    required VaccineScheduleItem item,
    required List<Vaccination> vaccinations,
  }) async {
    final canonical = vaccinationScheduleRecordName(item);
    final exact = vaccinations
        .where((v) =>
            v.vaccineName.toLowerCase().trim() == canonical.toLowerCase().trim())
        .toList();
    final record = exact.isNotEmpty
        ? exact.last
        : findVaccinationForScheduleItem(item, vaccinations,
            administered: true);
    if (record == null || !record.isAdministered) return;

    await update(
      record.id,
      vaccineName: record.vaccineName,
      scheduledDate: record.scheduledDate,
      clearAdministeredDate: true,
      status: 'scheduled',
    );
  }
}