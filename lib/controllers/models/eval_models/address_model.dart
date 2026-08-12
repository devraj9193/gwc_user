class AddressModel {
  int? status;
  int? errorCode;
  String? key;
  Data? data;

  AddressModel({this.status, this.errorCode, this.key, this.data});

  AddressModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    key = json['key'].toString();
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    data['key'] = key;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? id;
  int? userId;
  String? address2;
  String? city;
  String? state;
  String? country;
  User? user;

  Data(
      {this.id,
        this.userId,
        this.address2,
        this.city,
        this.state,
        this.country,
        this.user});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    address2 = json['address2'].toString();
    city = json['city'].toString();
    state = json['state'].toString();
    country = json['country'].toString();
    user = json['user'] != null ? User.fromJson(json['user']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['user_id'] = userId;
    data['address2'] = address2;
    data['city'] = city;
    data['state'] = state;
    data['country'] = country;
    if (user != null) {
      data['user'] = user!.toJson();
    }
    return data;
  }
}

class User {
  int? id;
  String? name;
  String? address;
  String? pinCode;
  String? phone;
  String? phone2;
  String? signupDate;

  User(
      {this.id,
        this.name,
        this.address,
        this.pinCode,
        this.phone,
        this.phone2,
        this.signupDate});

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'].toString();
    address = json['address'].toString();
    pinCode = json['pincode'].toString();
    phone = json['phone'].toString();
    phone2 = json['phone2'].toString();
    signupDate = json['signup_date'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['address'] = address;
    data['pincode'] = pinCode;
    data['phone'] = phone;
    data['phone2'] = phone2;
    data['signup_date'] = signupDate;
    return data;
  }
}
