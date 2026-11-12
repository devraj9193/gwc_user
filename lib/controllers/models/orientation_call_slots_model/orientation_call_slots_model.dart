class OrientationCallSlotsModel {
  bool? status;
  String? errorCode;
  String? message;
  String? key;
  SlotsData? data;

  OrientationCallSlotsModel({
    this.status,
    this.errorCode,
    this.message,
    this.key,
    this.data,
  });

  OrientationCallSlotsModel.fromJson(Map<String, dynamic> json) {
    status = json['status'] == true;
    errorCode = json['errorCode']?.toString();
    message = json['message']?.toString();
    key = json['key']?.toString();

    data = json['data'] != null ? SlotsData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'errorCode': errorCode,
      'message': message,
      'key': key,
      if (data != null) 'data': data!.toJson(),
    };
  }
}

class SlotsData {
  String? date;
  String? day;
  bool? isWeekend;
  int? teamPatientId;
  int? doctorId;
  String? doctorName;
  OrientationWindow? orientationWindow;
  String? slotDurationMin;
  String? totalSlots;
  String? availableSlots;
  String? bookedSlots;
  String? pastSlots;
  List<OrientationSlots>? slots;
  String? bookedOrientation;

  SlotsData({
    this.date,
    this.day,
    this.isWeekend,
    this.teamPatientId,
    this.doctorId,
    this.doctorName,
    this.orientationWindow,
    this.slotDurationMin,
    this.totalSlots,
    this.availableSlots,
    this.bookedSlots,
    this.pastSlots,
    this.slots,
    this.bookedOrientation,
  });

  SlotsData.fromJson(Map<String, dynamic> json) {
    date = json['date']?.toString();
    day = json['day']?.toString();

    isWeekend =
        json['is_weekend'] == true || json['is_weekend']?.toString() == '1';

    teamPatientId = int.tryParse(
      json['team_patient_id']?.toString() ?? '',
    );

    doctorId = int.tryParse(
      json['doctor_id']?.toString() ?? '',
    );

    doctorName = json['doctor_name']?.toString();

    orientationWindow = json['orientation_window'] != null
        ? OrientationWindow.fromJson(json['orientation_window'])
        : null;

    slotDurationMin = json['slot_duration_min']?.toString();
    totalSlots = json['total_slots']?.toString();
    availableSlots = json['available_slots']?.toString();
    bookedSlots = json['booked_slots']?.toString();
    pastSlots = json['past_slots']?.toString();

    if (json['slots'] is List) {
      slots = (json['slots'] as List)
          .whereType<Map<String, dynamic>>()
          .map((item) => OrientationSlots.fromJson(item))
          .toList();
    }

    bookedOrientation = json['booked_orientation']?.toString();
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'day': day,
      'is_weekend': isWeekend,
      'team_patient_id': teamPatientId,
      'doctor_id': doctorId,
      'doctor_name': doctorName,
      if (orientationWindow != null)
        'orientation_window': orientationWindow!.toJson(),
      'slot_duration_min': slotDurationMin,
      'total_slots': totalSlots,
      'available_slots': availableSlots,
      'booked_slots': bookedSlots,
      'past_slots': pastSlots,
      'slots': slots?.map((item) => item.toJson()).toList(),
      'booked_orientation': bookedOrientation,
    };
  }
}

class OrientationWindow {
  String? startTime;
  String? endTime;
  String? display;

  OrientationWindow({
    this.startTime,
    this.endTime,
    this.display,
  });

  OrientationWindow.fromJson(Map<String, dynamic> json) {
    startTime = json['start_time']?.toString();
    endTime = json['end_time']?.toString();
    display = json['display']?.toString();
  }

  Map<String, dynamic> toJson() {
    return {
      'start_time': startTime,
      'end_time': endTime,
      'display': display,
    };
  }
}

class OrientationSlots {
  String? startTime;
  String? endTime;
  String? display;
  String? isBooked;
  String? isMine;
  String? bookingId;
  String? isPast;

  OrientationSlots({
    this.startTime,
    this.endTime,
    this.display,
    this.isBooked,
    this.isMine,
    this.bookingId,
    this.isPast,
  });

  OrientationSlots.fromJson(Map<String, dynamic> json) {
    startTime = json['start_time']?.toString();
    endTime = json['end_time']?.toString();
    display = json['display']?.toString();
    isBooked = json['is_booked']?.toString();
    isMine = json['is_mine']?.toString();
    bookingId = json['booking_id']?.toString();
    isPast = json['is_past']?.toString();
  }

  bool get isSlotBooked => isBooked == '1' || isBooked?.toLowerCase() == 'true';

  bool get isSlotPast => isPast == '1' || isPast?.toLowerCase() == 'true';

  bool get isSlotMine => isMine == '1' || isMine?.toLowerCase() == 'true';

  bool get isSelectable => !isSlotBooked && !isSlotPast;

  Map<String, dynamic> toJson() {
    return {
      'start_time': startTime,
      'end_time': endTime,
      'display': display,
      'is_booked': isBooked,
      'is_mine': isMine,
      'booking_id': bookingId,
      'is_past': isPast,
    };
  }
}
