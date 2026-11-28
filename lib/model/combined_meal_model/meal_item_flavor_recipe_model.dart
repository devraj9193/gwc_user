class MealItemFlavorRecipeModel {
  int? status;
  int? errorCode;
  String? key;
  List<FlavorRecipe>? data;

  MealItemFlavorRecipeModel({this.status, this.errorCode, this.key, this.data});

  MealItemFlavorRecipeModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    key = json['key'].toString();
    if (json['data'] != null) {
      data = <FlavorRecipe>[];
      json['data'].forEach((v) {
        data!.add(FlavorRecipe.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    data['key'] = key;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class FlavorRecipe {
  int? id;
  int? mealItemId;
  int? flavourId;
  String? itemName;
  String? thumbnail;
  String? ingredients;
  String? howToCook;
  String? recipeVideo;
  String? createdAt;
  String? updatedAt;
  String? mealItemName;
  String? flavourName;

  FlavorRecipe(
      {this.id,
        this.mealItemId,
        this.flavourId,
        this.itemName,
        this.thumbnail,
        this.ingredients,
        this.howToCook,
        this.recipeVideo,
        this.createdAt,
        this.updatedAt,
        this.mealItemName,
        this.flavourName});

  FlavorRecipe.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    mealItemId = json['meal_item_id'];
    flavourId = json['flavour_id'];
    itemName = json['item_name'].toString();
    thumbnail = json['thumbnail'].toString();
    ingredients = json['ingridients'].toString();
    howToCook = json['how_to_cook'].toString();
    recipeVideo = json['recipe_video'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
    mealItemName = json['meal_item_name'].toString();
    flavourName = json['flavour_name'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['meal_item_id'] = mealItemId;
    data['flavour_id'] = flavourId;
    data['item_name'] = itemName;
    data['thumbnail'] = thumbnail;
    data['ingridients'] = ingredients;
    data['how_to_cook'] = howToCook;
    data['recipe_video'] = recipeVideo;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['meal_item_name'] = mealItemName;
    data['flavour_name'] = flavourName;
    return data;
  }
}
