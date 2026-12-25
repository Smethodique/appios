import 'package:medcin_app/core/i18n/l10n_ext.dart';

class Validators {
  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return appL10n.drEmailRequired;
    final regex = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,}$');
    if (!regex.hasMatch(v)) return appL10n.drEmailInvalid;
    return null;
  }

  static String? password(String? value, {int min = 6}) {
    final v = value ?? '';
    if (v.isEmpty) return appL10n.drPasswordRequired;
    if (v.length < min) return appL10n.drMinChars(min);
    return null;
  }

  static String? required(String? value, {String? label}) {
    if (value == null || value.trim().isEmpty) {
      return label == null
          ? appL10n.drThisFieldRequired
          : appL10n.drFieldRequired(label);
    }
    return null;
  }

  static String? positiveNumber(String? value, {String? label}) {
    if (value == null || value.trim().isEmpty) return null;
    final n = double.tryParse(value.trim().replaceAll(',', '.'));
    if (n == null) return appL10n.drInvalidValue;
    if (n < 0) return appL10n.drMustBePositive;
    return null;
  }
}