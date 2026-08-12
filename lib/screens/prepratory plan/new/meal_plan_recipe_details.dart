import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/constants.dart';

import '../../../model/combined_meal_model/detox_nourish_model/detox_healing_common_model/child_meal_plan_details_model1.dart';
import '../../../model/combined_meal_model/meal_slot_model.dart';
import '../../../widgets/iamge_picker_widget/thumbnail_view.dart';
import '../../../widgets/widgets.dart';

class UserModels {
  final int id;
  final String title;

  UserModels({required this.id, required this.title});
}

class MealPlanRecipeDetails extends StatefulWidget {
  /// we r using only meal parameter to diaply all the meal recipe
  final MealSlot? meal;
  final ChildMealPlanDetailsModel1? mealPlanRecipe;
  final bool isFromProgram;
  const MealPlanRecipeDetails({
    Key? key,
    this.meal,
    this.mealPlanRecipe,
    this.isFromProgram = false,
  }) : super(key: key);

  @override
  State<MealPlanRecipeDetails> createState() => _MealPlanRecipeDetailsState();
}

class _MealPlanRecipeDetailsState extends State<MealPlanRecipeDetails> {
  // String selectedDetails = '';
  //
  // List colors = [
  //   newDashboardGreenButtonColor.withOpacity(0.3),
  //   kNumberCircleRed.withOpacity(0.3),
  //   kNumberCirclePurple.withOpacity(0.3),
  // ];
  //
  // List<UserModels> getDetailsList() {
  //   if (widget.isFromProgram) {
  //     final recipe = widget.mealPlanRecipe;
  //     if (recipe == null) return [];
  //
  //     List<UserModels> list = [];
  //
  //     final hasIngredients = recipe.ingredient?.any(
  //           (e) => (e.ingredientName?.trim().isNotEmpty ?? false),
  //         ) ??
  //         false;
  //
  //     final hasHowToPrepare = recipe.howToPrepare != null &&
  //         recipe.howToPrepare!.trim().isNotEmpty &&
  //         recipe.howToPrepare!.trim().toLowerCase() != "null";
  //
  //     final hasVariations = recipe.variation?.any(
  //           (e) => (e.variationTitle?.trim().isNotEmpty ?? false),
  //         ) ??
  //         false;
  //
  //     final hasHowToStore = recipe.howToStore != null &&
  //         recipe.howToStore!.trim().isNotEmpty &&
  //         recipe.howToStore!.trim().toLowerCase() != "null";
  //
  //     final hasFAQ = recipe.faq?.any(
  //           (e) => (e.faqQuestion?.trim().isNotEmpty ?? false),
  //         ) ??
  //         false;
  //
  //     if (hasIngredients) list.add(UserModels(id: 1, title: "Ingredients"));
  //     if (hasHowToPrepare) list.add(UserModels(id: 2, title: "How to make it"));
  //     if (hasVariations) list.add(UserModels(id: 3, title: "Variations"));
  //     if (hasHowToStore) list.add(UserModels(id: 4, title: "How to Store"));
  //     if (hasFAQ) list.add(UserModels(id: 5, title: "FAQ"));
  //
  //     return list;
  //   } else {
  //     final recipe = widget.meal;
  //     if (recipe == null) return [];
  //
  //     List<UserModels> list = [];
  //
  //     final hasIngredients = recipe.ingredient?.any(
  //           (e) => (e.ingredientName?.trim().isNotEmpty ?? false),
  //         ) ??
  //         false;
  //
  //     final hasHowToPrepare = recipe.howToPrepare?.trim().isNotEmpty ?? false;
  //
  //     final hasVariations = recipe.variation?.any(
  //           (e) => (e.variationTitle?.trim().isNotEmpty ?? false),
  //         ) ??
  //         false;
  //
  //     final hasHowToStore = recipe.howToStore != null &&
  //         recipe.howToStore!.trim().isNotEmpty &&
  //         recipe.howToStore!.trim().toLowerCase() != "null";
  //
  //     final hasFAQ = recipe.faq?.any(
  //           (e) => (e.faqQuestion?.trim().isNotEmpty ?? false),
  //         ) ??
  //         false;
  //
  //     if (hasIngredients) list.add(UserModels(id: 1, title: "Ingredients"));
  //     if (hasHowToPrepare) list.add(UserModels(id: 2, title: "How to make it"));
  //     if (hasVariations) list.add(UserModels(id: 3, title: "Variations"));
  //     if (hasHowToStore) list.add(UserModels(id: 4, title: "How to Store"));
  //     if (hasFAQ) list.add(UserModels(id: 5, title: "FAQ"));
  //
  //     return list;
  //   }
  // }
  //
  // Widget buildRightContent() {
  //   if (widget.isFromProgram) {
  //     final data = widget.mealPlanRecipe;
  //     if (data == null) return const SizedBox();
  //
  //     switch (selectedDetails) {
  //       case 'Ingredients':
  //         return buildIngredient(context, data.ingredient ?? []);
  //       case 'How to make it':
  //         return buildHowToMakeIt(data.howToPrepare ?? '');
  //       case 'Variations':
  //         return buildVariations(data.variation ?? []);
  //       case 'How to Store':
  //         return buildHowToStore(data.howToStore ?? '');
  //       case 'FAQ':
  //         return buildFAQ(data.faq ?? []);
  //       default:
  //         return const SizedBox();
  //     }
  //   } else {
  //     final data = widget.meal;
  //     if (data == null) return const SizedBox();
  //
  //     switch (selectedDetails) {
  //       case 'Ingredients':
  //         return buildIngredient(context, data.ingredient ?? []);
  //       case 'How to make it':
  //         return buildHowToMakeIt(data.howToPrepare ?? '');
  //       case 'Variations':
  //         return buildVariations(data.variation ?? []);
  //       case 'How to Store':
  //         return buildHowToStore(data.howToStore ?? '');
  //       case 'FAQ':
  //         return buildFAQ(data.faq ?? []);
  //       default:
  //         return const SizedBox();
  //     }
  //   }
  // }
  //
  // @override
  // void initState() {
  //   super.initState();
  //
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     final available = getDetailsList();
  //     if (available.isNotEmpty) {
  //       setState(() {
  //         selectedDetails = available.first.title;
  //       });
  //     }
  //   });
  // }
  //
  // @override
  // Widget build(BuildContext context) {
  //   final ChildMealPlanDetailsModel1? mealPlanRecipes = widget.mealPlanRecipe;
  //   final MealSlot? meals = widget.meal;
  //
  //   return Scaffold(
  //     backgroundColor: profileBackGroundColor,
  //     body: SafeArea(
  //       child: MediaQuery.of(context).size.shortestSide > 600
  //           ? widget.isFromProgram
  //               ? buildScreen(
  //                   itemPhoto: mealPlanRecipes?.itemImage ?? '',
  //                   itemName: mealPlanRecipes?.name ?? '',
  //                   itemCookingTime:
  //                       "${mealPlanRecipes?.cookingTime == 'null' ? '' : mealPlanRecipes?.cookingTime}",
  //                   ingredient: mealPlanRecipes!.ingredient,
  //                   howToPrepare: mealPlanRecipes.howToPrepare,
  //                   variation: mealPlanRecipes.variation,
  //                   howToStore: mealPlanRecipes.howToStore,
  //                   faq: mealPlanRecipes.faq,
  //                 )
  //               : buildScreen(
  //                   itemPhoto: meals?.itemPhoto ?? '',
  //                   itemName: meals?.name ?? '',
  //                   itemCookingTime:
  //                       "${meals?.cookingTime == 'null' ? '' : meals?.cookingTime}",
  //                   ingredient: meals!.ingredient,
  //                   howToPrepare: meals.howToPrepare,
  //                   variation: meals.variation,
  //                   howToStore: meals.howToStore,
  //                   faq: meals.faq,
  //                 )
  //           : widget.isFromProgram
  //               ? buildMobileScreen(
  //                   itemPhoto: mealPlanRecipes?.itemImage ?? '',
  //                   itemName: mealPlanRecipes?.name ?? '',
  //                   itemCookingTime:
  //                       "${mealPlanRecipes?.cookingTime == 'null' ? '' : mealPlanRecipes?.cookingTime}",
  //                   ingredient: mealPlanRecipes!.ingredient,
  //                   howToPrepare: mealPlanRecipes.howToPrepare,
  //                   variation: mealPlanRecipes.variation,
  //                   howToStore: mealPlanRecipes.howToStore,
  //                   faq: mealPlanRecipes.faq,
  //                 )
  //               : buildMobileScreen(
  //                   itemPhoto: meals?.itemPhoto ?? '',
  //                   itemName: meals?.name ?? '',
  //                   itemCookingTime:
  //                       "${meals?.cookingTime == 'null' ? '' : meals?.cookingTime}",
  //                   ingredient: meals!.ingredient,
  //                   howToPrepare: meals.howToPrepare,
  //                   variation: meals.variation,
  //                   howToStore: meals.howToStore,
  //                   faq: meals.faq,
  //                 ),
  //     ),
  //   );
  // }

  String selectedDetails = '';

  List<Color> colors = [
    newDashboardGreenButtonColor.withOpacity(0.3),
    kNumberCircleRed.withOpacity(0.3),
    kNumberCirclePurple.withOpacity(0.3),
  ];

  List<UserModels> getDetailsList() {
    if (widget.isFromProgram) {
      final recipe = widget.mealPlanRecipe;
      if (recipe == null) return [];

      final hasIngredients = recipe.ingredient
              ?.any((e) => e.ingredientName?.trim().isNotEmpty ?? false) ??
          false;
      final hasHowToPrepare =
          (recipe.howToPrepare?.trim().isNotEmpty ?? false) &&
              recipe.howToPrepare!.trim().toLowerCase() != "null";
      final hasVariations = recipe.variation
              ?.any((e) => e.variationTitle?.trim().isNotEmpty ?? false) ??
          false;
      final hasHowToStore = (recipe.howToStore?.trim().isNotEmpty ?? false) &&
          recipe.howToStore!.trim().toLowerCase() != "null";
      final hasFAQ =
          recipe.faq?.any((e) => e.faqQuestion?.trim().isNotEmpty ?? false) ??
              false;

      return [
        if (hasIngredients) UserModels(id: 1, title: "Ingredients"),
        if (hasHowToPrepare) UserModels(id: 2, title: "How to make it"),
        if (hasVariations) UserModels(id: 3, title: "Variations"),
        if (hasHowToStore) UserModels(id: 4, title: "How to Store"),
        if (hasFAQ) UserModels(id: 5, title: "FAQ"),
      ];
    } else {
      final recipe = widget.meal;
      if (recipe == null) return [];

      final hasIngredients = recipe.ingredient
              ?.any((e) => e.ingredientName?.trim().isNotEmpty ?? false) ??
          false;
      final hasHowToPrepare = recipe.howToPrepare?.trim().isNotEmpty ?? false;
      final hasVariations = recipe.variation
              ?.any((e) => e.variationTitle?.trim().isNotEmpty ?? false) ??
          false;
      final hasHowToStore = (recipe.howToStore?.trim().isNotEmpty ?? false) &&
          recipe.howToStore!.trim().toLowerCase() != "null";
      final hasFAQ =
          recipe.faq?.any((e) => e.faqQuestion?.trim().isNotEmpty ?? false) ??
              false;

      return [
        if (hasIngredients) UserModels(id: 1, title: "Ingredients"),
        if (hasHowToPrepare) UserModels(id: 2, title: "How to make it"),
        if (hasVariations) UserModels(id: 3, title: "Variations"),
        if (hasHowToStore) UserModels(id: 4, title: "How to Store"),
        if (hasFAQ) UserModels(id: 5, title: "FAQ"),
      ];
    }
  }

  Widget buildRightContent() {
    if (widget.isFromProgram) {
      final data = widget.mealPlanRecipe;
      if (data == null) return const SizedBox();

      switch (selectedDetails) {
        case 'Ingredients':
          return buildIngredient(context, data.ingredient ?? []);
        case 'How to make it':
          return buildHowToMakeIt(data.howToPrepare ?? '');
        case 'Variations':
          return buildVariations(data.variation ?? []);
        case 'How to Store':
          return buildHowToStore(data.howToStore ?? '');
        case 'FAQ':
          return buildFAQ(data.faq ?? []);
        default:
          return const SizedBox();
      }
    } else {
      final data = widget.meal;
      if (data == null) return const SizedBox();

      switch (selectedDetails) {
        case 'Ingredients':
          return buildIngredient(context, data.ingredient ?? []);
        case 'How to make it':
          return buildHowToMakeIt(data.howToPrepare ?? '');
        case 'Variations':
          return buildVariations(data.variation ?? []);
        case 'How to Store':
          return buildHowToStore(data.howToStore ?? '');
        case 'FAQ':
          return buildFAQ(data.faq ?? []);
        default:
          return const SizedBox();
      }
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final available = getDetailsList();
      if (available.isNotEmpty) {
        setState(() {
          selectedDetails = available.first.title;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.isFromProgram ? widget.mealPlanRecipe : widget.meal;

    if (recipe == null) return const SizedBox();

    final itemPhoto = widget.isFromProgram
        ? ((recipe as ChildMealPlanDetailsModel1).flavours != null &&
                (recipe).flavours!.isNotEmpty)
            ? (recipe).flavours!.first.thumbnail ?? (recipe).itemImage
            : (recipe).itemImage
        : ((recipe as MealSlot).flavours != null &&
                (recipe).flavours!.isNotEmpty)
            ? (recipe).flavours!.first.thumbnail ?? (recipe).itemPhoto
            : (recipe).itemPhoto;

    final itemName = widget.isFromProgram
        ? ((recipe as ChildMealPlanDetailsModel1).flavours != null &&
                (recipe).flavours!.isNotEmpty)
            ? (recipe).flavours!.first.finalMealName ?? ''
            : (((recipe).mealTypeName == "null" ||
                    (recipe).mealTypeName!.isEmpty)
                ? ((recipe).name ?? '')
                : ((recipe).mealTypeName ?? ''))
        : ((recipe as MealSlot).flavours != null &&
                (recipe).flavours!.isNotEmpty)
            ? (recipe).flavours!.first.finalMealName ?? ''
            : (((recipe).mealTypeName == "null" ||
                    (recipe).mealTypeName!.isEmpty)
                ? ((recipe).name ?? '')
                : ((recipe).mealTypeName ?? ''));

    final itemCookingTime = widget.isFromProgram
        ? ((recipe as ChildMealPlanDetailsModel1).cookingTime == 'null'
            ? ''
            : (recipe).cookingTime ?? '')
        : ((recipe as MealSlot).cookingTime == 'null'
            ? ''
            : (recipe).cookingTime ?? '');

    final builder = MediaQuery.of(context).size.shortestSide > 600
        ? buildScreen
        : buildMobileScreen;

    return Scaffold(
      backgroundColor: profileBackGroundColor,
      body: SafeArea(
        child: builder(
          itemPhoto: itemPhoto ?? '',
          itemName: itemName,
          itemCookingTime: itemCookingTime,
          ingredient: widget.isFromProgram
              ? (recipe as ChildMealPlanDetailsModel1).ingredient
              : (recipe as MealSlot).ingredient,
          howToPrepare: widget.isFromProgram
              ? (recipe as ChildMealPlanDetailsModel1).howToPrepare
              : (recipe as MealSlot).howToPrepare,
          variation: widget.isFromProgram
              ? (recipe as ChildMealPlanDetailsModel1).variation
              : (recipe as MealSlot).variation,
          howToStore: widget.isFromProgram
              ? (recipe as ChildMealPlanDetailsModel1).howToStore
              : (recipe as MealSlot).howToStore,
          faq: widget.isFromProgram
              ? (recipe as ChildMealPlanDetailsModel1).faq
              : (recipe as MealSlot).faq,
        ),
      ),
    );
  }

  buildScreen({
    String? itemPhoto,
    String? itemName,
    String? itemCookingTime,
    List<Ingredient>? ingredient,
    String? howToPrepare,
    List<Variation>? variation,
    String? howToStore,
    List<Faq>? faq,
  }) {
    debugPrint("Thumbnail : $itemPhoto");
    final details = getDetailsList();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: Container(
            height: double.maxFinite,
            margin: EdgeInsets.symmetric(vertical: 2.h, horizontal: 3.w),
            padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
            decoration: BoxDecoration(
              color: gWhiteColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        decoration: const BoxDecoration(
                          color: gWhiteColor,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: Icon(
                            Icons.arrow_back_ios_new_sharp,
                            color: gBlackColor,
                            size: 2.h,
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                        ),
                      ),
                      SizedBox(width: 1.w),
                      Text(
                        itemName ?? '',
                        style: TextStyle(
                          fontSize: 15.dp,
                          fontFamily: kFontMedium,
                          color: gBlackColor,
                        ),
                      ),
                    ],
                  ),
                  Center(
                    child: Container(
                      margin: EdgeInsets.only(top: 4.h, bottom: 2.h),
                      decoration: BoxDecoration(
                        color: gWhiteColor,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          itemPhoto ?? '',
                          height: 20.h,
                          errorBuilder: (context, error, stackTrace) => Image(
                            height: 20.h,
                            fit: BoxFit.fill,
                            image: const AssetImage(
                              'assets/images/meal_placeholder.png',
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  itemCookingTime == "0"
                      ? SizedBox(height: 2.h)
                      : Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 3.w, vertical: 1.h),
                          margin: EdgeInsets.symmetric(
                              horizontal: 3.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: gWhiteColor,
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 10,
                                spreadRadius: 2,
                              ),
                            ],
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    "Cooking Time ",
                                    style: TextStyle(
                                      color: gHintTextColor,
                                      height: 2,
                                      fontFamily: kFontBook,
                                      fontSize: 14.dp,
                                    ),
                                  ),
                                  Icon(
                                    Icons.timer_outlined,
                                    color: gHintTextColor,
                                    size: 2.5.h,
                                  ),
                                ],
                              ),
                              Text(
                                itemCookingTime ?? '',
                                style: TextStyle(
                                  fontSize: 15.dp,
                                  fontFamily: kFontMedium,
                                  color: gBlackColor,
                                  height: 2,
                                ),
                              ),
                            ],
                          ),
                        ),
                  ...details.map((item) {
                    final isSelected = selectedDetails == item.title;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedDetails = item.title;
                        });
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 1.w, vertical: 1.5.h),
                        margin: EdgeInsets.symmetric(
                            vertical: 1.h, horizontal: 2.w),
                        decoration: BoxDecoration(
                            color: isSelected ? gsecondaryColor : gWhiteColor,
                            borderRadius: BorderRadius.circular(10)),
                        child: Text(
                          item.title,
                          style: TextStyle(
                            color: selectedDetails == item.title
                                ? gWhiteColor
                                : kTextColor,
                            fontFamily: selectedDetails == item.title
                                ? kFontMedium
                                : kFontBook,
                            fontSize: 14.dp,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          flex: 6,
          child: Container(
            height: double.maxFinite,
            margin: EdgeInsets.only(top: 2.h, bottom: 2.h, right: 2.w),
            padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
            decoration: BoxDecoration(
              color: gWhiteColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: SingleChildScrollView(child: buildRightContent())), 
              ],
            ),
          ),
        ),
      ],
    );
  }

  buildMobileScreen({
    String? itemPhoto,
    String? itemName,
    String? itemCookingTime,
    List<Ingredient>? ingredient,
    String? howToPrepare,
    List<Variation>? variation,
    String? howToStore,
    List<Faq>? faq,
  }) {
    double screenHeight = MediaQuery.of(context).size.height;

    print("Thumbnail : $itemPhoto");

    return Scaffold(
      backgroundColor: gWhiteColor,
      body: Column(
        children: [
          /// HEADER
          SizedBox(
            height: 35.h,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: gsecondaryColor.withOpacity(.05),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                  child: Center(
                    child: ThumbnailView(
                      context: context,
                      imageUrl: itemPhoto ?? '',
                      height: 22.h,
                      width: 45.w,
                    ),
                    // ImageNetwork(
                    //   image: itemPhoto ?? '',
                    //   height: 22.h,
                    //   width: 45.w,
                    //   duration: 1500,
                    //   fitAndroidIos: BoxFit.cover,
                    //   fitWeb: BoxFitWeb.contain,
                    //   onLoading: const CircularProgressIndicator(),
                    //   onError: const Image(
                    //     image: AssetImage(
                    //       "assets/images/meal_placeholder.png",
                    //     ),
                    //   ),
                    // ),
                  ),
                ),

                Positioned(
                  top: 1.5.h,
                  left: 1.5.w,
                  child: buildAppBar(() {
                    Navigator.pop(context);
                  }),
                ),

                /// FLOATING CARD
                Positioned(
                  left: 8.w,
                  right: 8.w,
                  bottom: -4.h,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 4.w,
                      vertical: 1.5.h,
                    ),
                    decoration: BoxDecoration(
                      color: gWhiteColor,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          itemName ?? '',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: gBlackColor,
                            fontFamily: kFontBold,
                            fontSize: 16.dp,
                          ),
                        ),
                        if (itemCookingTime != "0" &&
                            itemCookingTime!.isNotEmpty)
                          Padding(
                            padding: EdgeInsets.only(top: 1.h),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.timer_outlined,
                                  size: 18,
                                  color: gHintTextColor,
                                ),
                                SizedBox(width: 1.w),
                                Text(
                                  itemCookingTime,
                                  style: TextStyle(
                                    color: gHintTextColor,
                                    fontFamily: kFontBook,
                                    fontSize: 13.dp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 5.h),

          /// CONTENT CARD
          Expanded(
            child: Column(
              children: [
                SizedBox(height: 1.h),

                /// TABS
                SizedBox(
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: 3.w),
                    itemCount: getDetailsList().length,
                    itemBuilder: (_, index) {
                      final item = getDetailsList()[index];
                      final isSelected = selectedDetails == item.title;

                      return InkWell(
                        onTap: () {
                          setState(() {
                            selectedDetails = item.title;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: EdgeInsets.only(right: 4.w),
                          padding: EdgeInsets.symmetric(horizontal: 4.w),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: isSelected
                                    ? gsecondaryColor
                                    : Colors.transparent,
                                width: 3,
                              ),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            item.title,
                            style: TextStyle(
                              fontSize: 13.dp,
                              fontFamily: isSelected ? kFontMedium : kFontBook,
                              color:
                                  isSelected ? gsecondaryColor : gHintTextColor,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                Divider(
                  height: 1,
                  color: Colors.grey.shade300,
                ),

                /// SCROLLABLE CONTENT
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.all(4.w),
                    child: buildRightContent(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    // return Stack(
    //   children: [
    //     Positioned(
    //       top: 0,
    //       left: 0,
    //       right: 0,
    //       child: Container(
    //         height: screenHeight * 0.35,
    //         decoration: BoxDecoration(
    //           color: gsecondaryColor.withOpacity(0.05),
    //           borderRadius: const BorderRadius.only(
    //             bottomLeft: Radius.circular(30),
    //             bottomRight: Radius.circular(30),
    //           ),
    //         ),
    //         child: Center(
    //           child: ImageNetwork(
    //             image: itemPhoto ?? '',
    //             height: 200,
    //             width: 180,
    //             // height: screenHeight * 0.35,
    //             // width: double.maxFinite,
    //             duration: 1500,
    //             onPointer: true,
    //             debugPrint: false,
    //             // fullScreen: false,
    //             borderRadius: const BorderRadius.only(
    //               bottomLeft: Radius.circular(30),
    //               bottomRight: Radius.circular(30),
    //             ),
    //             fitAndroidIos: BoxFit.cover,
    //             fitWeb: BoxFitWeb.contain,
    //             onLoading: const CircularProgressIndicator(
    //               color: Colors.indigoAccent,
    //             ),
    //             onError: const Image(
    //               image: AssetImage(
    //                 "assets/images/meal_placeholder.png",
    //               ),
    //               fit: BoxFit.contain,
    //             ),
    //             onTap: () {
    //               debugPrint("©gabriel_patrick_souza");
    //             },
    //           ),
    //         ),
    //       ),
    //     ),
    //     Positioned(
    //       top: 1.5.h,
    //       left: 1.5.w,
    //       child: buildAppBar(() {
    //         Navigator.pop(context);
    //       }),
    //     ),
    //     Positioned(
    //       top: 30.h,
    //       left: 0.w,
    //       right: 0.w,
    //       child: Padding(
    //         padding: EdgeInsets.symmetric(horizontal: 3.w),
    //         child: Column(
    //           crossAxisAlignment: CrossAxisAlignment.start,
    //           children: [
    //             Center(
    //               child: IntrinsicWidth(
    //                 child: Container(
    //                   padding:
    //                       EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
    //                   decoration: BoxDecoration(
    //                     color: gWhiteColor,
    //                     boxShadow: [
    //                       BoxShadow(
    //                         color: kLineColor.withOpacity(0.5),
    //                         offset: const Offset(2, 5),
    //                         blurRadius: 5,
    //                       )
    //                     ],
    //                     borderRadius: BorderRadius.circular(10),
    //                   ),
    //                   child: Column(
    //                     mainAxisAlignment: MainAxisAlignment.center,
    //                     crossAxisAlignment: CrossAxisAlignment.center,
    //                     children: [
    //                       Text(
    //                         itemName ?? '',
    //                         style: TextStyle(
    //                           color: gBlackColor,
    //                           fontFamily: kFontBold,
    //                           fontSize: 15.dp,
    //                         ),
    //                       ),
    //                       itemCookingTime == "0"
    //                           ? const SizedBox()
    //                           : SizedBox(height: 1.5.h),
    //                       itemCookingTime == "0"
    //                           // || itemCookingTime!.isEmpty
    //                           ? const SizedBox()
    //                           : Row(
    //                               mainAxisAlignment: MainAxisAlignment.center,
    //                               crossAxisAlignment: CrossAxisAlignment.center,
    //                               children: [
    //                                 Text(
    //                                   "Cooking Time ",
    //                                   style: TextStyle(
    //                                     color: gHintTextColor,
    //                                     height: 1.3,
    //                                     fontFamily: kFontBook,
    //                                     fontSize: 14.dp,
    //                                   ),
    //                                 ),
    //                                 Icon(
    //                                   Icons.timer_outlined,
    //                                   color: gHintTextColor,
    //                                   size: 2.5.h,
    //                                 ),
    //                                 SizedBox(width: 0.5.w),
    //                                 Text(
    //                                   " -  ${itemCookingTime ?? ''}",
    //                                   style: TextStyle(
    //                                     color: gHintTextColor,
    //                                     height: 1.3,
    //                                     fontFamily: kFontBook,
    //                                     fontSize: 14.dp,
    //                                   ),
    //                                 ),
    //                               ],
    //                             ),
    //                     ],
    //                   ),
    //                 ),
    //               ),
    //             ),
    //             SizedBox(height: 2.h),
    //             SizedBox(
    //               height: 48,
    //               child: ListView(
    //                 scrollDirection: Axis.horizontal,
    //                 padding: const EdgeInsets.symmetric(horizontal: 8),
    //                 children: getDetailsList().map((item) {
    //                   final isSelected = selectedDetails == item.title;
    //                   return GestureDetector(
    //                     onTap: () {
    //                       setState(() {
    //                         selectedDetails = item.title;
    //                       });
    //                     },
    //                     child: Container(
    //                       alignment: Alignment.center,
    //                       margin: const EdgeInsets.symmetric(horizontal: 8),
    //                       padding: const EdgeInsets.symmetric(
    //                           horizontal: 16, vertical: 8),
    //                       decoration: BoxDecoration(
    //                         border: isSelected
    //                             ? const Border(
    //                                 bottom: BorderSide(
    //                                   color: gsecondaryColor,
    //                                   width: 2,
    //                                 ),
    //                               )
    //                             : null,
    //                       ),
    //                       child: Text(
    //                         item.title,
    //                         style: TextStyle(
    //                           fontSize: 14,
    //                           fontFamily: isSelected ? kFontMedium : kFontBook,
    //                           color: isSelected ? gBlackColor : gHintTextColor,
    //                         ),
    //                       ),
    //                     ),
    //                   );
    //                 }).toList(),
    //               ),
    //             ),
    //             const Divider(height: 1),
    //             Padding(
    //               padding: const EdgeInsets.all(16.0),
    //               child: buildRightContent(),
    //             ),
    //           ],
    //         ),
    //       ),
    //     ),
    //   ],
    // );
  }

  bool isValidText(String? text) {
    return text != null && text.trim().isNotEmpty && text.trim() != "null";
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.h),
      child: Text(
        title,
        style: TextStyle(
          color: gBlackColor,
          fontFamily: kFontBold,
          fontSize: 16.dp,
        ),
      ),
    );
  }

  Widget profileTile(String title, String subTitle,
      {bool isMultiline = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isValidText(title))
            Text(title,
                style: TextStyle(
                    color: gBlackColor,
                    fontFamily: kFontBold,
                    fontSize: 15.dp)),
          if (isValidText(title)) SizedBox(height: 1.h),
          Text(
            isMultiline ? subTitle.replaceAll('*', '\n') : subTitle,
            style: TextStyle(
                color: gHintTextColor,
                height: 1.3,
                fontFamily: kFontBook,
                fontSize: 13.dp),
          ),
        ],
      ),
    );
  }

  Widget buildIngredient(BuildContext context, List<Ingredient>? ingredient) {
    if (ingredient == null || ingredient.isEmpty) return const SizedBox();
    return Container(
      padding: const EdgeInsets.all(10),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: ingredient.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount:
              MediaQuery.of(context).size.shortestSide > 600 ? 5 : 3,
          childAspectRatio: 3 / 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
        ),
        itemBuilder: (_, index) {
          final item = ingredient[index];
          return Container(
            padding: EdgeInsets.symmetric(horizontal: 1.w),
            decoration: BoxDecoration(
              color: (colors.toList()..shuffle()).first,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(item.ingredientName ?? '',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: gBlackColor,
                        fontFamily: kFontBold,
                        fontSize: 10.dp)),
                SizedBox(height: 0.5.h),
                Text('${item.qty} ${item.unit}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: gHintTextColor,
                        fontFamily: kFontBook,
                        fontSize: 10.dp)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget buildHowToMakeIt(String howToPrepare) {
    if (!isValidText(howToPrepare)) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Divider(color: kLineColor.withOpacity(0.3)),
        SizedBox(height: 2.h),
        sectionTitle("Instructions"),
        profileTile("", howToPrepare),
      ],
    );
  }

  Widget buildVariations(List<Variation>? variation) {
    if (variation == null || variation.isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Divider(color: kLineColor.withOpacity(0.3), height: 2.h),
        sectionTitle("Variations"),
        SizedBox(height: 2.h),
        ...variation
            .map((e) => profileTile(
                e.variationTitle ?? '', e.variationDescription ?? ''))
            .toList(),
      ],
    );
  }

  Widget buildHowToStore(String howToStore) {
    if (!isValidText(howToStore)) return const SizedBox();
    final hasBulletPoints = howToStore.contains("*");

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Divider(color: kLineColor.withOpacity(0.3), height: 2.h),
        sectionTitle("How to Store"),
        if (!hasBulletPoints)
          profileTile("", howToStore)
        else
          ...howToStore.split('*').map((e) {
            final parts = e.split(":");
            final title = parts.length > 1 ? parts[0] : "";
            final subtitle =
                parts.length > 1 ? parts.sublist(1).join(":") : parts[0];
            return profileTile(title, subtitle);
          }).toList(),
      ],
    );
  }

  Widget buildFAQ(List<Faq>? faq) {
    if (faq == null || faq.isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Divider(color: kLineColor.withOpacity(0.3), height: 2.h),
        sectionTitle("FAQ"),
        ...faq
            .map((e) => profileTile(e.faqQuestion ?? '', e.faqAnswer ?? ''))
            .toList(),
      ],
    );
  }
}

// class _MealPlanRecipeDetailsState extends State<MealPlanRecipeDetails>
//     with SingleTickerProviderStateMixin {
//   TabController? _tabController;
//   MealSlot? meals;
//   ChildMealPlanDetailsModel1? mealPlanRecipes;
//
//   @override
//   void initState() {
//     _tabController = TabController(length: 5, vsync: this);
//     super.initState();
//     meals = widget.meal;
//     print("Recipe Details : ${widget.mealPlanRecipe?.itemImage}");
//     mealPlanRecipes = widget.mealPlanRecipe;
//
//     print("itemImage");
//     print(mealPlanRecipes?.itemImage);
//   }
//
//   @override
//   void dispose() {
//     _tabController?.dispose();
//     super.dispose();
//   }
//
//   List colors = [
//     newDashboardGreenButtonColor.withOpacity(0.3),
//     kNumberCircleRed.withOpacity(0.3),
//     kNumberCirclePurple.withOpacity(0.3),
//   ];
//
//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: MediaQuery.of(context).size.shortestSide > 600
//           ? WebRecipeScreen(
//               meal: widget.meal,
//               mealPlanRecipe: widget.mealPlanRecipe,
//               isFromProgram: widget.isFromProgram,
//             )
//           : Scaffold(
//               backgroundColor: gWhiteColor,
//               body: widget.isFromProgram
//                   ? buildScreen(
//                       itemPhoto: mealPlanRecipes?.itemImage ?? '',
//                       itemName: mealPlanRecipes?.name ?? '',
//                       itemCookingTime:
//                           "${mealPlanRecipes?.cookingTime == 'null' ? '' : mealPlanRecipes?.cookingTime}",
//                       ingredient: mealPlanRecipes!.ingredient,
//                       howToPrepare: mealPlanRecipes?.howToPrepare,
//                       variation: mealPlanRecipes?.variation,
//                       howToStore: mealPlanRecipes?.howToStore,
//                       faq: mealPlanRecipes?.faq,
//                     )
//                   : buildScreen(
//                       itemPhoto: meals?.itemPhoto ?? '',
//                       itemName: meals?.name ?? '',
//                       itemCookingTime:
//                           "${meals?.cookingTime == 'null' ? '' : meals?.cookingTime}",
//                       ingredient: meals!.ingredient,
//                       howToPrepare: meals?.howToPrepare,
//                       variation: meals?.variation,
//                       howToStore: meals?.howToStore,
//                       faq: meals?.faq,
//                     ),
//               // widget.isFromProgram
//               //     ? Column(
//               //         children: [
//               //           SizedBox(
//               //             height: 50.h,
//               //             width: double.maxFinite,
//               //             child: Stack(
//               //               fit: StackFit.expand,
//               //               children: [
//               //                 // Positioned(
//               //                 //   top: 0,
//               //                 //   left: 0,
//               //                 //   right: 0,
//               //                 //   child: Container(
//               //                 //     height: 33.h,
//               //                 //     width: 100.w,
//               //                 //     decoration: BoxDecoration(
//               //                 //       image: (mealPlanRecipes?.itemImage != null &&
//               //                 //           mealPlanRecipes?.itemImage != "")
//               //                 //           ? DecorationImage(
//               //                 //           image: CachedNetworkImageProvider(
//               //                 //             mealPlanRecipes?.itemImage ?? '',
//               //                 //           ),
//               //                 //           fit: BoxFit.cover)
//               //                 //           : const DecorationImage(
//               //                 //           image: AssetImage(
//               //                 //             "assets/images/meal_placeholder.png",
//               //                 //           ),
//               //                 //           fit: BoxFit.fill),
//               //                 //       borderRadius: const BorderRadius.only(
//               //                 //         bottomLeft: Radius.circular(20),
//               //                 //         bottomRight: Radius.circular(20),
//               //                 //       ),
//               //                 //     ),
//               //                 //     child: Stack(
//               //                 //       children: [
//               //                 //         Positioned(
//               //                 //           top: 0.h,
//               //                 //           left: 0.w,
//               //                 //           child: buildAppBar(
//               //                 //                 () {
//               //                 //               Navigator.pop(context);
//               //                 //             },
//               //                 //           ),
//               //                 //         ),
//               //                 //         // Positioned(
//               //                 //         //   right: 5.w,
//               //                 //         //   bottom: 5.h,
//               //                 //         //   child: GestureDetector(
//               //                 //         //     onTap: () {},
//               //                 //         //     child: Icon(
//               //                 //         //       Icons.smart_display,
//               //                 //         //       color: gWhiteColor,
//               //                 //         //       size: 4.h,
//               //                 //         //     ),
//               //                 //         //   ),
//               //                 //         // ),
//               //                 //       ],
//               //                 //     ),
//               //                 //   ),
//               //                 // ),
//               //                 Positioned(
//               //                   top: 0,
//               //                   left: 0,
//               //                   right: 0,
//               //                   child: ClipRRect(
//               //                     borderRadius: const BorderRadius.only(
//               //                       bottomLeft: Radius.circular(20),
//               //                       bottomRight: Radius.circular(20),
//               //                     ),
//               //                     child: ImageNetwork(
//               //                       image: mealPlanRecipes?.itemImage ?? '',
//               //                       height: 30.h,
//               //                       // height: MediaQuery.of(context).size.shortestSide < 600 ? 33.h : 50.h,
//               //                       width: 100.w,
//               //                       duration: 1500,
//               //                       // curve: Curves.,
//               //                       onPointer: true,
//               //                       debugPrint: false,
//               //                       fullScreen: false,
//               //                       fitAndroidIos: BoxFit.cover,
//               //                       fitWeb: BoxFitWeb.contain,
//               //                       // borderRadius: BorderRadius.circular(70),
//               //                       onLoading: const CircularProgressIndicator(
//               //                         color: Colors.indigoAccent,
//               //                       ),
//               //                       onError: const Image(
//               //                         image: AssetImage(
//               //                           "assets/images/meal_placeholder.png",
//               //                         ),
//               //                       ),
//               //                       onTap: () {
//               //                         debugPrint("©gabriel_patrick_souza");
//               //                       },
//               //                     ),
//               //                   ),
//               //                   // Container(
//               //                   //   height: 33.h,
//               //                   //   decoration: BoxDecoration(
//               //                   //     image: (meals?.itemPhoto != null)
//               //                   //         ? DecorationImage(
//               //                   //             image: CachedNetworkImageProvider(
//               //                   //               meals?.itemPhoto ?? '',
//               //                   //             ),
//               //                   //             fit: BoxFit.fill)
//               //                   //         : const DecorationImage(
//               //                   //             image: AssetImage(
//               //                   //               "assets/images/meal_placeholder.png",
//               //                   //             ),
//               //                   //             fit: BoxFit.fill),
//               //                   //     borderRadius: const BorderRadius.only(
//               //                   //       bottomLeft: Radius.circular(20),
//               //                   //       bottomRight: Radius.circular(20),
//               //                   //     ),
//               //                   //   ),
//               //                   //   child: Stack(
//               //                   //     children: [
//               //                   //       Positioned(
//               //                   //         top: 0.h,
//               //                   //         left: 0.w,
//               //                   //         child: buildAppBar(
//               //                   //           () {
//               //                   //             Navigator.pop(context);
//               //                   //           },
//               //                   //         ),
//               //                   //       ),
//               //                   //       // Positioned(
//               //                   //       //   right: 5.w,
//               //                   //       //   bottom: 5.h,
//               //                   //       //   child: GestureDetector(
//               //                   //       //     onTap: () {},
//               //                   //       //     child: Icon(
//               //                   //       //       Icons.smart_display,
//               //                   //       //       color: gWhiteColor,
//               //                   //       //       size: 4.h,
//               //                   //       //     ),
//               //                   //       //   ),
//               //                   //       // ),
//               //                   //     ],
//               //                   //   ),
//               //                   // ),
//               //                 ),
//               //                 Positioned(
//               //                   top: 25.h,
//               //                   left: 5.w,
//               //                   right: 5.w,
//               //                   child: Container(
//               //                     padding: EdgeInsets.symmetric(
//               //                         horizontal: 3.w, vertical: 1.5.h),
//               //                     // margin: EdgeInsets.symmetric(horizontal: 15.w),
//               //                     decoration: BoxDecoration(
//               //                       color: gWhiteColor,
//               //                       boxShadow: [
//               //                         BoxShadow(
//               //                           color: kLineColor.withOpacity(0.5),
//               //                           offset: const Offset(2, 5),
//               //                           blurRadius: 5,
//               //                         )
//               //                       ],
//               //                       borderRadius: BorderRadius.circular(10),
//               //                     ),
//               //                     child: Column(
//               //                       mainAxisAlignment: MainAxisAlignment.center,
//               //                       crossAxisAlignment: CrossAxisAlignment.center,
//               //                       children: [
//               //                         Text(
//               //                           mealPlanRecipes?.name ?? '',
//               //                           style: TextStyle(
//               //                             color: gBlackColor,
//               //                             fontFamily: kFontBold,
//               //                             fontSize: 15.dp,
//               //                           ),
//               //                         ),
//               //                         SizedBox(height: 1.5.h),
//               //                         Row(
//               //                           mainAxisAlignment: MainAxisAlignment.center,
//               //                           crossAxisAlignment: CrossAxisAlignment.center,
//               //                           children: [
//               //                             Text(
//               //                               "Cooking Time ",
//               //                               style: TextStyle(
//               //                                 color: gHintTextColor,
//               //                                 height: 1.3,
//               //                                 fontFamily: kFontBook,
//               //                                 fontSize: 14.dp,
//               //                               ),
//               //                             ),
//               //                             Icon(
//               //                               Icons.timer_outlined,
//               //                               color: gHintTextColor,
//               //                               size: 2.h,
//               //                             ),
//               //                             SizedBox(width: 1.w),
//               //                             Text(
//               //                               " - ${mealPlanRecipes?.cookingTime == 'null' ? '' : mealPlanRecipes?.cookingTime}",
//               //                               style: TextStyle(
//               //                                 color: gHintTextColor,
//               //                                 height: 1.3,
//               //                                 fontFamily: kFontMedium,
//               //                                 fontSize: 14.dp,
//               //                               ),
//               //                             ),
//               //                           ],
//               //                         ),
//               //                       ],
//               //                     ),
//               //                   ),
//               //                 ),
//               //                 format == "mp4"
//               //                     ? Positioned(
//               //                         top: 3.h,
//               //                         right: 3.w,
//               //                         child: GestureDetector(
//               //                           onTap: () {
//               //                             print("/// Recipe Details ///");
//               //                             Get.to(
//               //                               () => MealPlanPortraitVideo(
//               //                                 videoUrl:
//               //                                     mealPlanRecipes?.recipeVideoUrl ??
//               //                                         '',
//               //                                 heading: mealPlanRecipes
//               //                                                 ?.mealTypeName ==
//               //                                             "null" ||
//               //                                         mealPlanRecipes?.mealTypeName ==
//               //                                             ""
//               //                                     ? mealPlanRecipes?.name ?? ''
//               //                                     : mealPlanRecipes?.mealTypeName ??
//               //                                         '',
//               //                               ),
//               //                             );
//               //                           },
//               //                           child: Container(
//               //                             padding: EdgeInsets.symmetric(
//               //                                 horizontal: 3.w, vertical: 1.5.h),
//               //                             decoration: BoxDecoration(
//               //                               color: gWhiteColor,
//               //                               boxShadow: [
//               //                                 BoxShadow(
//               //                                   color: kLineColor.withOpacity(0.5),
//               //                                   offset: const Offset(2, 5),
//               //                                   blurRadius: 5,
//               //                                 )
//               //                               ],
//               //                               borderRadius: BorderRadius.circular(10),
//               //                             ),
//               //                             child: Row(
//               //                               children: [
//               //                                 Icon(
//               //                                   Icons.play_arrow,
//               //                                   size: 2.5.h,
//               //                                   color: gPrimaryColor,
//               //                                 ),
//               //                                 SizedBox(width: 1.5.w),
//               //                                 Text(
//               //                                   "Recipe",
//               //                                   style: TextStyle(
//               //                                     color: gBlackColor,
//               //                                     fontFamily: kFontBold,
//               //                                     fontSize: 9.dp,
//               //                                   ),
//               //                                 ),
//               //                               ],
//               //                             ),
//               //                           ),
//               //                         ),
//               //                       )
//               //                     : const SizedBox(),
//               //                 Positioned(
//               //                   top: 1.5.h,
//               //                   left: 3.w,
//               //                   child: buildAppBar(() {
//               //                     Navigator.pop(context);
//               //                   }),
//               //                 ),
//               //               ],
//               //             ),
//               //           ),
//               //           Expanded(
//               //             child: Padding(
//               //               padding: EdgeInsets.symmetric(horizontal: 5.w),
//               //               child: Column(
//               //                 crossAxisAlignment: CrossAxisAlignment.start,
//               //                 children: [
//               //                   Text(
//               //                     "Ingredients",
//               //                     style: TextStyle(
//               //                       color: gBlackColor,
//               //                       fontFamily: kFontBold,
//               //                       fontSize: 11.dp,
//               //                     ),
//               //                   ),
//               //                   SizedBox(height: 1.h),
//               //                   buildIngredients(mealPlanRecipes!.ingredient),
//               //                   TabBar(
//               //                       controller: _tabController,
//               //                       labelColor: eUser().userFieldLabelColor,
//               //                       unselectedLabelColor: eUser().userTextFieldColor,
//               //                       // padding: EdgeInsets.symmetric(horizontal: 3.w),
//               //                       isScrollable: true,
//               //                       indicatorColor: gsecondaryColor,
//               //                       labelStyle: TextStyle(
//               //                           fontFamily: kFontMedium,
//               //                           color: gPrimaryColor,
//               //                           fontSize: 15.dp),
//               //                       unselectedLabelStyle: TextStyle(
//               //                           fontFamily: kFontBook,
//               //                           color: gHintTextColor,
//               //                           fontSize: 13.dp),
//               //                       labelPadding: EdgeInsets.only(
//               //                           right: 10.w,
//               //                           left: 2.w,
//               //                           top: 1.h,
//               //                           bottom: 1.h),
//               //                       // indicatorPadding: EdgeInsets.only(right: 7.w),
//               //                       tabs: const [
//               //                         Text('How to make it'),
//               //                         Text('Variations'),
//               //                         Text('How to Store'),
//               //                         Text('FAQ'),
//               //                       ]),
//               //                   Expanded(
//               //                     child: TabBarView(
//               //                       controller: _tabController,
//               //                       children: [
//               //                         buildHowToMakeIt(
//               //                             "${mealPlanRecipes?.howToPrepare}"),
//               //                         buildVariations(mealPlanRecipes?.variation),
//               //                         buildHowToStore(
//               //                             "${mealPlanRecipes?.howToStore}"),
//               //                         buildFAQ(mealPlanRecipes?.faq),
//               //                       ],
//               //                     ),
//               //                   ),
//               //                 ],
//               //               ),
//               //             ),
//               //           ),
//               //         ],
//               //       )
//               //     : Column(
//               //         children: [
//               //           Container(
//               //             height: 35.h,
//               //             // width: double.maxFinite,
//               //             // decoration: const BoxDecoration(
//               //             //   color: profileBackGroundColor,
//               //             //   borderRadius: BorderRadius.only(
//               //             //     bottomLeft: Radius.circular(20),
//               //             //     bottomRight: Radius.circular(20),
//               //             //   ),
//               //             // ),
//               //             child: Stack(
//               //               fit: StackFit.expand,
//               //               children: [
//               //                 Positioned(
//               //                   top: 0, // 30% from the top
//               //                   left: 0,
//               //                   right: 0,
//               //                   child: Container(
//               //                     height: screenHeight * 0.35, // Remaining 70% height
//               //                     decoration: BoxDecoration(
//               //                       color: gsecondaryColor.withOpacity(0.3),
//               //                       borderRadius: const BorderRadius.only(
//               //                         bottomLeft: Radius.circular(20),
//               //                         bottomRight: Radius.circular(20),
//               //                       ),
//               //                       image: const DecorationImage(
//               //                         image: AssetImage(
//               //                             'assets/images/meal_placeholder.png'), // Your background image path
//               //                         fit: BoxFit.cover,
//               //                       ),
//               //                     ),
//               //                   ),
//               //                 ),
//               //                 Container(
//               //                   height: 5.h,
//               //                   width: double.maxFinite,
//               //                   decoration: BoxDecoration(
//               //                     color: gsecondaryColor.withOpacity(0.3),
//               //                     borderRadius: const BorderRadius.only(
//               //                       bottomLeft: Radius.circular(20),
//               //                       bottomRight: Radius.circular(20),
//               //                     ),
//               //                     image: DecorationImage(
//               //                       image: NetworkImage(
//               //                         meals?.itemPhoto ?? '',
//               //                       ),
//               //                     ),
//               //                   ),
//               //                   // child: ImageNetwork(
//               //                   //   image: meals?.itemPhoto ?? '',
//               //                   //   height: 5.h,
//               //                   //   // height: MediaQuery.of(context).size.shortestSide < 600 ? 33.h : 50.h,
//               //                   //   width: double.maxFinite,
//               //                   //   duration: 1500,
//               //                   //   // curve: Curves.,
//               //                   //   onPointer: true,
//               //                   //   debugPrint: false,
//               //                   //   fullScreen: false,
//               //                   //   fitAndroidIos: BoxFit.cover,
//               //                   //   fitWeb: BoxFitWeb.fill,
//               //                   //   // borderRadius: BorderRadius.circular(70),
//               //                   //   onLoading: const CircularProgressIndicator(
//               //                   //     color: Colors.indigoAccent,
//               //                   //   ),
//               //                   //   onError: const Image(
//               //                   //     image: AssetImage(
//               //                   //       "assets/images/meal_placeholder.png",
//               //                   //     ),
//               //                   //   ),
//               //                   //   onTap: () {
//               //                   //     debugPrint("©gabriel_patrick_souza");
//               //                   //   },
//               //                   // ),
//               //                 ),
//               //                 Positioned(
//               //                   top: 25.h,
//               //                   left: 20.w,
//               //                   right: 20.w,
//               //                   child: Container(
//               //                     padding: EdgeInsets.symmetric(
//               //                         horizontal: 3.w, vertical: 1.h),
//               //                     decoration: BoxDecoration(
//               //                       color: gWhiteColor,
//               //                       boxShadow: [
//               //                         BoxShadow(
//               //                           color: kLineColor.withOpacity(0.5),
//               //                           offset: const Offset(2, 5),
//               //                           blurRadius: 5,
//               //                         )
//               //                       ],
//               //                       borderRadius: BorderRadius.circular(10),
//               //                     ),
//               //                     child: Column(
//               //                       mainAxisAlignment: MainAxisAlignment.center,
//               //                       crossAxisAlignment: CrossAxisAlignment.center,
//               //                       children: [
//               //                         Text(
//               //                           meals?.name ?? '',
//               //                           style: TextStyle(
//               //                             color: gBlackColor,
//               //                             fontFamily: kFontBold,
//               //                             fontSize: 15.dp,
//               //                           ),
//               //                         ),
//               //                         SizedBox(height: 1.5.h),
//               //                         Row(
//               //                           mainAxisAlignment: MainAxisAlignment.center,
//               //                           crossAxisAlignment: CrossAxisAlignment.center,
//               //                           children: [
//               //                             Text(
//               //                               "Cooking Time ",
//               //                               style: TextStyle(
//               //                                 color: gHintTextColor,
//               //                                 height: 1.3,
//               //                                 fontFamily: kFontBook,
//               //                                 fontSize: 14.dp,
//               //                               ),
//               //                             ),
//               //                             Icon(
//               //                               Icons.timer_outlined,
//               //                               color: gHintTextColor,
//               //                               size: 2.5.h,
//               //                             ),
//               //                             SizedBox(width: 0.5.w),
//               //                             Text(
//               //                               " -  ${meals?.cookingTime ?? ''}",
//               //                               style: TextStyle(
//               //                                 color: gHintTextColor,
//               //                                 height: 1.3,
//               //                                 fontFamily: kFontBook,
//               //                                 fontSize: 14.dp,
//               //                               ),
//               //                             ),
//               //                           ],
//               //                         ),
//               //                       ],
//               //                     ),
//               //                   ),
//               //                 ),
//               //                 format == "mp4"
//               //                     ? Positioned(
//               //                         top: 3.h,
//               //                         right: 3.w,
//               //                         child: GestureDetector(
//               //                           onTap: () {
//               //                             print("/// Recipe Details ///");
//               //                             Get.to(
//               //                               () => MealPlanPortraitVideo(
//               //                                 videoUrl: meals?.recipeVideoUrl ?? '',
//               //                                 heading:
//               //                                     meals?.mealTypeName == "null" ||
//               //                                             meals?.mealTypeName == ""
//               //                                         ? meals?.name ?? ''
//               //                                         : meals?.mealTypeName ?? '',
//               //                               ),
//               //                             );
//               //                           },
//               //                           child: Container(
//               //                             padding: EdgeInsets.symmetric(
//               //                                 horizontal: 3.w, vertical: 1.5.h),
//               //                             decoration: BoxDecoration(
//               //                               color: gWhiteColor,
//               //                               boxShadow: [
//               //                                 BoxShadow(
//               //                                   color: kLineColor.withOpacity(0.5),
//               //                                   offset: const Offset(2, 5),
//               //                                   blurRadius: 5,
//               //                                 )
//               //                               ],
//               //                               borderRadius: BorderRadius.circular(10),
//               //                             ),
//               //                             child: Row(
//               //                               children: [
//               //                                 Icon(
//               //                                   Icons.play_arrow,
//               //                                   size: 2.5.h,
//               //                                   color: gPrimaryColor,
//               //                                 ),
//               //                                 SizedBox(width: 1.5.w),
//               //                                 Text(
//               //                                   "Recipe",
//               //                                   style: TextStyle(
//               //                                     color: gBlackColor,
//               //                                     fontFamily: kFontBold,
//               //                                     fontSize: 9.dp,
//               //                                   ),
//               //                                 ),
//               //                               ],
//               //                             ),
//               //                           ),
//               //                         ),
//               //                       )
//               //                     : const SizedBox(),
//               //                 Positioned(
//               //                   top: 1.5.h,
//               //                   left: 3.w,
//               //                   child: buildAppBar(() {
//               //                     Navigator.pop(context);
//               //                   }),
//               //                 ),
//               //               ],
//               //             ),
//               //           ),
//               //           Expanded(
//               //             child: Padding(
//               //               padding: EdgeInsets.symmetric(horizontal: 5.w),
//               //               child: Column(
//               //                 crossAxisAlignment: CrossAxisAlignment.start,
//               //                 children: [
//               //                   Text(
//               //                     "Ingredients",
//               //                     style: TextStyle(
//               //                       color: gBlackColor,
//               //                       fontFamily: kFontBold,
//               //                       fontSize: 15.dp,
//               //                     ),
//               //                   ),
//               //                   SizedBox(height: 1.h),
//               //                   buildIngredient(meals?.ingredient),
//               //                   TabBar(
//               //                       controller: _tabController,
//               //                       labelColor: eUser().userFieldLabelColor,
//               //                       tabAlignment: TabAlignment.start,
//               //                       unselectedLabelColor: eUser().userTextFieldColor,
//               //                       // padding: EdgeInsets.symmetric(horizontal: 3.w),
//               //                       isScrollable: true,
//               //                       indicatorColor: gsecondaryColor,
//               //                       labelStyle: TextStyle(
//               //                           fontFamily: kFontMedium,
//               //                           color: gPrimaryColor,
//               //                           fontSize: 15.dp),
//               //                       unselectedLabelStyle: TextStyle(
//               //                           fontFamily: kFontBook,
//               //                           color: gHintTextColor,
//               //                           fontSize: 13.dp),
//               //                       labelPadding: EdgeInsets.only(
//               //                           right: 10.w,
//               //                           left: 2.w,
//               //                           top: 1.h,
//               //                           bottom: 1.h),
//               //                       // indicatorPadding: EdgeInsets.only(right: 7.w),
//               //                       tabs: const [
//               //                         Text('How to make it'),
//               //                         Text('Variations'),
//               //                         Text('How to Store'),
//               //                         Text('FAQ'),
//               //                       ]),
//               //                   Expanded(
//               //                     child: TabBarView(
//               //                       controller: _tabController,
//               //                       children: [
//               //                         buildHowToMakeIt("${meals?.howToPrepare}"),
//               //                         buildVariations(meals?.variation),
//               //                         buildHowToStore("${meals?.howToStore}"),
//               //                         buildFAQ(meals?.faq),
//               //                       ],
//               //                     ),
//               //                   ),
//               //                 ],
//               //               ),
//               //             ),
//               //           ),
//               //         ],
//               //       ),
//             ),
//     );
//   }
//
//   buildScreen({
//     String? itemPhoto,
//     String? itemName,
//     String? itemCookingTime,
//     List<Ingredient>? ingredient,
//     String? howToPrepare,
//     List<Variation>? variation,
//     String? howToStore,
//     List<Faq>? faq,
//   }) {
//     double screenHeight = MediaQuery.of(context).size.height;
//
//     print("Thumbnail : $itemPhoto");
//     return Stack(
//       children: [
//         Positioned(
//           top: 0,
//           left: 0,
//           right: 0,
//           child: Container(
//             height: screenHeight * 0.35,
//             decoration: BoxDecoration(
//               color: gsecondaryColor.withOpacity(0.05),
//               borderRadius: const BorderRadius.only(
//                 bottomLeft: Radius.circular(30),
//                 bottomRight: Radius.circular(30),
//               ),
//             ),
//             child: Center(
//               child: ImageNetwork(
//                 image: itemPhoto ?? '',
//                 height: 200,
//                 width: 180,
//                 // height: screenHeight * 0.35,
//                 // width: double.maxFinite,
//                 duration: 1500,
//                 onPointer: true,
//                 debugPrint: false,
//                 // fullScreen: false,
//                 borderRadius: const BorderRadius.only(
//                   bottomLeft: Radius.circular(30),
//                   bottomRight: Radius.circular(30),
//                 ),
//                 fitAndroidIos: BoxFit.cover,
//                 fitWeb: BoxFitWeb.contain,
//                 onLoading: const CircularProgressIndicator(
//                   color: Colors.indigoAccent,
//                 ),
//                 onError: const Image(
//                   image: AssetImage(
//                     "assets/images/meal_placeholder.png",
//                   ),
//                   fit: BoxFit.contain,
//                 ),
//                 onTap: () {
//                   debugPrint("©gabriel_patrick_souza");
//                 },
//               ),
//             ),
//           ),
//         ),
//         Positioned(
//           top: 1.5.h,
//           left: 1.5.w,
//           child: buildAppBar(() {
//             Navigator.pop(context);
//           }),
//         ),
//         Positioned(
//           top: 30.h,
//           left: 0.w,
//           right: 0.w,
//           child: Padding(
//             padding: EdgeInsets.symmetric(horizontal: 3.w),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Center(
//                   child: IntrinsicWidth(
//                     child: Container(
//                       padding:
//                           EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
//                       decoration: BoxDecoration(
//                         color: gWhiteColor,
//                         boxShadow: [
//                           BoxShadow(
//                             color: kLineColor.withOpacity(0.5),
//                             offset: const Offset(2, 5),
//                             blurRadius: 5,
//                           )
//                         ],
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         crossAxisAlignment: CrossAxisAlignment.center,
//                         children: [
//                           Text(
//                             itemName ?? '',
//                             style: TextStyle(
//                               color: gBlackColor,
//                               fontFamily: kFontBold,
//                               fontSize: 15.dp,
//                             ),
//                           ),
//                           SizedBox(height: 1.5.h),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             crossAxisAlignment: CrossAxisAlignment.center,
//                             children: [
//                               Text(
//                                 "Cooking Time ",
//                                 style: TextStyle(
//                                   color: gHintTextColor,
//                                   height: 1.3,
//                                   fontFamily: kFontBook,
//                                   fontSize: 14.dp,
//                                 ),
//                               ),
//                               Icon(
//                                 Icons.timer_outlined,
//                                 color: gHintTextColor,
//                                 size: 2.5.h,
//                               ),
//                               SizedBox(width: 0.5.w),
//                               Text(
//                                 " -  ${itemCookingTime ?? ''}",
//                                 style: TextStyle(
//                                   color: gHintTextColor,
//                                   height: 1.3,
//                                   fontFamily: kFontBook,
//                                   fontSize: 14.dp,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: 2.h),
//                 TabBar(
//                   controller: _tabController,
//                   labelColor: eUser().userFieldLabelColor,
//                   unselectedLabelColor: eUser().userTextFieldColor,
//                   tabAlignment: TabAlignment.start,
//                   // padding: EdgeInsets.symmetric(horizontal: 3.w),
//                   isScrollable: true,
//                   indicatorColor: gsecondaryColor,
//                   labelStyle: TextStyle(
//                       fontFamily: kFontMedium,
//                       color: gPrimaryColor,
//                       fontSize: 15.dp),
//                   unselectedLabelStyle: TextStyle(
//                       fontFamily: kFontBook,
//                       color: gHintTextColor,
//                       fontSize: 13.dp),
//                   labelPadding: EdgeInsets.only(
//                       right: 10.w, left: 2.w, top: 1.h, bottom: 1.h),
//                   // indicatorPadding: EdgeInsets.only(right: 7.w),
//                   tabs: const [
//                     Text('Ingredients'),
//                     Text('How to make it'),
//                     Text('Variations'),
//                     Text('How to Store'),
//                     Text('FAQ'),
//                   ],
//                 ),
//                 SizedBox(
//                   height: 50.h,
//                   child: TabBarView(
//                     controller: _tabController,
//                     physics: const BouncingScrollPhysics(),
//                     children: [
//                       buildIngredient(ingredient),
//                       buildHowToMakeIt(howToPrepare ?? ''),
//                       buildVariations(variation),
//                       buildHowToStore(howToStore ?? ''),
//                       buildFAQ(faq),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   buildIngredient(List<Ingredient>? ingredient) {
//     return Container(
//       padding: const EdgeInsets.all(10),
//       child: GridView.builder(
//         scrollDirection: Axis.vertical,
//         gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//           crossAxisCount: MediaQuery.of(context).size.shortestSide > 600
//               ? 5
//               : 3, // Two rows
//           childAspectRatio: 2, // Adjust height/width ratio
//           mainAxisSpacing: 10,
//           crossAxisSpacing: 10,
//           mainAxisExtent: 15.h,
//         ),
//         physics: const ScrollPhysics(), // Disable internal scrolling
//         shrinkWrap: true, // Let parent handle size
//         itemCount: ingredient?.length, // Number of items in the list
//         itemBuilder: (context, index) {
//           return Container(
//             width: double.maxFinite,
//             padding: EdgeInsets.symmetric(horizontal: 1.w),
//             decoration: BoxDecoration(
//               color: ((colors.toList()..shuffle()).first),
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 Text(
//                   ingredient?[index].ingredientName ?? '',
//                   //   ingredientColor[index].title,
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     color: gBlackColor,
//                     fontFamily: kFontBold,
//                     fontSize: 10.dp,
//                   ),
//                 ),
//                 SizedBox(height: 0.5.h),
//                 Text(
//                   '${ingredient?[index].qty} ${ingredient?[index].unit}',
//                   // ingredientColor[index].subTitle,
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     color: gHintTextColor,
//                     // height: 1,
//                     fontFamily: kFontBook,
//                     fontSize: 10.dp,
//                   ),
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   profileTile(String title, String subTitle, {bool isMultiline = false}) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 1.h),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         // mainAxisSize: MainAxisSize.min,
//         children: [
//           Visibility(
//             visible: title.isNotEmpty,
//             child: title == "Nil" || title == "null"
//                 ? const Text("")
//                 : Text(
//                     title,
//                     style: TextStyle(
//                       color: gBlackColor,
//                       fontFamily: kFontBold,
//                       fontSize: 15.dp,
//                     ),
//                   ),
//           ),
//           SizedBox(height: 1.h),
//           title == "Nil" || title == "null"
//               ? const Text("")
//               : (!isMultiline)
//                   ? Text(
//                       subTitle,
//                       style: TextStyle(
//                         color: gHintTextColor,
//                         height: 1.3,
//                         fontFamily: kFontBook,
//                         fontSize: 13.dp,
//                       ),
//                     )
//                   : Text(
//                       subTitle.replaceAll('*', '\n'),
//                       style: TextStyle(
//                         color: gHintTextColor,
//                         height: 1.3,
//                         fontFamily: kFontBook,
//                         fontSize: 13.dp,
//                       ),
//                     ),
//         ],
//       ),
//     );
//   }
//
//   buildIngredients(List<Ingredient>? ingredient) {
//     return SizedBox(
//       height: 12.h,
//       child: ListView.builder(
//         shrinkWrap: true,
//         scrollDirection: Axis.horizontal,
//         physics: const ScrollPhysics(),
//         itemCount: ingredient?.length ?? 0,
//         itemBuilder: (context, index) {
//           return Padding(
//             padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 0.h),
//             child: Container(
//               height: 8.h,
//               width:
//                   MediaQuery.of(context).size.shortestSide < 600 ? 100.w : 30.w,
//               padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 0.h),
//               decoration: BoxDecoration(
//                 color: ((colors.toList()..shuffle()).first),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: Center(
//                 child: Column(
//                   children: [
//                     Text(
//                       ingredient?[index].ingredientName ?? '',
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         color: gBlackColor,
//                         fontFamily: kFontMedium,
//                         fontSize: 13.dp,
//                       ),
//                     ),
//                     SizedBox(height: 0.5.h),
//                     Text(
//                       '${ingredient?[index].qty} ${ingredient?[index].unit}',
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         color: gHintTextColor,
//                         fontFamily: kFontBook,
//                         fontSize: 11.dp,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   buildHowToMakeIt(String howToPrepare) {
//     return SingleChildScrollView(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             height: 1,
//             color: kLineColor.withOpacity(0.3),
//             width: double.maxFinite,
//           ),
//           SizedBox(height: 2.h),
//           howToPrepare != "null"
//               ? profileTile("Instruction", howToPrepare)
//               : const SizedBox(),
//
//           // profileTile("Instruction:",
//           //     '1. In a pot, bring the water to a boil.\n2. Add barley mix and salt to the pot and stir to continue.\n3. Reduce the heat to low, cover the pot with a lid, and simmer for 5 to 10 minutes, or until the porridge is well cooked.\n4. Once cooked, remove the pot from the heat.\n5. Serve the barley porridge hot and enjoy!'),
//           //
//         ],
//       ),
//     );
//   }
//
//   buildVariations(List<Variation>? variation) {
//     return SingleChildScrollView(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             height: 1,
//             color: kLineColor.withOpacity(0.3),
//             width: double.maxFinite,
//           ),
//           SizedBox(height: 2.h),
//           if (variation != null)
//             ...variation
//                 .map(
//                   (e) => profileTile(
//                       e.variationTitle ?? '', e.variationDescription ?? ''),
//                 )
//                 .toList()
//         ],
//       ),
//     );
//   }
//
//   buildHowToStore(String howToStore) {
//     return SingleChildScrollView(
//       child: howToStore != "null"
//           ? Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Container(
//                   height: 1,
//                   color: kLineColor.withOpacity(0.3),
//                   width: double.maxFinite,
//                 ),
//                 SizedBox(height: 2.h),
//
//                 if (!howToStore.contains("*"))
//                   profileTile("", howToStore)
//                 else
//                   ...howToStore.split('*').map((e) {
//                     print(e);
//                     return profileTile(e.split(":").first, e.split(":").last);
//                   }).toList(),
//
//                 // profileTile("How to store and carry?",
//                 //     "1. Use a glass container: If you need to carry the porridge with you, consider using a glass container instead of plastic. Glass is non-toxic and won't leach any harmful chemicals into the food, which can potentially disrupt gut health."),
//                 //
//               ],
//             )
//           : const SizedBox(),
//     );
//   }
//
//   buildFAQ(List<Faq>? faq) {
//     return SingleChildScrollView(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             height: 1,
//             color: kLineColor.withOpacity(0.3),
//             width: double.maxFinite,
//           ),
//           SizedBox(height: 2.h),
//           if (faq != null)
//             ...faq
//                 .map(
//                   (e) => profileTile(e.faqQuestion ?? '', e.faqAnswer ?? ''),
//                 )
//                 .toList()
//         ],
//       ),
//     );
//   }
// }
