import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/constants.dart';
import 'package:provider/provider.dart';
import '../../../controllers/providers/meal_plan_providers.dart';
import '../../../model/combined_meal_model/detox_nourish_model/detox_healing_common_model/child_meal_plan_details_model1.dart';
import '../../../model/combined_meal_model/detox_nourish_model/detox_healing_common_model/detox_healing_model.dart';
import '../../../model/combined_meal_model/meal_slot_model.dart';
import '../../../model/combined_meal_model/new_detox_model.dart';
import '../../../model/combined_meal_model/new_healing_model.dart';
import '../../../model/combined_meal_model/new_nourish_model.dart';
import '../../../model/combined_meal_model/new_prep_model.dart';
import '../../../widgets/widgets.dart';
import 'meal_card_item.dart';

class PresentTimeMeal extends StatefulWidget {
  const PresentTimeMeal({Key? key}) : super(key: key);

  @override
  State<PresentTimeMeal> createState() => _PresentTimeMealState();
}

class _PresentTimeMealState extends State<PresentTimeMeal>
    with TickerProviderStateMixin {
  TabController? _mainTabController;
  List<String> mainTabs = [];
  Map<String, SubItems> slotMap = {}; // main tab: SubItems
  bool _isLoading = true;
  int? currentDay, totalDays;
  String phaseTitle = "";
  bool useSubTabs = false;
  int current = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<MealPlanProvider>(context, listen: false);
      await provider.fetchMealPlan(context);
      initializeData();
    });
  }

  void initializeData() {
    final provider = Provider.of<MealPlanProvider>(context, listen: false);
    final phase = _getCurrentPhase(provider);
    if (phase == null) {
      setState(() => _isLoading = false);
      return;
    }

    Map<String, SubItems?> localSlots = {};

    if (phase is NewPrepModel) {
      final details = phase.childPrepModel?.details;
      currentDay = phase.childPrepModel?.currentDay;
      phaseTitle = "Prep Phase";
      totalDays = phase.totalDays;
      useSubTabs = true;
      if (details != null) {
        localSlots = details;
      }
    } else if (phase is NewDetoxModel) {
      phaseTitle = "Detox Phase";
      totalDays = phase.totalDays;
      currentDay = int.parse("${phase.value?.currentDay}");
      useSubTabs = false;
      localSlots = extractPhaseSlots(phase.value?.details, currentDay);
    } else if (phase is NewHealingModel) {
      phaseTitle = "Healing Phase";
      totalDays = phase.totalDays;
      currentDay = int.parse("${phase.value?.currentDay}");
      useSubTabs = false;
      localSlots = extractPhaseSlots(phase.value?.details, currentDay);
    } else if (phase is NewNourishModel) {
      final details = phase.value?.data;
      totalDays = phase.totalDays;
      currentDay = int.parse("${phase.value?.currentDay}");
      phaseTitle = "Nourish Phase";
      useSubTabs = true;
      if (details != null) {
        localSlots = details;
      }
    }

    final sorted = _sortTimeLabels(localSlots.keys.toList());
    final current = TimeOfDay.now();
    final nearby = _getNearestTwo(sorted, current);
    mainTabs = nearby;

    for (var slot in nearby) {
      final subItem = localSlots[slot];
      if (subItem != null) {
        slotMap[slot] = subItem;
      }
    }

    if (mainTabs.isNotEmpty) {
      _mainTabController = TabController(length: mainTabs.length, vsync: this);
    }
    setState(() => _isLoading = false);
  }

  Map<String, SubItems> extractPhaseSlots(
      Map<String, DetoxHealingModel>? details, int? currentDay) {
    final result = <String, SubItems>{};
    if (details == null || currentDay == null) return result;

    final dayKey = currentDay.toString();
    final data = details[dayKey]?.data;
    if (data == null) return result;

    for (var entry in data.entries) {
      result[entry.key] = SubItems(
        subItems: {"Main": entry.value.map((e) => e.toMealSlot()).toList()},
      );
    }

    return result;
  }

  dynamic _getCurrentPhase(MealPlanProvider provider) {
    if (provider.prep?.childPrepModel?.isPrepCompleted == "1") {
      return provider.prep;
    }
    if (provider.detox?.value?.isDetoxCompleted == "0") {
      return provider.detox;
    }
    if (provider.healing?.value?.isHealingCompleted == "0") {
      return provider.healing;
    }
    if (provider.nourish?.value?.isNourishCompleted == "0") {
      return provider.nourish;
    }
    return null;
  }

  List<String> _sortTimeLabels(List<String> labels) {
    labels.sort((a, b) => _getHour(a).compareTo(_getHour(b)));
    return labels;
  }

  int _getHour(String label) {
    if (label.toLowerCase().contains('during sleep')) return 0;
    final match =
        RegExp(r'(\d{1,2})(:?[0-9]{0,2})?\s*(am|pm)', caseSensitive: false)
            .firstMatch(label);
    if (match != null) {
      int hour = int.parse(match.group(1)!);
      final period = match.group(3)!.toLowerCase();
      if (period == 'pm' && hour != 12) hour += 12;
      if (period == 'am' && hour == 12) hour = 0;
      return hour;
    }
    return 0;
  }

  List<String> _getNearestTwo(List<String> sorted, TimeOfDay now) {
    final nowHour = now.hour;
    String? prev;
    String? curr;

    for (var slot in sorted) {
      final h = _getHour(slot);
      if (h >= nowHour) {
        curr = slot;
        break;
      }
      prev = slot;
    }

    if (curr == null && sorted.isNotEmpty) curr = sorted.first;
    if (prev == null && sorted.length > 1) prev = sorted[1];

    return [if (prev != null) prev, if (curr != null && curr != prev) curr];
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Center(child: buildCircularIndicator()),
      );
    }

    if (_mainTabController == null || mainTabs.isEmpty) {
      return const Scaffold(
        body: Center(child: Text("No meal slots found")),
      );
    }

    return Scaffold(
      backgroundColor: gWhiteColor,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 1.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w),
              child: buildAppBar(
                    () => Navigator.pop(context),
                showChild: true,
                showLogo: false,
                child: Text(
                  phaseTitle,
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontFamily: kFontMedium,
                    color: gBlackColor,
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 1.h),
              child: RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontFamily: kFontBook,
                    color: gBlackColor,
                  ),
                  children: [
                    const TextSpan(text: "Current Day: ",),
                    TextSpan(
                      text: "$currentDay/$totalDays",
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontFamily: kFontMedium,
                        color: gBlackColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              height: 5.h,
              padding: EdgeInsets.symmetric(vertical: 1.h),
              child: TabBar(
                controller: _mainTabController,
                tabAlignment: TabAlignment.start,
                dividerColor: Colors.transparent,
                isScrollable: true,
                indicatorColor: Colors.transparent,
                labelColor: gsecondaryColor,
                unselectedLabelColor: gGreyColor,
                labelStyle: TextStyle(
                  fontSize: 15.sp,
                  fontFamily: kFontMedium,
                ),
                unselectedLabelStyle: TextStyle(
                  fontSize: 15.sp,
                  fontFamily: kFontBook,
                ),
                padding: EdgeInsets.zero,
                indicatorPadding: EdgeInsets.zero,
                // labelPadding: EdgeInsets.symmetric(horizontal: 8), // tighten spacing
                tabs: mainTabs.map((e) => Tab(text: e)).toList(),
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _mainTabController,
                children: mainTabs.map((slotKey) {
                  final subMap = slotMap[slotKey]?.subItems ?? {};

                  if (!useSubTabs) {
                    final flatMeals = subMap.values.expand((e) => e).toList();
                    return flatMeals.isEmpty
                        ? const Center(child: Text("No meals found"))
                        : getTapPhase(flatMeals);
                    // ListView.builder(
                    //         itemCount: flatMeals.length,
                    //         padding: EdgeInsets.all(3.w),
                    //         itemBuilder: (context, index) {
                    //           final meal = flatMeals[index];
                    //           return Card(
                    //             margin: EdgeInsets.only(bottom: 2.h),
                    //             child: ListTile(
                    //               leading: meal.itemPhoto != null
                    //                   ? Image.network(meal.itemPhoto!,
                    //                       width: 50)
                    //                   : const Icon(Icons.fastfood),
                    //               title: Text(meal.name ?? 'No name'),
                    //               subtitle: Text(meal.subtitle ?? ''),
                    //               trailing: Text(meal.cookingTime ?? ''),
                    //             ),
                    //           );
                    //         },
                    //       );
                  }

                  final subTabs = subMap.keys.toList();
                  return DefaultTabController(
                    length: subTabs.length,
                    child: Column(
                      children: [
                        Container(height:3.h,
                          margin: EdgeInsets.only(left: 3.w),
                          child: TabBar(
                            dividerColor: Colors.transparent,
                            tabAlignment: TabAlignment.start,
                            isScrollable: true,
                            indicatorColor: Colors.transparent,
                            labelColor: gBlackColor,
                            unselectedLabelColor: gGreyColor,
                            labelStyle: TextStyle(
                              fontSize: 13.sp,
                              fontFamily: kFontMedium,
                            ),
                            unselectedLabelStyle: TextStyle(
                              fontSize: 13.sp,
                              fontFamily: kFontBook,
                            ),padding: EdgeInsets.zero,
                            indicatorPadding: EdgeInsets.zero,
                            tabs: subTabs.map((e) => Tab(text: e)).toList(),
                          ),
                        ),
                        Expanded(
                          child: TabBarView(
                            children: subTabs.map((subKey) {
                              final meals = subMap[subKey] ?? [];
                              return meals.isEmpty
                                  ? const Center(child: Text("No meals found"))
                                  : getTapPhase(meals);
                              // ListView.builder(
                              //         itemCount: meals.length,
                              //         padding: EdgeInsets.all(3.w),
                              //         itemBuilder: (context, index) {
                              //           final meal = meals[index];
                              //           return Card(
                              //             margin: EdgeInsets.only(bottom: 2.h),
                              //             child: ListTile(
                              //               leading: meal.itemPhoto != null
                              //                   ? Image.network(meal.itemPhoto!,
                              //                       width: 50)
                              //                   : const Icon(Icons.fastfood),
                              //               title: Text(meal.name ?? 'No name'),
                              //               subtitle: Text(meal.subtitle ?? ''),
                              //               trailing:
                              //                   Text(meal.cookingTime ?? ''),
                              //             ),
                              //           );
                              //         },
                              //       );
                            }).toList(),
                          ),
                        )
                      ],
                    ),
                  );
                }).toList(),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget getTapPhase(List<MealSlot> meal) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 2.h),
            child: CarouselSlider.builder(
              itemCount: meal.length,
              options: CarouselOptions(
                height: 40.h,
                viewportFraction: 0.7,
                enlargeCenterPage: true,
                onPageChanged: (index, reason) => setState(() => current = index),
              ),
              itemBuilder: (context, index, _) {
                return MealCardItem(
                    item: meal[index], isActive: index == current);
              },
            ),
          ),
          SizedBox(height: 2.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(meal.length, (index) {
              final isActive = index == current;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: EdgeInsets.symmetric(horizontal: 1.w),
                width: isActive ? 12 : 8,
                height: isActive ? 12 : 8,
                decoration: BoxDecoration(
                  color:
                  const Color(0xFFFF784F).withOpacity(isActive ? 1.0 : 0.3),
                  shape: BoxShape.circle,
                ),
              );
            }),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 3.w).copyWith(top: 4.h),
            child: Text(
              "All",
              style: TextStyle(
                fontSize: 18.dp,
                fontFamily: kFontMedium,
                color: gBlackColor,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w).copyWith(top: 2.h),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: meal.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8.w,
                mainAxisSpacing: 4.h,
                mainAxisExtent: 40.h, // adjust if needed
              ),
              itemBuilder: (context, index) {
                return MealCardItem(
                  item: meal[index],
                  isActive: true,
                  avatarRadius: 65,
                  bottomHeight: 5.h,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

}

extension ToMealSlot on ChildMealPlanDetailsModel1 {
  MealSlot toMealSlot() {
    return MealSlot(
      itemId: itemId,
      name: name,
      subtitle: subTitle,
      mealTypeName: mealTypeName,
      itemPhoto: itemImage,
      benefits: benefits,
      recipeVideoUrl: recipeVideoUrl,
      cookingTime: cookingTime,
      howToStore: howToStore,
      howToPrepare: howToPrepare,
      ingredient: ingredient,
      variation: variation,
      faq: faq,
    );
  }
}

