import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/controllers/providers/meal_plan_providers.dart';
import 'package:gwc_customer_web/new_screens/meal_plan/detox_tab/detox_tab.dart';
import 'package:gwc_customer_web/new_screens/meal_plan/healing_tab/healing_tab.dart';
import 'package:gwc_customer_web/new_screens/meal_plan/nourish_tab/nourish_tab.dart';
import 'package:gwc_customer_web/new_screens/meal_plan/prep_tab/prep_tab.dart';
import 'package:gwc_customer_web/screens/dashboard_screen.dart';
import 'package:gwc_customer_web/utils/navigation_helper.dart';
import 'package:provider/provider.dart';

import '../../screens/home_remedies/home_remedies_screen.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/constants.dart';

class MealPlan extends StatefulWidget {
  const MealPlan({Key? key}) : super(key: key);

  @override
  State<MealPlan> createState() => _MealPlanState();
}

class _MealPlanState extends State<MealPlan> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<MealPlanProvider>().fetchMealPlan(context);
    });
  }

  int selectedPhase = 1;
  int selectedDay = 1;

  final phases = ["Preparatory", "Detox", "Healing", "Nourish"];

  final days = [
    "Day 1",
    "Day 2",
    "Day 3",
    "Day 4",
  ];

  final List<ScheduleModel> happeningNow = [
    ScheduleModel(
      title: "Barley Herb Spice Drink",
      image: "https://picsum.photos/500/300?1",
      category: "Nourishment",
      isProduct: true,
    ),
    ScheduleModel(
      title: "Amla Shot",
      image: "https://picsum.photos/500/300?2",
      category: "Nourishment",
    ),
    ScheduleModel(
      title: "Morning Yoga",
      image: "https://picsum.photos/500/300?3",
      category: "Activity",
    ),
  ];

  final List<TimeSlotModel> otherSchedule = [
    TimeSlotModel(
      time: "6:00 AM - 8:00 AM",
      completed: true,
      items: [
        ScheduleModel(
          title: "Yoga for Lax Les",
          image: "https://picsum.photos/400/200?5",
          category: "Activity",
          finished: true,
        ),
        ScheduleModel(
          title: "Yoga for Hiatal Hernia",
          image: "https://picsum.photos/400/200?6",
          category: "Activity",
          finished: true,
        ),
      ],
    ),
    TimeSlotModel(
      time: "8:00 AM - 9:00 AM",
      completed: false,
      items: [
        ScheduleModel(
          title: "Nutrition",
          image: "https://picsum.photos/400/200?7",
          category: "Nourishment",
        ),
        ScheduleModel(
          title: "Drink",
          image: "https://picsum.photos/400/200?8",
          category: "Nourishment",
        ),
      ],
    )
  ];

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final provider = context.watch<MealPlanProvider>();
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: gBgColor,
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(16.h),
          child: Container(
            decoration: BoxDecoration(
              color: gWhiteColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.h),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            NavigationHelper.push(
                                context, const DashboardScreen(index: 0));
                          },
                          child: Icon(
                            Icons.arrow_back_ios,
                            color: gMainColor,
                            size: 3.h,
                          ),
                        ),
                        SizedBox(
                          height: 6.h,
                          child: const Image(
                              image: AssetImage(
                                  "assets/images/Gut welness logo.png")),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: Icon(
                            Icons.help_outline_rounded,
                            color: tabBarHintColor,
                            size: 3.h,
                          ),
                          onPressed: () {
                            NavigationHelper.push(
                                context, const HomeRemediesScreen());
                          },
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 1.h),

                  /// TAB SECTION BELOW APPBAR

                  Center(
                    child: Container(
                      width: 45.w,
                      height: 6.h,
                      decoration: BoxDecoration(
                        color: gBgColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: List.generate(
                          phases.length,
                          (index) {
                            bool selected = selectedPhase == index;

                            return Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedPhase = index;
                                  });
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  margin: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? gWhiteColor
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: selected
                                        ? [
                                            const BoxShadow(
                                              color: borderColor,
                                              blurRadius: 6,
                                            ),
                                          ]
                                        : [],
                                  ),
                                  child: Center(
                                    child: Text(
                                      phases[index],
                                      style: TextStyle(
                                        fontSize:
                                            selected ? fontSize13 : fontSize11,
                                        fontFamily:
                                            selected ? fontMedium : fontBook,
                                        color: selected
                                            ? gsecondaryColor
                                            : gHintTextColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 1.h),
                ],
              ),
            ),
          ),
        ),
        body: buildPhaseScreen(),
      ),
    );
  }

  Widget buildPhaseScreen() {
    switch (selectedPhase) {
      case 0:
        return const PrepTab();

      case 1:
        return const DetoxTab();

      case 2:
        return const HealingTab();

      case 3:
        return const NourishTab();

      default:
        return const SizedBox();
    }
  }

  Widget buildHeader() {
    return Container(
      padding: EdgeInsets.all(20),
      color: Colors.white,
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.arrow_back),
              SizedBox(width: 15),
              CircleAvatar(
                backgroundColor: Colors.red,
                child: Text("G"),
              ),
              SizedBox(width: 10),
              Text(
                "Gut Wellness",
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                ),
              ),
              Spacer(),
              Icon(Icons.help_outline)
            ],
          ),
          SizedBox(height: 25),
          Container(
            width: 600,
            height: 52,
            decoration: BoxDecoration(
              color: Color(0xffECEFF5),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: List.generate(
                phases.length,
                (index) {
                  bool selected = selectedPhase == index;

                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedPhase = index;
                        });
                      },
                      child: AnimatedContainer(
                        duration: Duration(milliseconds: 250),
                        margin: EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: selected ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: selected
                              ? [
                                  BoxShadow(
                                    blurRadius: 10,
                                    color: Colors.black12,
                                  )
                                ]
                              : [],
                        ),
                        child: Center(
                          child: Text(
                            phases[index],
                            style: TextStyle(
                              color: selected ? Colors.red : Color(0xff5E7191),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget buildDaySection() {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 60,
      ),
      child: Row(
        children: [
          Wrap(
            spacing: 10,
            children: List.generate(
              days.length,
              (index) {
                bool selected = selectedDay == index;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedDay = index;
                    });
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? Color(0xff08132F) : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          blurRadius: 8,
                          color: Colors.black12,
                        )
                      ],
                    ),
                    child: Text(
                      days[index],
                      style: TextStyle(
                        color: selected ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Spacer(),
          actionButton(
            "Tracker",
            Color(0xff071633),
          ),
          SizedBox(width: 20),
          actionButton(
            "Important Note",
            Colors.red,
          )
        ],
      ),
    );
  }

  Widget actionButton(
    String text,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget buildHappeningNow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 40),
        Text(
          "• HAPPENING NOW",
          style: TextStyle(
            color: Colors.red,
            letterSpacing: 2,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 30),
        Row(
          children: happeningNow
              .map(
                (e) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: 25,
                    ),
                    child: ScheduleCard(
                      data: e,
                    ),
                  ),
                ),
              )
              .toList(),
        )
      ],
    );
  }

  Widget buildOtherSchedule() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 50),
        Text(
          "OTHER SCHEDULE",
          style: TextStyle(
            letterSpacing: 3,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 30),
        ...otherSchedule.map(
          (e) => Column(
            children: [
              Row(
                children: [
                  Icon(Icons.schedule),
                  SizedBox(width: 10),
                  Text(e.time),
                  Spacer(),
                  if (e.completed)
                    Text(
                      "✓ COMPLETED",
                    )
                ],
              ),
              SizedBox(height: 25),
              Wrap(
                spacing: 25,
                runSpacing: 25,
                children: e.items
                    .map(
                      (item) => SizedBox(
                        width: 250,
                        child: ScheduleCard(
                          data: item,
                        ),
                      ),
                    )
                    .toList(),
              ),
              SizedBox(height: 40)
            ],
          ),
        )
      ],
    );
  }
}

class ScheduleCard extends StatelessWidget {
  final ScheduleModel data;

  const ScheduleCard({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: Colors.red.shade100,
        ),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              children: [
                Image.network(
                  data.image,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                if (data.finished)
                  Positioned.fill(
                    child: Container(
                      color: Colors.white70,
                      child: Center(
                        child: CircleAvatar(
                          child: Icon(Icons.check),
                        ),
                      ),
                    ),
                  )
              ],
            ),
          ),
          SizedBox(height: 15),
          Text(
            data.title,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
          ),
          SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              data.finished ? "FINISHED" : "ACTIVE NOW",
              style: TextStyle(
                color: Colors.blueGrey,
                fontWeight: FontWeight.w600,
              ),
            ),
          )
        ],
      ),
    );
  }
}

class ScheduleModel {
  String title;
  String image;
  String category;

  bool isProduct;
  bool finished;

  ScheduleModel({
    required this.title,
    required this.image,
    required this.category,
    this.isProduct = false,
    this.finished = false,
  });
}

class TimeSlotModel {
  String time;

  bool completed;

  List<ScheduleModel> items;

  TimeSlotModel({
    required this.time,
    required this.completed,
    required this.items,
  });
}
