class LoginModel {
  int? status;
  User? user;
  String? accessToken;
  String? tokenType;
  String? userStatus;
  String? isDoctorAdmin;

  LoginModel({
    this.status,
    this.user,
    this.accessToken,
    this.tokenType,
    this.userStatus,
    this.isDoctorAdmin,
  });

  LoginModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    user = json['user'] != null ? User.fromJson(json['user']) : null;
    accessToken = json['access_token'].toString();
    tokenType = json['token_type'].toString();
    userStatus = json['user_status'].toString();
    isDoctorAdmin = json['is_doctor_admin'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    if (user != null) {
      data['user'] = user!.toJson();
    }
    data['access_token'] = accessToken;
    data['token_type'] = tokenType;
    data['user_status'] = userStatus;
    data['is_doctor_admin'] = isDoctorAdmin;
    return data;
  }
}

class User {
  int? id;
  int? roleId;
  String? name;
  String? fname;
  String? lname;
  String? email;
  String? countryCode;
  String? phone;
  String? phone2;
  String? gender;
  String? profession;
  String? profile;
  String? address;
  String? age;
  String? pinCode;

  User({
    this.id,
    this.roleId,
    this.name,
    this.fname,
    this.lname,
    this.email,
    this.countryCode,
    this.phone,
    this.phone2,
    this.gender,
    this.profession,
    this.profile,
    this.address,
    this.age,
    this.pinCode,
  });

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    roleId = json['role_id'];
    name = json['name'].toString();
    fname = json['fname'].toString();
    lname = json['lname'].toString();
    email = json['email'].toString();
    countryCode = json['country_code'].toString();
    phone = json['phone'].toString();
    phone2 = json['phone2'].toString();
    gender = json['gender'].toString();
    profession = json['profession'].toString();
    profile = json['profile'].toString();
    address = json['address'].toString();
    age = json['age'].toString();
    pinCode = json['pincode'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['role_id'] = roleId;
    data['name'] = name;
    data['fname'] = fname;
    data['lname'] = lname;
    data['email'] = email;
    data['country_code'] = countryCode;
    data['phone'] = phone;
    data['phone2'] = phone2;
    data['gender'] = gender;
    data['profession'] = profession;
    data['profile'] = profile;
    data['address'] = address;
    data['age'] = age;
    data['pincode'] = pinCode;
    return data;
  }
}
