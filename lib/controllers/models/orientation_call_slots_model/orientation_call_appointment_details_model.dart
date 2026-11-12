class OrientationCallAppointmentDetailsModel {
  bool? status;
  String? errorCode;
  String? message;
  String? key;
  Data? data;

  OrientationCallAppointmentDetailsModel(
      {this.status, this.errorCode, this.message, this.key, this.data});

  OrientationCallAppointmentDetailsModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'].toString();
    message = json['message'].toString();
    key = json['key'].toString();
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    data['message'] = message;
    data['key'] = key;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? teamPatientId;
  int? total;
  int? upcomingCount;
  Appointment? appointment;
  List<Appointment>? appointments;

  Data(
      {this.teamPatientId,
        this.total,
        this.upcomingCount,
        this.appointment,
        this.appointments});

  Data.fromJson(Map<String, dynamic> json) {
    teamPatientId = json['team_patient_id'];
    total = json['total'];
    upcomingCount = json['upcoming_count'];
    appointment = json['appointment'] != null
        ? Appointment.fromJson(json['appointment'])
        : null;
    if (json['appointments'] != null) {
      appointments = <Appointment>[];
      json['appointments'].forEach((v) {
        appointments!.add(Appointment.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['team_patient_id'] = teamPatientId;
    data['total'] = total;
    data['upcoming_count'] = upcomingCount;
    if (appointment != null) {
      data['appointment'] = appointment!.toJson();
    }
    if (appointments != null) {
      data['appointments'] = appointments!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Appointment {
  int? bookingId;
  int? id;
  int? teamPatientId;
  int? doctorId;
  String? doctorName;
  String? type;
  String? typeLabel;
  String? callType;
  String? appCallType;
  String? description;
  String? date;
  String? day;
  String? dateDisplay;
  String? fromTime;
  String? toTime;
  String? timeDisplay;
  String? dateTimeDisplay;
  String? isUpcoming;
  String? canReschedule;
  String? status;
  String? callStatus;
  String? meetingUrl;
  String? isVideoCall;
  String? eventId;
  String? bookedBy;
  String? createdAt;

  Appointment(
      {this.bookingId,
        this.id,
        this.teamPatientId,
        this.doctorId,
        this.doctorName,
        this.type,
        this.typeLabel,
        this.callType,
        this.appCallType,
        this.description,
        this.date,
        this.day,
        this.dateDisplay,
        this.fromTime,
        this.toTime,
        this.timeDisplay,
        this.dateTimeDisplay,
        this.isUpcoming,
        this.canReschedule,
        this.status,
        this.callStatus,
        this.meetingUrl,
        this.isVideoCall,
        this.eventId,
        this.bookedBy,
        this.createdAt});

  Appointment.fromJson(Map<String, dynamic> json) {
    bookingId = json['booking_id'];
    id = json['id'];
    teamPatientId = json['team_patient_id'];
    doctorId = json['doctor_id'];
    doctorName = json['doctor_name'].toString();
    type = json['type'].toString();
    typeLabel = json['type_label'].toString();
    callType = json['call_type'].toString();
    appCallType = json['app_call_type'].toString();
    description = json['description'].toString();
    date = json['date'].toString();
    day = json['day'].toString();
    dateDisplay = json['date_display'].toString();
    fromTime = json['from_time'].toString();
    toTime = json['to_time'].toString();
    timeDisplay = json['time_display'].toString();
    dateTimeDisplay = json['date_time_display'].toString();
    isUpcoming = json['is_upcoming'].toString();
    canReschedule = json['can_reschedule'].toString();
    status = json['status'].toString();
    callStatus = json['call_status'].toString();
    meetingUrl = json['meeting_url'].toString();
    isVideoCall = json['is_video_call'].toString();
    eventId = json['event_id'].toString();
    bookedBy = json['booked_by'].toString();
    createdAt = json['created_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['booking_id'] = bookingId;
    data['id'] = id;
    data['team_patient_id'] = teamPatientId;
    data['doctor_id'] = doctorId;
    data['doctor_name'] = doctorName;
    data['type'] = type;
    data['type_label'] = typeLabel;
    data['call_type'] = callType;
    data['app_call_type'] = appCallType;
    data['description'] = description;
    data['date'] = date;
    data['day'] = day;
    data['date_display'] = dateDisplay;
    data['from_time'] = fromTime;
    data['to_time'] = toTime;
    data['time_display'] = timeDisplay;
    data['date_time_display'] = dateTimeDisplay;
    data['is_upcoming'] = isUpcoming;
    data['can_reschedule'] = canReschedule;
    data['status'] = status;
    data['call_status'] = callStatus;
    data['meeting_url'] = meetingUrl;
    data['is_video_call'] = isVideoCall;
    data['event_id'] = eventId;
    data['booked_by'] = bookedBy;
    data['created_at'] = createdAt;
    return data;
  }
}
