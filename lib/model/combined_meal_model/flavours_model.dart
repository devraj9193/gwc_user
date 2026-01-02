class Flavours {
  int? id;
  String? flavourName;
  String? finalProductName;
  String? thumbnail;
  String? recipeVideo;
  String? howToPrepare;
  String? finalMealName;
  String? isActive;
  String? createdAt;
  String? updatedAt;

  Flavours(
      {this.id,
        this.flavourName,
        this.finalProductName,
        this.thumbnail,
        this.recipeVideo,
        this.howToPrepare,
        this.finalMealName,
        this.isActive,
        this.createdAt,
        this.updatedAt});

  Flavours.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    flavourName = json['flavour_name'].toString();
    finalProductName = json['final_product_name'].toString();
    thumbnail = json['thumbnail'].toString();
    recipeVideo = json['recipe_video'].toString();
    howToPrepare = json['how_to_prepare'].toString();
    finalMealName = json['final_meal_name'].toString();
    isActive = json['is_active'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['flavour_name'] = flavourName;
    data['final_product_name'] = finalProductName;
    data['thumbnail'] = thumbnail;
    data['recipe_video'] = recipeVideo;
    data['how_to_prepare'] = howToPrepare;
    data['final_meal_name'] = finalMealName;
    data['is_active'] = isActive;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}