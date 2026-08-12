import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controllers/providers/meal_plan_providers.dart';
import '../../../model/combined_meal_model/detox_nourish_model/detox_healing_common_model/child_meal_plan_details_model1.dart';
import '../../../model/combined_meal_model/detox_nourish_model/detox_healing_common_model/detox_healing_model.dart';
import '../../../model/combined_meal_model/meal_plan_tracker_modl/send_meal_plan_tracker_model.dart';
import '../../../model/combined_meal_model/new_detox_model.dart';
import '../../../screens/combined_meal_plan/day_tracker.dart';
import '../../../screens/combined_meal_plan/meal_plan_portrait_video.dart';
import '../../../screens/combined_meal_plan/widgets/important_note_button.dart';
import '../../../screens/combined_meal_plan/widgets/thumbnail_widget.dart';
import '../../../screens/prepratory plan/new/meal_plan_recipe_details.dart';
import '../../../utils/app_config.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/button_widget.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/pdf_view.dart';

class DetoxTab extends StatefulWidget {
  final NewDetoxModel? detoxModel;

  const DetoxTab({Key? key, this.detoxModel}) : super(key: key);

  @override
  State<DetoxTab> createState() => _DetoxTabState();
}

class _DetoxTabState extends State<DetoxTab> {
  @override
  void initState() {
    super.initState();
    initializeDetoxData();
  }

  String selectedDayKey = "1";

  DetoxHealingModel? selectedDetoxData;

  Map<String, List<ChildMealPlanDetailsModel1>> mealPlanData1 = {};

  void initializeDetoxData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final details = widget.detoxModel?.value?.details;

      if (details != null && details.isNotEmpty) {
        setState(() {
          selectedDayKey = details.keys.first;

          selectedDetoxData = details[selectedDayKey];

          mealPlanData1 = selectedDetoxData?.data ?? {};
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final provider = context.watch<MealPlanProvider>();

    final details = widget.detoxModel?.value?.details ?? {};

    return Center(
      child: SizedBox(
        width: responsive.isDesktop
            ? MediaQuery.of(context).size.width * 0.5
            : double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.only(top: 2.h, left: 2.w),
              height: 6.h,
              child: ListView.builder(
                itemCount: details.keys.length,
                scrollDirection: Axis.horizontal,
                itemBuilder: (BuildContext context, int index) {
                  return dayItems(index, provider, responsive);
                },
              ),
            ),
            Expanded(child: mainView(provider, responsive)),
          ],
        ),
      ),
    );
  }

  Widget dayItems(
      int index, MealPlanProvider provider, ResponsiveHelper responsive) {
    final details = widget.detoxModel?.value?.details ?? {};

    String dayKey = details.keys.elementAt(index);

    final currentDay = widget.detoxModel?.value?.currentDay?.toString();

    final dayData = details[dayKey];

    bool isSelected = selectedDayKey == dayKey;

    bool isCurrentDay = currentDay == dayKey;

    /// 🔥 Both Completed
    bool isCompleted = dayData?.isTrackerSubmitted?.toString() == "1" &&
        dayData?.isDayCompleted?.toString() == "1";

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedDayKey = dayKey;

          selectedDetoxData = details[dayKey];

          mealPlanData1 = selectedDetoxData?.data ?? {};
        });
      },
      child: Opacity(
        opacity: 1.0,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(
              width: 1,
              color: MealPlanConstants().dayBorderColor,
            ),
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(15),
              bottomLeft: Radius.circular(15),
            ),
            color: isSelected
                ? kNumberCircleAmber
                : isCompleted
                    ? newDashboardGreenButtonColor
                    : isCurrentDay
                        ? MealPlanConstants().dayBgPresentdayColor
                        : MealPlanConstants().dayBgNormalColor,
          ),
          margin: EdgeInsets.symmetric(
            vertical: 0.h,
            horizontal: 1.w,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: 2.w,
            vertical: 0.h,
          ),
          child: Center(
            child: Text(
              'DAY $dayKey',
              style: TextStyle(
                fontSize: isCurrentDay ? fontSize13 : fontSize11,
                fontFamily: isCurrentDay ? fontMedium : fontBook,
                color: isSelected || isCurrentDay || isCompleted
                    ? gWhiteColor
                    : gBlackColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  mainView(MealPlanProvider provider, ResponsiveHelper responsive) {
    final currentDay = provider.detox?.value?.currentDay?.toString() ?? "0";

    final trackerSubmitted =
        selectedDetoxData?.isTrackerSubmitted?.toString() == "1";

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 3.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 1.h),

          /// 🔥 Meal Note
          (provider.detox?.mealNote == "null" ||
                  provider.detox?.mealNote == null ||
                  provider.detox?.mealNote == "")
              ? const SizedBox()
              : ImportantNoteButton(
                  title: "Detox", note: provider.detox?.mealNote ?? ''),

          SizedBox(height: 1.h),

          /// 🔥 Heading
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  (currentDay == "0" || currentDay == "null")
                      ? "Detox Plan"
                      : "Day $selectedDayKey Detox Plan",
                  style: TextStyle(
                    fontFamily: eUser().mainHeadingFont,
                    color: eUser().mainHeadingColor,
                    fontSize: eUser().mainHeadingFontSize,
                  ),
                ),
              ),

              /// 🔥 Submitted
              if (trackerSubmitted)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: gPrimaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.done_outlined,
                          color: gWhiteColor,
                          size: 2.h,
                        ),
                      ),
                    ),
                    SizedBox(width: 0.5.w),
                    Text(
                      "Day $selectedDayKey Submitted",
                      style: TextStyle(
                        fontFamily: eUser().mainHeadingFont,
                        color: gTextColor,
                        fontSize: eUser().mainHeadingFontSize,
                      ),
                    ),
                  ],
                ),

              /// 🔥 Tracker Button
              if ((currentDay != "0" && currentDay != "null") &&
                  (selectedDayKey == currentDay) &&
                  (!trackerSubmitted))
                ButtonWidget(
                  text: "Tracker",
                  onPressed: () {
                    NavigationHelper.push(
                      context,
                      MealTrackerScreen(
                        phases: "2",
                        proceedProgramDayModel: SubmitMealPlanTrackerModel(
                          day: selectedDayKey,
                          mealPlanType: "1",
                        ),
                        trackerVideoLink: provider.trackVideoUrl,
                      ),
                    );
                  },
                  isLoading: false,
                  radius: 8,
                ),
            ],
          ),

          /// 🔥 Tomorrow Text
          if (currentDay == "0" || currentDay == "null")
            Text(
              'Your Detox will start from tomorrow',
              style: TextStyle(
                fontFamily: kFontMedium,
                color: eUser().mainHeadingColor,
                fontSize: 12.dp,
              ),
            ),

          SizedBox(height: 1.h),

          /// 🔥 Meals
          Expanded(
              child:
                  SingleChildScrollView(child: Column(children: groupList()))),
        ],
      ),
    );
  }

  List<Widget> groupList() {
    List<Widget> data = [];

    mealPlanData1.forEach((dayTime, meals) {
      data.add(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🔥 Time Heading
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 8,
              ),
              child: Text(
                dayTime,
                style: TextStyle(
                  height: 1.5,
                  color: MealPlanConstants().mealNameTextColor,
                  fontSize: 15.dp,
                  fontFamily: MealPlanConstants().mealNameFont,
                ),
              ),
            ),

            /// 🔥 Meal Items
            ...meals.map(
              (meal) => mealItem(meal),
            ),
          ],
        ),
      );
    });

    return data;
  }

  Widget mealItem(ChildMealPlanDetailsModel1 e) {
    final videoFormat = (e.recipeVideoUrl ?? "").split(".").last.toLowerCase();

    final thumbnail = (e.flavours != null && e.flavours!.isNotEmpty)
        ? e.flavours!.first.thumbnail ?? e.itemImage
        : e.itemImage;

    final mealTitle = (e.flavours != null && e.flavours!.isNotEmpty)
        ? (e.flavours!.first.finalMealName ?? '')
        : ((e.mealTypeName == "null" || e.mealTypeName?.isEmpty == true)
            ? (e.name ?? '')
            : (e.mealTypeName ?? ''));

    return Column(
      children: [
        Container(
          height: 140,
          padding: const EdgeInsets.symmetric(
            horizontal: 6,
            vertical: 2,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// 🔥 Thumbnail
              ThumbnailWidget(
                mealName: e.mealTypeName,
                thumbnail: thumbnail,
                type: e.type,
                func: () {
                  if ((e.type ?? "").toLowerCase() == "item") {
                    if (e.howToPrepare == null ||
                        e.howToPrepare.toString().isEmpty) {
                      AppConfig().showSnackbar(
                        context,
                        "No Recipe Found",
                        isError: true,
                        bottomPadding: 10,
                      );

                      return;
                    }

                    if (videoFormat == "mp4" || videoFormat == "mp3") {
                      NavigationHelper.push(
                        context,
                        MealPlanPortraitVideo(
                          videoUrl: e.recipeVideoUrl ?? '',
                          heading: mealTitle,
                          videoType: mealTitle,
                        ),
                      );
                    } else {
                      NavigationHelper.push(
                        context,
                        MealPlanRecipeDetails(
                          mealPlanRecipe: e,
                          isFromProgram: true,
                        ),
                      );
                    }
                  } else {
                    if ((e.url ?? "").split(".").last.toLowerCase() == "pdf") {
                      NavigationHelper.push(
                        context,
                        ReportsPdfViewScreen(
                          pdfUrl: e.url ?? '',
                          title: e.name ?? '',
                          videoType: "${e.name}_pdf",
                        ),
                      );
                    } else {
                      showVideo(e);
                    }
                  }
                },
              ),

              SizedBox(width: 1.5.w),

              /// 🔥 Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Subtitle
                    if (e.subTitle != null && e.subTitle!.isNotEmpty)
                      Text(
                        e.subTitle ?? "",
                        style: TextStyle(
                          fontSize: MealPlanConstants().mustHaveFontSize,
                          fontFamily: MealPlanConstants().mustHaveFont,
                          color: MealPlanConstants().mustHaveTextColor,
                        ),
                      ),

                    /// Meal Name
                    Text(
                      mealTitle,
                      style: TextStyle(
                        fontSize: MealPlanConstants().mealNameFontSize,
                        fontFamily: MealPlanConstants().mealNameFont,
                        color: gHintTextColor,
                      ),
                    ),

                    SizedBox(height: 1.5.h),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(),
      ],
    );
  }

  showVideo(
    ChildMealPlanDetailsModel1 e,
  ) async {
    final url = e.url ?? "";

    final format = url.split('.').last.toLowerCase();

    print("url format : $format");

    /// 🔥 Video / Audio
    if (format == "mp4" || format == "mp3") {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (ctx) => MealPlanPortraitVideo(
            videoUrl: url,
            heading: e.name ?? '',
            videoType: e.name ?? '',
          ),
        ),
      );
    }

    /// 🔥 PDF
    else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ReportsPdfViewScreen(
            pdfUrl: url,
            title: e.name ?? '',
            videoType: "${e.name}_pdf",
          ),
        ),
      );
    }
  }
}
