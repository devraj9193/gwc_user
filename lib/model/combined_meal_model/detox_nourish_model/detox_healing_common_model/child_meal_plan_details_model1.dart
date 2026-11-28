import '../../flavours_model.dart';
import '../../meal_slot_model.dart';

class ChildMealPlanDetailsModel1 {
  String? type;
  String? mealTime;
  int? itemId;
  int? mealId;
  String? name;
  String? mealTypeName;
  String? mealWeight;
  String? weightType;
  String? url;
  String? recipeVideoUrl;
  String? status;
  String? itemImage;
  String? subTitle;
  String? benefits;
  String? howToStore;
  String? howToPrepare;
  List<Ingredient>? ingredient;
  List<Variation>? variation;
  List<Faq>? faq;
  String? cookingTime;
  List<Flavours>? flavours;

  ChildMealPlanDetailsModel1(
      {this.type,
        this.mealTime,
        this.itemId,
        this.name,this.mealId,
        this.mealTypeName,
        this.mealWeight,
        this.weightType,
        this.url,
        this.recipeVideoUrl,
        this.status,
        this.subTitle,
        this.itemImage,
        this.benefits,
        this.howToStore,
        this.howToPrepare,
        this.ingredient,
        this.variation,
        this.faq,
        this.cookingTime,this.flavours,
      });

  ChildMealPlanDetailsModel1.fromJson(Map<String, dynamic> json) {

    int? _parseInt(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is num) return value.toInt();

      final text = value.toString().trim();
      if (text.isEmpty) return null;

      return int.tryParse(text);
    }

    // print("ChildMealPlanDetailsModel1.fromJson");
    type = json['type'] ?? '';
    mealTime = json['meal_time'].toString();
    itemId = _parseInt(json['item_id']);
    mealId = _parseInt(json['meal_id']);
    name = json['name'].toString();
    mealTypeName = json['meal_type_name'].toString();
    mealWeight = json['meal_weight'].toString();
    weightType = json['weight_type'].toString();
    url = json['url'].toString();
    recipeVideoUrl = json['recipe_video_url'].toString();
    status = json['status'].toString();
    subTitle = json['subtitle'] ?? '';
    itemImage = json['item_photo'].toString();
    benefits = json['benefits'].toString();
    howToStore = json['how_to_store'].toString();
    howToPrepare = json['how_to_prepare'].toString();
    if (json['ingredient'] != null) {
      ingredient = <Ingredient>[];
      json['ingredient'].forEach((v) {
        ingredient!.add(Ingredient.fromJson(v));
      });
    }
    if (json['variation'] != null) {
      variation = <Variation>[];
      json['variation'].forEach((v) {
        variation!.add(Variation.fromJson(v));
      });
    }
    if (json['faq'] != null) {
      faq = <Faq>[];
      json['faq'].forEach((v) {
        faq!.add(Faq.fromJson(v));
      });
    }
    cookingTime = json['cooking_time'].toString();
    if (json['flavours'] != null) {
      flavours = <Flavours>[];
      json['flavours'].forEach((v) {
        flavours!.add(Flavours.fromJson(v));
      });
    }
  }


  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['type'] = type;
    data['meal_time'] = mealTime;
    data['item_id'] = itemId;
    data['meal_id'] = mealId;
    data['name'] = name;
    data['meal_type_name'] = mealTypeName;
    data['meal_weight'] = mealWeight;
    data['weight_type'] = weightType;
    data['url'] = url;
    data['recipe_video_url'] = recipeVideoUrl;
    data['status'] = status;
    data['subtitle'] = subTitle;
    data['item_photo'] = itemImage;
    data['benefits'] = benefits;
    data['how_to_store'] = howToStore;
    data['how_to_prepare'] = howToPrepare;
    if (ingredient != null) {
      data['ingredient'] = ingredient!.map((v) => v.toJson()).toList();
    }
    if (variation != null) {
      data['variation'] = variation!.map((v) => v.toJson()).toList();
    }
    if (faq != null) {
      data['faq'] = faq!.map((v) => v.toJson()).toList();
    }
    data['cooking_time'] = cookingTime;
    if (flavours != null) {
      data['flavours'] = flavours!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

//
// class Ingredient {
//   String? ingredientName;
//   String? ingredientThumbnail;
//   String? unit;
//   String? qty;
//   String? ingredientId;
//   String? weightTypeId;
//
//   Ingredient(
//       {this.ingredientName,
//         this.ingredientThumbnail,
//         this.unit,
//         this.qty,
//         this.ingredientId,
//         this.weightTypeId});
//
//   Ingredient.fromJson(Map<String, dynamic> json) {
//     ingredientName = json['ingredient_name'];
//     ingredientThumbnail = json['ingredient_thumbnail'];
//     unit = json['unit'];
//     qty = json['qty'];
//     ingredientId = json['ingredient_id'];
//     weightTypeId = json['weight_type_id'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['ingredient_name'] = this.ingredientName;
//     data['ingredient_thumbnail'] = this.ingredientThumbnail;
//     data['unit'] = this.unit;
//     data['qty'] = this.qty;
//     data['ingredient_id'] = this.ingredientId;
//     data['weight_type_id'] = this.weightTypeId;
//     return data;
//   }
// }
//
// class Variation {
//   String? variationTitle;
//   String? variationDescription;
//
//   Variation({this.variationTitle, this.variationDescription});
//
//   Variation.fromJson(Map<String, dynamic> json) {
//     variationTitle = json['variation_title'];
//     variationDescription = json['variation_description'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['variation_title'] = this.variationTitle;
//     data['variation_description'] = this.variationDescription;
//     return data;
//   }
// }
//
// class Faq {
//   String? faqQuestion;
//   String? faqAnswer;
//
//   Faq({this.faqQuestion, this.faqAnswer});
//
//   Faq.fromJson(Map<String, dynamic> json) {
//     faqQuestion = json['faq_question'];
//     faqAnswer = json['faq_answer'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['faq_question'] = this.faqQuestion;
//     data['faq_answer'] = this.faqAnswer;
//     return data;
//   }
// }