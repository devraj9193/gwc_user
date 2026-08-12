class UserModel {
  int? status;
  int? errorCode;
  String? key;
  Data? data;
  String? associatedSuccessMember;
  String? height;
  String? weight;

  UserModel({
    this.status,
    this.errorCode,
    this.key,
    this.data,
    this.associatedSuccessMember,
    this.height,
    this.weight,
  });

  UserModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    key = json['key'].toString();
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
    associatedSuccessMember = json['associated_success_member'].toString();
    height = json['height'].toString();
    weight = json['weight'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    data['key'] = key;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    data['associated_success_member'] = associatedSuccessMember;
    data['height'] = height;
    data['weight'] = weight;
    return data;
  }
}

class Data {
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
  String? isDoctorAdmin;

  Data({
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
    this.isDoctorAdmin,
  });

  Data.fromJson(Map<String, dynamic> json) {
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
    isDoctorAdmin = json['is_doctor_admin'].toString();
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
    data['is_doctor_admin'] = isDoctorAdmin;
    return data;
  }
}
