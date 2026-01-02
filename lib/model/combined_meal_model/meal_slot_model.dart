import 'flavours_model.dart';

class MealSlot {
  int? id;
  int? itemId;
  String? name;
  String? mealTypeName;
  String? benefits;
  String? subtitle;
  String? itemPhoto;
  String? recipeVideoUrl;
  String? yogaVideoUrl;
  String? recipeUrl;
  String? howToStore;
  String? howToPrepare;
  List<Ingredient>? ingredient;
  List<Variation>? variation;
  List<Faq>? faq;
  String? cookingTime;
  List<Flavours>? flavours;

  MealSlot(
      {this.id,
        this.itemId,
        this.name,
        this.mealTypeName,
        this.benefits,
        this.subtitle,
        this.itemPhoto,
        this.recipeVideoUrl,
        this.yogaVideoUrl,
        this.recipeUrl,
        this.howToStore,
        this.howToPrepare,
        this.ingredient,
        this.variation,
        this.faq,
        this.cookingTime,
        this.flavours,
      });

  MealSlot.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    itemId = json['item_id'];
    name = json['name'];
    mealTypeName = json['meal_type_name'].toString();
    benefits = json['benefits'].toString();
    subtitle = json['subtitle'];
    itemPhoto = json['item_photo'].toString();
    recipeUrl = json['recipe_url'];
    recipeVideoUrl = json['recipe_video_url'];
    yogaVideoUrl = json['yoga_video_url'];
    howToStore = json['how_to_store'];
    howToPrepare = json['how_to_prepare'];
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
    data['id'] = id;
    data['item_id'] = itemId;
    data['name'] = name;
    data['meal_type_name'] = mealTypeName;
    data['benefits'] = benefits;
    data['subtitle'] = subtitle;
    data['recipe_video_url'] = recipeVideoUrl;
    data['yoga_video_url'] = yogaVideoUrl;
    data['item_photo'] = itemPhoto;
    data['recipe_url'] = recipeUrl;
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


class Ingredient {
  String? ingredientName;
  String? ingredientThumbnail;
  String? unit;
  String? qty;
  String? ingredientId;
  String? weightTypeId;

  Ingredient(
      {this.ingredientName,
        this.ingredientThumbnail,
        this.unit,
        this.qty,
        this.ingredientId,
        this.weightTypeId});

  Ingredient.fromJson(Map<String, dynamic> json) {
    ingredientName = json['ingredient_name'].toString();
    ingredientThumbnail = json['ingredient_thumbnail'].toString();
    unit = json['unit'].toString();
    qty = json['qty'].toString();
    ingredientId = json['ingredient_id'].toString();
    weightTypeId = json['weight_type_id'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['ingredient_name'] = ingredientName;
    data['ingredient_thumbnail'] = ingredientThumbnail;
    data['unit'] = unit;
    data['qty'] = qty;
    data['ingredient_id'] = ingredientId;
    data['weight_type_id'] = weightTypeId;
    return data;
  }
}

class Variation {
  String? variationTitle;
  String? variationDescription;

  Variation({this.variationTitle, this.variationDescription});

  Variation.fromJson(Map<String, dynamic> json) {
    variationTitle = json['variation_title'].toString();
    variationDescription = json['variation_description'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['variation_title'] = variationTitle;
    data['variation_description'] = variationDescription;
    return data;
  }
}

class Faq {
  String? faqQuestion;
  String? faqAnswer;

  Faq({this.faqQuestion, this.faqAnswer});

  Faq.fromJson(Map<String, dynamic> json) {
    faqQuestion = json['faq_question'].toString();
    faqAnswer = json['faq_answer'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['faq_question'] = faqQuestion;
    data['faq_answer'] = faqAnswer;
    return data;
  }
}