import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medcin_app/core/network/api_client.dart';
import 'package:medcin_app/data/repositories/vaccination_repository.dart';
import 'package:medcin_app/domain/models/vaccination.dart';

class _VaccinationAdapter implements HttpClientAdapter {
  final List<Map<String, dynamic>> requests = [];

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add({
      'method': options.method,
      'path': options.uri.path,
      'data': options.data,
    });
    final data = options.data is Map
        ? Map<String, dynamic>.from(options.data as Map)
        : <String, dynamic>{};
    final body = {
      'id': 99,
      'child_id': data['child_id'] ?? 1,
      'vaccine_name': data['vaccine_name'] ?? '',
      'scheduled_date': data['scheduled_date'],
      'administered_date': data['administered_date'],
      'status': data['status'] ?? 'scheduled',
    };
    return ResponseBody.fromString(
      jsonEncode(body),
      options.method == 'POST' ? 201 : 200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

bool _clientReady = false;

const _dtSecond = VaccineScheduleItem(
  vaccine: 'DTCHib',
  dose: '2ème dose',
  age: '4 mois',
  month: 4,
  dueDate: '2026-01-01',
  status: 'due',
);

const _bcg = VaccineScheduleItem(
  vaccine: 'BCG',
  dose: 'Unique',
  age: 'Naissance',
  month: 0,
  dueDate: '2025-09-18',
  status: 'done',
);

void main() {
  test('canonical record name and group matching', () {
    expect(vaccinationScheduleRecordName(_dtSecond), 'DTCHib · 2ème dose');
    expect(vaccineGroup('DTCHib'), 'dtchib');
    expect(vaccineGroup('Polio oral (VPO)'), 'vpo');
    expect(vaccineGroup('ROR'), 'ror');
  });

  test('findVaccinationForScheduleItem prefers exact dose record', () {
    final records = [
      Vaccination(
        id: 1,
        childId: 1,
        vaccineName: 'DTCHib',
        status: 'administered',
        administeredDate: '2025-11-01',
      ),
      Vaccination(
        id: 2,
        childId: 1,
        vaccineName: 'DTCHib · 2ème dose',
        status: 'administered',
        administeredDate: '2025-12-01',
      ),
    ];
    final found = findVaccinationForScheduleItem(_dtSecond, records);
    expect(found?.id, 2);
  });

  test('setScheduleDone creates canonical administered record', () async {
    if (!_clientReady) {
      ApiClient.instance.init(
        tokenReader: () => null,
        onTokenRefreshed: (_) async {},
        onSessionExpired: () async {},
      );
      _clientReady = true;
    }
    final adapter = _VaccinationAdapter();
    ApiClient.instance.dio.httpClientAdapter = adapter;

    await VaccinationRepository.setScheduleDone(
      childId: 1,
      item: _dtSecond,
      vaccinations: const [],
      date: DateTime(2026, 12, 30),
    );

    expect(adapter.requests, hasLength(1));
    expect(adapter.requests.first['method'], 'POST');
    final data = adapter.requests.first['data'] as Map;
    expect(data['vaccine_name'], 'DTCHib · 2ème dose');
    expect(data['status'], 'administered');
    expect(data['administered_date'], '2026-12-30');
    expect(data['scheduled_date'], '2026-01-01');
  });

  test('setScheduleDone updates existing exact record instead of duplicating',
      () async {
    if (!_clientReady) {
      ApiClient.instance.init(
        tokenReader: () => null,
        onTokenRefreshed: (_) async {},
        onSessionExpired: () async {},
      );
      _clientReady = true;
    }
    final adapter = _VaccinationAdapter();
    ApiClient.instance.dio.httpClientAdapter = adapter;

    final existing = [
      Vaccination(
        id: 7,
        childId: 1,
        vaccineName: 'DTCHib · 2ème dose',
        status: 'scheduled',
        scheduledDate: '2026-01-01',
      ),
    ];

    await VaccinationRepository.setScheduleDone(
      childId: 1,
      item: _dtSecond,
      vaccinations: existing,
      date: DateTime(2026, 12, 30),
    );

    expect(adapter.requests, hasLength(1));
    expect(adapter.requests.first['method'], 'PATCH');
    expect(adapter.requests.first['path'], endsWith('/vaccinations/7'));
    final data = adapter.requests.first['data'] as Map;
    expect(data['status'], 'administered');
    expect(data['administered_date'], '2026-12-30');
  });

  test('setScheduleNotDone switches record back to scheduled', () async {
    if (!_clientReady) {
      ApiClient.instance.init(
        tokenReader: () => null,
        onTokenRefreshed: (_) async {},
        onSessionExpired: () async {},
      );
      _clientReady = true;
    }
    final adapter = _VaccinationAdapter();
    ApiClient.instance.dio.httpClientAdapter = adapter;

    final existing = [
      Vaccination(
        id: 3,
        childId: 1,
        vaccineName: 'BCG · Unique',
        status: 'administered',
        administeredDate: '2025-09-18',
        scheduledDate: '2025-09-18',
      ),
    ];

    await VaccinationRepository.setScheduleNotDone(
      item: _bcg,
      vaccinations: existing,
    );

    expect(adapter.requests, hasLength(1));
    expect(adapter.requests.first['method'], 'PATCH');
    expect(adapter.requests.first['path'], endsWith('/vaccinations/3'));
    final data = adapter.requests.first['data'] as Map;
    expect(data['status'], 'scheduled');
    expect(data.containsKey('administered_date'), isTrue);
    expect(data['administered_date'], isNull);
  });
}
