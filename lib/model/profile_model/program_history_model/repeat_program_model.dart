class RepeatPatientModel {
  bool? success;
  List<RepeatPatient>? data;

  RepeatPatientModel({this.success, this.data});

  RepeatPatientModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    if (json['data'] != null) {
      data = <RepeatPatient>[];
      json['data'].forEach((v) {
        data!.add(RepeatPatient.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class RepeatPatient {
  int? repeatPatientId;
  String? signupDate;
  String? status;
  GetDoctor? getDoctor;
  GetSuccess? getSuccess;

  RepeatPatient({
    this.repeatPatientId,
    this.signupDate,
    this.status, this.getDoctor, this.getSuccess
  });

  RepeatPatient.fromJson(Map<String, dynamic> json) {
    repeatPatientId = json['repeat_patient_id'];
    signupDate = json['signup_date']?.toString();
    status = json['status']?.toString();
    getDoctor = json['getDoctor'] != null
        ? GetDoctor.fromJson(json['getDoctor'])
        : null;
    getSuccess = json['getSuccess'] != null
        ? GetSuccess.fromJson(json['getSuccess'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};

    data['repeat_patient_id'] = repeatPatientId;
    data['signup_date'] = signupDate;
    data['status'] = status;
    if (getDoctor != null) {
      data['getDoctor'] = getDoctor!.toJson();
    }
    if (getSuccess != null) {
      data['getSuccess'] = getSuccess!.toJson();
    }
    return data;
  }
}

class GetDoctor {
  int? id;
  String? name;
  String? email;
  int? roleId;
  String? signupDate;

  GetDoctor({this.id, this.name, this.email, this.roleId, this.signupDate});

  GetDoctor.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'].toString();
    email = json['email'].toString();
    roleId = json['role_id'];
    signupDate = json['signup_date'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['email'] = email;
    data['role_id'] = roleId;
    data['signup_date'] = signupDate;
    return data;
  }
}

class GetSuccess {
  int? id;
  String? name;
  String? signupDate;

  GetSuccess({this.id, this.name, this.signupDate});

  GetSuccess.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'].toString();
    signupDate = json['signup_date'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['signup_date'] = signupDate;
    return data;
  }
}