class UniqueMealItemsModel {
  int? status;
  int? errorCode;
  Data? data;

  UniqueMealItemsModel({this.status, this.errorCode, this.data});

  UniqueMealItemsModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  String? userId;
  String? patientId;
  String? teamPatientId;
  String? customerName;
  String? isJain;
  String? totalUniqueItems;
  List<Categories>? categories;
  List<UniqueMealItems>? items;

  Data(
      {this.userId,
        this.patientId,
        this.teamPatientId,
        this.customerName,
        this.isJain,
        this.totalUniqueItems,
        this.categories,
        this.items});

  Data.fromJson(Map<String, dynamic> json) {
    userId = json['user_id'].toString();
    patientId = json['patient_id'].toString();
    teamPatientId = json['team_patient_id'].toString();
    customerName = json['customer_name'].toString();
    isJain = json['is_jain'].toString();
    totalUniqueItems = json['total_unique_items'].toString();
    if (json['categories'] != null) {
      categories = <Categories>[];
      json['categories'].forEach((v) {
        categories!.add(Categories.fromJson(v));
      });
    }
    if (json['items'] != null) {
      items = <UniqueMealItems>[];
      json['items'].forEach((v) {
        items!.add(UniqueMealItems.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['user_id'] = userId;
    data['patient_id'] = patientId;
    data['team_patient_id'] = teamPatientId;
    data['customer_name'] = customerName;
    data['is_jain'] = isJain;
    data['total_unique_items'] = totalUniqueItems;
    if (categories != null) {
      data['categories'] = categories!.map((v) => v.toJson()).toList();
    }
    if (items != null) {
      data['items'] = items!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Categories {
  int? categoryId;
  String? category;
  String? totalItems;
  List<UniqueMealItems>? items;

  Categories({this.categoryId, this.category, this.totalItems, this.items});

  Categories.fromJson(Map<String, dynamic> json) {
    categoryId = json['category_id'];
    category = json['category'].toString();
    totalItems = json['total_items'].toString();
    if (json['items'] != null) {
      items = <UniqueMealItems>[];
      json['items'].forEach((v) {
        items!.add(UniqueMealItems.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['category_id'] = categoryId;
    data['category'] = category;
    data['total_items'] = totalItems;
    if (items != null) {
      data['items'] = items!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class UniqueMealItems {
  int? itemId;
  String? name;
  String? mealTypeName;
  String? totalWeight;
  String? unit;
  String? occurrences;

  UniqueMealItems(
      {this.itemId,
        this.name,
        this.mealTypeName,
        this.totalWeight,
        this.unit,
        this.occurrences});

  UniqueMealItems.fromJson(Map<String, dynamic> json) {
    itemId = json['item_id'];
    name = json['name'].toString();
    mealTypeName = json['meal_type_name'].toString();
    totalWeight = json['total_weight'].toString();
    unit = json['unit'].toString();
    occurrences = json['occurrences'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['item_id'] = itemId;
    data['name'] = name;
    data['meal_type_name'] = mealTypeName;
    data['total_weight'] = totalWeight;
    data['unit'] = unit;
    data['occurrences'] = occurrences;
    return data;
  }
}