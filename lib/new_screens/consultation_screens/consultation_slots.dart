import 'package:easy_date_timeline/easy_date_timeline.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/loading_indicator.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../model/shift_slots_model/unique_slots_model.dart';
import '../../../utils/app_config.dart';
import 'package:intl/intl.dart';

import '../../../utils/responsive_helper.dart';
import '../../../widgets/button_widget.dart';
import '../../../widgets/constants.dart';
import '../../controllers/providers/consultation_provider.dart';
import '../../widgets/common_dialog.dart';

class ConsultationSlots extends StatefulWidget {
  final bool isReschedule;
  const ConsultationSlots({this.isReschedule = false, Key? key})
      : super(key: key);

  @override
  State<ConsultationSlots> createState() => _ConsultationSlotsState();
}

class _ConsultationSlotsState extends State<ConsultationSlots>
    with TickerProviderStateMixin {
  /// this is for slot selection
  String isSelected = "";

  /// we r showing the start date from next day
  DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
  String selectedTimeSlotFullName = "";
  String selectedSlotsDoctorId = "";
  final SharedPreferences _pref = AppConfig().preferences!;

  late AnimationController pageController;
  late AnimationController staggerController;

  late Animation<double> fadeAnimation;
  late Animation<Offset> slideAnimation;

  @override
  void initState() {
    super.initState();

    pageController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));

    staggerController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));

    fadeAnimation =
        CurvedAnimation(parent: pageController, curve: Curves.easeOut);

    slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
      CurvedAnimation(parent: pageController, curve: Curves.easeOutCubic),
    );

    pageController.forward();
    staggerController.forward();

    Future.microtask(() {
      context.read<ConsultationProvider>().fetchConsultationSlots(
          context, DateFormat('yyyy-MM-dd').format(selectedDate));
    });
  }

  @override
  void dispose() {
    pageController.dispose();
    staggerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final provider = context.watch<ConsultationProvider>();

    final filteredSlots = provider.newConsultationSlotList.where((slot) {
      return slot.languages!
          .split(",")
          .map((e) => e.trim())
          .contains(provider.selectedLanguage);
    }).toList();

    return FadeTransition(
      opacity: fadeAnimation,
      child: SlideTransition(
        position: slideAnimation,
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 3.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 2.h),
                Text(
                  "Choose Your Preferred Day",
                  style: TextStyle(
                    fontFamily: fontBold,
                    color: eUser().mainHeadingColor,
                    fontSize: fontSize16,
                  ),
                ),
                buildNewChooseDay(provider),
                (provider.isLoading(ConsultationType.consultationSlots))
                    ? Center(
                        child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 10.h),
                            child: const LoadingIndicator()))
                    : provider.newConsultationSlotList.isEmpty

                        // API no slots
                        ? Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 3.h),
                              child: Text(
                                "No slots available for selected day",
                                style: TextStyle(
                                  fontFamily: kFontMedium,
                                  color: gHintTextColor,
                                  fontSize: 13.dp,
                                ),
                              ),
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: 2.h),
                              Text(
                                "Choose Language",
                                style: TextStyle(
                                  fontFamily: kFontBold,
                                  color: eUser().mainHeadingColor,
                                  fontSize: 15.dp,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              buildNewChooseLanguage(responsive, provider),
                              SizedBox(height: 2.h),
                              Text(
                                "Choose Your Preferred Time",
                                style: TextStyle(
                                    fontFamily: kFontBold,
                                    color: eUser().mainHeadingColor,
                                    fontSize: 15.dp),
                              ),
                              SizedBox(height: 2.h),
                              SizedBox(
                                width: double.infinity,
                                child: filteredSlots.isEmpty
                                    ? Center(
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                            vertical: 3.h,
                                          ),
                                          child: Text(
                                            "No slots available for ${provider.selectedLanguage}",
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontFamily: kFontMedium,
                                              color: gHintTextColor,
                                              fontSize: 13.dp,
                                            ),
                                          ),
                                        ),
                                      )
                                    : Wrap(
                                        alignment: WrapAlignment.center,
                                        runSpacing: 20,
                                        spacing: 20,
                                        children: [
                                          ...filteredSlots
                                              .map((e) =>
                                                  buildNewConsultationChooseTime(
                                                      e, provider))
                                              .toList()
                                        ],
                                      ),
                              ),
                              SizedBox(height: 3.h),
                              if (isSelected.isNotEmpty)
                                TweenAnimationBuilder<double>(
                                  duration: const Duration(milliseconds: 450),
                                  tween: Tween(begin: 40, end: 0),
                                  curve: Curves.easeOutCubic,
                                  builder: (context, value, child) {
                                    return Transform.translate(
                                      offset: Offset(0, value),
                                      child: Opacity(
                                        opacity:
                                            (1 - (value / 40)).clamp(0.0, 1.0),
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: Center(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 2.h,
                                      ),
                                      child: AnimatedScale(
                                        duration: const Duration(
                                          milliseconds: 250,
                                        ),
                                        scale: 1,
                                        child: ButtonWidget(
                                          onPressed: () async {
                                            String? appointmentId;

                                            if (widget.isReschedule) {
                                              appointmentId = _pref.getString(
                                                AppConfig.appointmentId,
                                              );
                                            }

                                            Map<String, dynamic> param = {
                                              'booking_date': DateFormat(
                                                'yyyy-MM-dd',
                                              ).format(
                                                selectedDate,
                                              ),
                                              'slot': selectedTimeSlotFullName,
                                              'doctor_id':
                                                  selectedSlotsDoctorId,
                                              'language':
                                                  provider.selectedLanguage,
                                            };

                                            if (appointmentId != null) {
                                              param.putIfAbsent(
                                                'appointment_id',
                                                () => appointmentId,
                                              );
                                            }

                                            await provider.bookSlot(
                                              context,
                                              payload: param,
                                            );
                                          },
                                          text: 'BOOK',
                                          isLoading: provider.isLoading(
                                            ConsultationType.book,
                                          ),
                                          radius: 8,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  int hoveredLanguage = -1;
  int hoveredSlot = -1;
  int hoveredDay = -1;

  Widget buildNewChooseDay(ConsultationProvider provider) {
    return MouseRegion(
      onEnter: (_) {
        setState(() {
          hoveredDay = 1;
        });
      },
      onExit: (_) {
        setState(() {
          hoveredDay = -1;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: EdgeInsets.only(
          top: hoveredDay == 1 ? .2.h : .6.h,
          bottom: hoveredDay == 1 ? .6.h : .2.h,
        ),
        child: TweenAnimationBuilder<double>(
          duration: const Duration(milliseconds: 500),
          tween: Tween(begin: 0, end: 1),
          curve: Curves.easeOut,
          builder: (context, value, child) {
            return Transform.translate(
              offset: Offset(0, 20 * (1 - value)),
              child: Opacity(
                opacity: value.clamp(0.0, 1.0),
                child: Transform.scale(
                  scale: 0.96 + (0.04 * value),
                  child: child,
                ),
              ),
            );
          },
          child: Padding(
            padding: EdgeInsets.only(top: 1.h, bottom: 2.h),
            child: EasyInfiniteDateTimeLine(
              locale: "en_IN",
              firstDate: DateTime.now().add(
                const Duration(days: 1),
              ),
              focusDate: selectedDate,
              lastDate: DateTime(2100, 12, 31),
              onDateChange: (date) async {
                setState(() {
                  selectedDate = date;
                  isSelected = "";
                  selectedTimeSlotFullName = "";
                  selectedSlotsDoctorId = "";
                });

                await provider.fetchConsultationSlots(
                  context,
                  DateFormat('yyyy-MM-dd').format(selectedDate),
                );
              },
              dayProps: EasyDayProps(
                height: 13.h,
                dayStructure: DayStructure.dayStrDayNum,
                inactiveDayStyle: DayStyle(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.grey.shade300,
                    ),
                  ),
                  dayNumStyle: TextStyle(
                    fontSize: 13.dp,
                    fontFamily: kFontBold,
                    color: gBlackColor,
                  ),
                  dayStrStyle: TextStyle(
                    fontSize: 10.dp,
                    fontFamily: kFontMedium,
                    color: gTextColor,
                  ),
                ),
                activeDayStyle: DayStyle(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        gsecondaryColor,
                        gsecondaryColor.withOpacity(.8),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  dayNumStyle: TextStyle(
                    color: Colors.white,
                    fontSize: 13.dp,
                    fontFamily: kFontBold,
                  ),
                  dayStrStyle: TextStyle(
                    color: Colors.white,
                    fontSize: 10.dp,
                    fontFamily: kFontMedium,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildNewChooseLanguage(
    ResponsiveHelper responsive,
    ConsultationProvider provider,
  ) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: provider.availableLanguages.asMap().entries.map((entry) {
          final index = entry.key;
          final lang = entry.value;

          final isSelected = provider.selectedLanguage == lang;

          return TweenAnimationBuilder<double>(
            duration: Duration(
              milliseconds: 250 + (index * 80),
            ),
            tween: Tween(
              begin: 0,
              end: 1,
            ),
            curve: Curves.easeOut,
            builder: (
              context,
              value,
              child,
            ) {
              return Transform.translate(
                offset: Offset(
                  15 * (1 - value),
                  0,
                ),
                child: Opacity(
                  opacity: value.clamp(
                    0.0,
                    1.0,
                  ),
                  child: child,
                ),
              );
            },
            child: MouseRegion(
              onEnter: (_) {
                setState(() {
                  hoveredLanguage = index;
                });
              },
              onExit: (_) {
                setState(() {
                  hoveredLanguage = -1;
                });
              },
              child: GestureDetector(
                onTap: () {
                  if (provider.selectedLanguage != lang) {
                    showGeneralDialog(
                      context: context,
                      barrierDismissible: true,
                      barrierLabel: "Confirm Language",
                      barrierColor: Colors.black.withOpacity(0.45),
                      transitionDuration: const Duration(milliseconds: 400),
                      pageBuilder: (context, animation, secondaryAnimation) {
                        return const SizedBox();
                      },
                      transitionBuilder:
                          (context, animation, secondaryAnimation, child) {
                        final curvedAnimation = CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOutBack,
                        );

                        return FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(
                            scale: curvedAnimation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.1),
                                end: Offset.zero,
                              ).animate(curvedAnimation),
                              child: Center(
                                child: CommonDialog(
                                  title: "Confirm Language",
                                  width: responsive.isDesktop
                                      ? 40
                                      : double.maxFinite,
                                  isButtons: false,
                                  radius: 22,
                                  content: Column(
                                    children: [
                                      Text(
                                        "Please confirm if you’d like to proceed with $lang.",
                                        style: TextStyle(
                                          fontFamily: fontMedium,
                                          color: gBlackColor,
                                          fontSize: fontSize13,
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      Align(
                                        alignment: Alignment.bottomRight,
                                        child: Padding(
                                          padding: EdgeInsets.only(
                                              bottom: 2.h, right: 2.w),
                                          child: ButtonWidget(
                                            text: "OK",
                                            onPressed: () {
                                              Navigator.pop(
                                                  context); // close popup
                                              setState(() {
                                                provider.selectedLanguage =
                                                    lang; // update after confirm
                                              });
                                            },
                                            isLoading: false,
                                            radius: 8,
                                            // buttonWidth: responsive.isMobile ? 10.w : 6.w,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }
                },
                child: AnimatedScale(
                  duration: const Duration(
                    milliseconds: 220,
                  ),
                  scale: isSelected ? 1.08 : 1,
                  child: AnimatedContainer(
                    duration: const Duration(
                      milliseconds: 250,
                    ),
                    margin: EdgeInsets.only(
                        right: responsive.isDesktop ? 1.w : 2.w,
                        top: hoveredLanguage == index ? .2.h : .6.h,
                        bottom: hoveredLanguage == index ? .6.h : .2.h),
                    padding: EdgeInsets.symmetric(
                      horizontal: responsive.isDesktop ? 1.w : 3.w,
                      vertical: 1.h,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? gsecondaryColor : Colors.white,
                      borderRadius: BorderRadius.circular(
                        12,
                      ),
                      border: Border.all(
                        color:
                            isSelected ? gsecondaryColor : Colors.grey.shade300,
                      ),
                    ),
                    child: Text(
                      lang,
                      style: TextStyle(
                        fontFamily: isSelected ? kFontBold : kFontMedium,
                        fontSize: 12.dp,
                        color: isSelected
                            ? Colors.white
                            : eUser().mainHeadingColor,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget buildNewConsultationChooseTime(
    UniqueSlot model,
    ConsultationProvider provider,
  ) {
    String slotName = model.slot.substring(0, 5);

    int index = provider.newConsultationSlotList.indexOf(model);

    final isHover = hoveredSlot == index;

    return TweenAnimationBuilder<double>(
      duration: Duration(
        milliseconds: 250 + (index * 80),
      ),
      tween: Tween(
        begin: 0,
        end: 1,
      ),
      curve: Curves.easeOut,
      builder: (
        context,
        value,
        child,
      ) {
        return Transform.translate(
          offset: Offset(
            15 * (1 - value),
            0,
          ),
          child: Opacity(
            opacity: value.clamp(
              0.0,
              1.0,
            ),
            child: child,
          ),
        );
      },
      child: MouseRegion(
        onEnter: (_) {
          setState(() {
            hoveredSlot = index;
          });
        },
        onExit: (_) {
          setState(() {
            hoveredSlot = -1;
          });
        },
        child: GestureDetector(
          onTap: model.isBooked == 1
              ? null
              : () {
                  setState(() {
                    isSelected = slotName;

                    selectedTimeSlotFullName = model.slot;

                    selectedSlotsDoctorId = model.userId.toString();
                  });
                },
          child: AnimatedScale(
            duration: const Duration(
              milliseconds: 220,
            ),
            scale: isSelected == slotName ? 1.08 : 1,
            child: AnimatedContainer(
              duration: const Duration(
                milliseconds: 250,
              ),
              margin: EdgeInsets.only(
                top: (isHover ? .2.h : .6.h),
                bottom: (isHover ? .6.h : .2.h),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: 3.w,
                vertical: 1.5.h,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(
                  12,
                ),
                border: Border.all(
                  color: eUser().buttonBorderColor,
                ),
                color: (model.isBooked == 0 && isSelected != slotName)
                    ? gWhiteColor
                    : model.isBooked == 1
                        ? gsecondaryColor
                        : gPrimaryColor,
                boxShadow: [
                  BoxShadow(
                    color: isSelected == slotName
                        ? gPrimaryColor.withOpacity(
                            .30,
                          )
                        : Colors.black12,
                    blurRadius: isSelected == slotName ? 14 : 4,
                    offset: Offset(
                      0,
                      isSelected == slotName ? 6 : 2,
                    ),
                  ),
                ],
              ),
              child: Text(
                slotName,
                style: TextStyle(
                  fontSize: 13.dp,
                  fontFamily: kFontMedium,
                  color: (model.isBooked == 1 || isSelected == slotName)
                      ? Colors.white
                      : gTextColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
