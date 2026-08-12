import 'package:intl/intl.dart';

class SafeString {
  /// Returns empty string if value is null
  static String value(dynamic data) {
    if (data == null) return '-';
    if (data.toString().toLowerCase() == 'null') return '-';
    return data.toString();
  }

  String capitalizeFirst(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1).toLowerCase();
  }

  String formatProdDate(String? date) {
    if (date == null || date == "null" || date.trim().isEmpty) return '';

    try {
      final parsedDate = DateTime.parse(date);
      return DateFormat('dd MMM yyyy').format(parsedDate);
    } catch (e) {
      return '';
    }
  }
}

class CommonDateUtils {
  CommonDateUtils._(); // prevent instance

  // ──────────────────────────────────────────────
  /// Parse API date WITHOUT timezone conversion
  /// Supported formats:
  /// 1) 2026-01-04T19:44:17.000000Z
  /// 2) 2026-03-03
  /// 3) 22-Oct-2025 10:26 AM
  /// 4) 31/01/2026
  /// 5) 31/01/2026 18:30
  static DateTime? parseApiDate(String? value) {
    if (value == null || value.trim().isEmpty || value == "null") {
      return null;
    }

    final v = value.trim();

    // 🔹 ISO FORMAT (2026-01-04T19:44:17.000000Z)
    try {
      return DateTime.parse(v);
    } catch (_) {}

    // 🔹 yyyy-MM-dd (2026-03-03)
    try {
      return DateFormat('yyyy-MM-dd').parse(v);
    } catch (_) {}

    // 🔹 dd-MMM-yyyy hh:mm a
    try {
      return DateFormat('dd-MMM-yyyy hh:mm a').parse(v);
    } catch (_) {}

    // 🔹 dd/MM/yyyy HH:mm
    try {
      return DateFormat('dd/MM/yyyy HH:mm').parse(v);
    } catch (_) {}

    // 🔹 dd/MM/yyyy
    try {
      return DateFormat('dd/MM/yyyy').parse(v);
    } catch (_) {}

    return null;
  }

  // ──────────────────────────────────────────────
  static String formatApiDate(String? value) {
    final date = parseApiDate(value);
    if (date == null) return 'PENDING';

    final v = value ?? "";

    // If only date → show date only
    if (!v.contains(':')) {
      return DateFormat('dd MMM yyyy').format(date);
    }

    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }

  // ──────────────────────────────────────────────
  static String formatToApi(DateTime? date) {
    if (date == null) return "";
    return DateFormat('yyyy-MM-dd').format(date);
  }
}

class StatusUtils{
  /// API -> UI
  String formatStatusForUI(String? apiStatus) {
    if (apiStatus == null || apiStatus.isEmpty) return "";

    return apiStatus
        .split('_')
        .map((e) => e[0].toUpperCase() + e.substring(1))
        .join(' ');
  }

  /// UI -> API
  String formatStatusForApi(String? uiStatus) {
    if (uiStatus == null || uiStatus.isEmpty) return "";

    return uiStatus.toLowerCase().replaceAll(' ', '_');
  }
}
class ValidationUtils {

  /// 🔹 Common Required Validator
  String? requiredValidator(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter $fieldName";
    }
    return null;
  }

  /// 🔹 Name
  String? nameValidator(String? val) {
    if (val == null || val.trim().isEmpty) {
      return "Enter Name";
    } else if (!RegExp(r'^[a-zA-Z ]+$').hasMatch(val)) {
      return "Only alphabets allowed";
    }
    return null;
  }

  /// 🔹 Email
  String? emailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return "Enter Email";
    }
    final emailRegex =
    RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return "Enter valid Email";
    }
    return null;
  }

  /// 🔹 Company Email (@fembuddy.com only)
  String? companyEmailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return "Enter Company Email";
    }

    final emailRegex =
    RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$');

    if (!emailRegex.hasMatch(value)) {
      return "Enter valid Email";
    }

    if (!value.toLowerCase().endsWith("@fembuddy.com")) {
      return "Email must be @fembuddy.com";
    }

    return null;
  }

  /// 🔹 Phone
  String? phoneValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter Phone Number';
    } else if (value.length != 10) {
      return 'Phone number must be 10 digits';
    }
    return null;
  }

  /// 🔹 Age
  String? ageValidator(String? val) {
    if (val == null || val.isEmpty) {
      return "Enter Age";
    } else if (!RegExp(r'^\d+$').hasMatch(val)) {
      return "Age must be numbers only";
    } else if (val.length > 3) {
      return "Age must be max 3 digits";
    }
    return null;
  }

  /// 🔹 PinCode
  String? pinCodeValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter Pin Code';
    } else if (!RegExp(r'^\d+$').hasMatch(value)) {
      return 'Pin Code must be numbers only';
    } else if (value.length != 6) {
      return 'Pin Code must be 6 digits';
    }
    return null;
  }

  /// 🔹 House / Flat No
  String? houseValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter Flat/House Number';
    }
    return null;
  }

  /// 🔹 Address
  String? addressValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter Address';
    } else if (value.trim().length < 10) {
      return 'Address must be at least 10 characters';
    }
    return null;
  }

  /// 🔹 Common Text Validator (City, State, Country)
  String? textOnlyValidator(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter $fieldName";
    } else if (!RegExp(r'^[a-zA-Z ]+$').hasMatch(value)) {
      return "$fieldName must contain only alphabets";
    }
    return null;
  }

  /// 🔹 City
  String? cityValidator(String? value) {
    return textOnlyValidator(value, "City");
  }

  /// 🔹 State
  String? stateValidator(String? value) {
    return textOnlyValidator(value, "State");
  }

  /// 🔹 Country
  String? countryValidator(String? value) {
    return textOnlyValidator(value, "Country");
  }

  /// 🔹 Date Of Birth
  String? dobValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Please select Date Of Birth";
    }

    try {
      final dob = DateFormat('dd/MM/yyyy').parse(value);
      final today = DateTime.now();

      int age = today.year - dob.year;

      if (today.month < dob.month ||
          (today.month == dob.month &&
              today.day < dob.day)) {
        age--;
      }

      if (age < 10) {
        return "Age must be above 10";
      }

      if (age > 100) {
        return "Enter valid Date Of Birth";
      }
    } catch (e) {
      return "Invalid Date Of Birth";
    }

    return null;
  }

  /// 🔹 Time Of Birth
  String? timeOfBirthValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Please select Time Of Birth";
    }

    return null;
  }

  /// 🔹 Profession
  String? professionValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter Profession";
    }

    if (value.trim().length < 3) {
      return "Profession must be at least 3 characters";
    }

    if (!RegExp(r'^[a-zA-Z .,&()-]+$')
        .hasMatch(value)) {
      return "Invalid Profession";
    }

    return null;
  }

  /// 🔹 Height Validator
  String? heightValidator(
      String? feet,
      String? inches,
      ) {
    if (feet == null || feet.isEmpty) {
      return "Please select Feet";
    }

    if (inches == null || inches.isEmpty) {
      return "Please select Inches";
    }

    final int ft = int.tryParse(feet) ?? 0;
    final int inch = int.tryParse(inches) ?? 0;

    if (ft <= 0) {
      return "Invalid Feet";
    }

    if (inch < 0 || inch > 11) {
      return "Invalid Inches";
    }

    return null;
  }
}
