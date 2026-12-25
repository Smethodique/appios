import 'dart:convert';
import 'dart:typed_data';

import 'package:medcin_app/core/i18n/l10n_ext.dart';

class Child {
  final int id;
  final String firstName;
  final String lastName;
  final String? birthDate;
  final String? gender;
  final String? bloodGroup;
  final Map<String, List<String>> parentAntecedents;
  final String? relationship;
  final bool validated;
  final String? parentName;
  final String? doctorName;
  final String? photo;
  final int? ageDays;
  final String? ageLabel;
  final List<String> dossierWarnings;

  Child({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.birthDate,
    this.gender,
    this.bloodGroup,
    this.parentAntecedents = const {'maman': [], 'papa': []},
    this.relationship,
    this.validated = false,
    this.parentName,
    this.doctorName,
    this.photo,
    this.ageDays,
    this.ageLabel,
    this.dossierWarnings = const [],
  });

  factory Child.fromJson(Map<String, dynamic> json) {
    final photo = json['photo'] ?? json['photo_url'];
    return Child(
      id: json['id'] ?? 0,
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      birthDate: json['birth_date'],
      gender: json['gender'],
      bloodGroup: json['blood_group'],
      parentAntecedents: _toParentAntecedentMap(
        json['parent_antecedents'],
        json['relationship']?.toString(),
      ),
      relationship: json['relationship'],
      validated:
          json['validated_by_doctor'] == true || json['validated'] == true,
      parentName: json['parent']?['name'] ?? json['parent_name'],
      doctorName: json['doctor']?['name'],
      photo: photo is String && photo.isNotEmpty ? photo : null,
      ageDays: _toInt(json['age_days']),
      ageLabel: json['age_label'],
      dossierWarnings: (json['dossier_warnings'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }

  bool get hasPhoto => photo != null && photo!.isNotEmpty;
  bool get isDataUriAware {
    if (!hasPhoto) return false;
    return photo!.contains('data:image');
  }

  Uint8List? get photoBytes {
    if (!isDataUriAware) return null;
    final comma = photo!.indexOf(',');
    if (comma < 0) return null;
    try {
      return Uint8List.fromList(base64Decode(photo!.substring(comma + 1)));
    } catch (_) {
      return null;
    }
  }

  String get fullName => '$firstName $lastName';
  String get displayGender =>
      gender == 'male' ? appL10n.medBoy : appL10n.medGirl;

  List<String> antecedentsFor(String parent) =>
      parentAntecedents[parent] ?? const [];

  Map<String, List<String>> get normalizeParentAntecedents {
    final maman = _cleanAntecedents(parentAntecedents['maman']);
    final papa = _cleanAntecedents(parentAntecedents['papa']);
    return {'maman': maman, 'papa': papa};
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  static Map<String, List<String>> _toParentAntecedentMap(
    dynamic value, [
    String? relationship,
  ]) {
    final result = <String, List<String>>{
      'maman': <String>[],
      'papa': <String>[],
    };
    if (value is Map) {
      result['maman'] = _cleanAntecedents(value['maman']);
      result['papa'] = _cleanAntecedents(value['papa']);
      if (value['parent'] != null) {
        final key = relationship == 'papa' ? 'papa' : 'maman';
        result[key] = _cleanAntecedents([...result[key]!, ..._toStringList(value['parent'])]);
      }
      return result;
    }
    final legacy = _cleanAntecedents(value);
    if (legacy.isNotEmpty) {
      final key = relationship == 'papa' ? 'papa' : 'maman';
      result[key] = legacy;
    }
    return result;
  }

  static List<String> _cleanAntecedents(dynamic value) {
    final list = _toStringList(value).toSet().toList();
    if (list.contains('Aucune') && list.length > 1) {
      list.remove('Aucune');
    }
    return list;
  }

  static List<String> _toStringList(dynamic value) {
    if (value is List) {
      return value
          .map((e) => e?.toString().trim() ?? '')
          .where((e) => e.isNotEmpty)
          .toList();
    }
    if (value is String && value.trim().isNotEmpty) {
      return value
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return const [];
  }
}
