
class Feedbacks {
  int? id;
  String? rating;
  // List<String>? file;
  String? feedback;
  AddedBy? addedBy;
  int? display;
  DateTime? createdAt;
  DateTime? updatedAt;

  Feedbacks({
     this.id,
     this.rating,
     // this.file,
     this.feedback,
     this.addedBy,
     this.display,
     this.createdAt,
     this.updatedAt,
  });

  factory Feedbacks.fromJson(Map<String, dynamic> json) => Feedbacks(
    id: json["id"],
    rating: json["rating"].toString(),
    // file: List<String>.from(json["file"].map((x) => x)),
    feedback: json["feedback"].toString(),
    addedBy: AddedBy.fromJson(json["added_by"]),
    display: json["display"],
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "rating": rating,
    // "file": List<dynamic>.from(file!.map((x) => x)),
    "feedback": feedback,
    "added_by": addedBy?.toJson(),
    "display": display,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };
}

class AddedBy {
  int? id;
  int? roleId;
  String? name;
  String? fname;
  String? lname;
  String? email;
  String? emailVerifiedAt;
  String? countryCode;
  String? phone;
  String? gender;
  String? profile;
  String? address;
  int? otp;
  String? deviceToken;
  String? webDeviceToken;
  String? deviceType;
  String? deviceId;
  String? age;
  String? kaleyraUserId;
  String? chatId;
  String? loginUsername;
  String? pincode;
  int? isDoctorAdmin;
  String? underAdminDoctor;
  String? successUserId;
  String? cetUserId;
  String? cetCompleted;
  String? uvUserId;
  int? isActive;
  String? addedBy;
  String? latitude;
  String? longitude;
  String? createdAt;
  DateTime? updatedAt;
  String? signupDate;

  AddedBy({
     this.id,
     this.roleId,
     this.name,
     this.fname,
     this.lname,
     this.email,
     this.emailVerifiedAt,
     this.countryCode,
     this.phone,
     this.gender,
     this.profile,
     this.address,
     this.otp,
     this.deviceToken,
     this.webDeviceToken,
     this.deviceType,
     this.deviceId,
     this.age,
     this.kaleyraUserId,
     this.chatId,
     this.loginUsername,
     this.pincode,
     this.isDoctorAdmin,
     this.underAdminDoctor,
     this.successUserId,
     this.cetUserId,
     this.cetCompleted,
     this.uvUserId,
     this.isActive,
     this.addedBy,
     this.latitude,
     this.longitude,
     this.createdAt,
     this.updatedAt,
     this.signupDate,
  });

  factory AddedBy.fromJson(Map<String, dynamic> json) => AddedBy(
    id: json["id"],
    roleId: json["role_id"],
    name: json["name"].toString(),
    fname: json["fname"].toString(),
    lname: json["lname"].toString(),
    email: json["email"].toString(),
    emailVerifiedAt: json["email_verified_at"].toString(),
    countryCode: json["country_code"].toString(),
    phone: json["phone"].toString(),
    gender: json["gender"].toString(),
    profile: json["profile"].toString(),
    address: json["address"].toString(),
    otp: json["otp"],
    deviceToken: json["device_token"].toString(),
    webDeviceToken: json["web_device_token"].toString(),
    deviceType: json["device_type"].toString(),
    deviceId: json["device_id"].toString(),
    age: json["age"].toString(),
    kaleyraUserId: json["kaleyra_user_id"].toString(),
    chatId: json["chat_id"].toString(),
    loginUsername: json["login_username"].toString(),
    pincode: json["pincode"].toString(),
    isDoctorAdmin: json["is_doctor_admin"],
    underAdminDoctor: json["under_admin_doctor"].toString(),
    successUserId: json["success_user_id"].toString(),
    cetUserId: json["cet_user_id"].toString(),
    cetCompleted: json["cet_completed"].toString(),
    uvUserId: json["uv_user_id"].toString(),
    isActive: json["is_active"],
    addedBy: json["added_by"].toString(),
    latitude: json["latitude"].toString(),
    longitude: json["longitude"].toString(),
    createdAt: json["created_at"].toString(),
    updatedAt: DateTime.parse(json["updated_at"]),
    signupDate: json["signup_date"].toString(),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "role_id": roleId,
    "name": name,
    "fname": fname,
    "lname": lname,
    "email": email,
    "email_verified_at": emailVerifiedAt,
    "country_code": countryCode,
    "phone": phone,
    "gender": gender,
    "profile": profile,
    "address": address,
    "otp": otp,
    "device_token": deviceToken,
    "web_device_token": webDeviceToken,
    "device_type": deviceType,
    "device_id": deviceId,
    "age": age,
    "kaleyra_user_id": kaleyraUserId,
    "chat_id": chatId,
    "login_username": loginUsername,
    "pincode": pincode,
    "is_doctor_admin": isDoctorAdmin,
    "under_admin_doctor": underAdminDoctor,
    "success_user_id": successUserId,
    "cet_user_id": cetUserId,
    "cet_completed": cetCompleted,
    "uv_user_id": uvUserId,
    "is_active": isActive,
    "added_by": addedBy,
    "latitude": latitude,
    "longitude": longitude,
    "created_at": createdAt,
    "updated_at": updatedAt?.toIso8601String(),
    "signup_date": signupDate,
  };
}