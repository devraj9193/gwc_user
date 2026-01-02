class EvalPage1Format {
  String fname;
  String lname;
  String maritalStatus;
  String phone;
  String email;
  String age;
  String gender;
  String dateOfBirth;
  String birthOfTime;
  String profession;
  String address1;
  String address2;
  String state;
  String city;
  String country;
  String pinCode;
  String? part;

  EvalPage1Format({
    required this.fname,
    required this.lname,
    required this.maritalStatus,
    required this.phone,
    required this.email,
    required this.age,
    required this.gender,
    required this.dateOfBirth,
    required this.birthOfTime,
    required this.profession,
    required this.address1,
    required this.address2,
    required this.state,
    required this.city,
    required this.country,
    required this.pinCode,
    this.part,
  });

  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['first_name'] = fname;
    data['last_name'] = lname;
    data['marital_status'] = maritalStatus;
    data['phone'] = phone;
    data['email'] = email;
    data['age'] = age;
    data['gender'] = gender;
    data['date_of_birth'] = dateOfBirth;
    data['time_of_birth'] = birthOfTime;
    data['profession'] = profession;
    data['address'] = address1;
    data['address2'] = address2;
    data['city'] = city;
    data['state'] = state;
    data['country'] = country;
    data['pincode'] = pinCode;
    data['part'] = part;
    return data;
  }

  factory EvalPage1Format.fromMap(Map<String, dynamic> map) {
    return EvalPage1Format(
      fname: map['first_name'] as String,
      lname: map['last_name'] as String,
      maritalStatus: map['marital_status'] as String,
      phone: map['phone'] as String,
      email: map['email'] as String,
      age: map['age'] as String,
      gender: map['gender'] as String,
      dateOfBirth: map['date_of_birth'] as String,
      birthOfTime: map['time_of_birth'] as String,
      profession: map['profession'] as String,
      address1: map['address'] as String,
      address2: map['address2'] as String,
      state: map['state'] as String,
      city: map['city'] as String,
      country: map['country'] as String,
      pinCode: map['pincode'] as String,
      part: map['part'] as String,
    );
  }
}
