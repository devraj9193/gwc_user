class HomeRemediesModel {
  int? status;
  int? errorCode;
  String? key;
  Data? data;

  HomeRemediesModel({this.status, this.errorCode, this.key, this.data});

  HomeRemediesModel.fromJson(Map<String, dynamic> json) {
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
  List<HomeRemedies>? homeRemedies;

  Data({this.homeRemedies});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['home_remedies'] != null) {
      homeRemedies = <HomeRemedies>[];
      json['home_remedies'].forEach((v) {
        homeRemedies!.add(HomeRemedies.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (homeRemedies != null) {
      data['home_remedies'] =
          homeRemedies!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class HomeRemedies {
  String? name;
  String? thumbnail;
  String? isGeneral;
  String? knowMore;
  String? healAtHome;
  String? healAnywhere;
  String? whenToReachUs;

  HomeRemedies(
      {this.name,
        this.thumbnail,
        this.isGeneral,
        this.knowMore,
        this.healAtHome,
        this.healAnywhere,
        this.whenToReachUs});

  HomeRemedies.fromJson(Map<String, dynamic> json) {
    name = json['name'].toString();
    thumbnail = json['thumbnail'].toString();
    isGeneral = json['is_general'].toString();
    knowMore = json['know_more'].toString();
    healAtHome = json['heal_at_home'].toString();
    healAnywhere = json['heal_anywhere'].toString();
    whenToReachUs = json['when_to_reach_us'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['thumbnail'] = thumbnail;
    data['is_general'] = isGeneral;
    data['know_more'] = knowMore;
    data['heal_at_home'] = healAtHome;
    data['heal_anywhere'] = healAnywhere;
    data['when_to_reach_us'] = whenToReachUs;
    return data;
  }
}
