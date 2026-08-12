import 'dart:ui';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:easy_stepper/easy_stepper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_custom_clippers/flutter_custom_clippers.dart';
import 'package:gwc_customer_web/screens/new_home_screens/program_progress.dart';
import 'package:jwt_decode/jwt_decode.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';

import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../../model/dashboard_model/get_appointment/get_appointment_after_appointed.dart';
import '../../model/dashboard_model/get_dashboard_data_model.dart';
import '../../model/dashboard_model/get_program_model.dart';
import '../../model/dashboard_model/gut_model/gut_data_model.dart';
import '../../model/dashboard_model/shipping_approved/ship_approved_model.dart';
import '../../model/home_model/new_home_models/feedback_model.dart';
import '../../model/home_model/new_home_models/feeds_model.dart';
import '../../model/home_model/new_home_models/new_home_details_model.dart';
import '../../model/user_slot_for_schedule_model/user_slot_days_schedule_model.dart';
import '../../repository/dashboard_repo/gut_repository/dashboard_repository.dart';
import '../../repository/program_repository/program_repository.dart';
import '../../repository/shipping_repository/ship_track_repo.dart';
import '../../repository/user_slot_for_schedule_repository/schedule_slot_repository.dart';
import '../../services/dashboard_service/gut_service/dashboard_data_service.dart';
import '../../services/shipping_service/ship_track_service.dart';
import '../../services/user_slot_for_schedule_service/user_slot_for_schedule_service.dart';
import '../../widgets/iamge_picker_widget/thumbnail_view.dart';
import '../appointment_screens/consultation_screens/check_user_report_screen.dart';
import '../appointment_screens/consultation_screens/consultation_history.dart';
import '../appointment_screens/consultation_screens/medical_report_screen.dart';
import '../appointment_screens/consultation_screens/upload_files.dart';
import '../appointment_screens/doctor_calender_time_screen.dart';
import '../appointment_screens/doctor_slots_details_screen.dart';
import '../combined_meal_plan/combined_meal_screen.dart';
import '../cook_kit_shipping_screens/cook_kit_tracking.dart';
import '../dashboard_screen.dart';
import '../evalution_form/evaluation_get_details.dart';
import '../feed_screens/feeds_details_screen.dart';
import '../../model/error_model.dart';
import '../../repository/api_service.dart';
import '../../repository/home_repo/home_repository.dart';
import '../../repository/new_user_repository/about_program_repository.dart';
import '../../services/home_service/home_service.dart';
import '../../services/new_user_service/about_program_service.dart';
import '../../utils/app_config.dart';
import '../../widgets/constants.dart';
import '../../widgets/widgets.dart';
import '../follow_up_Call_screens/follow_up_call_screen.dart';
import '../gut_list_screens/new_stages_data.dart';
import '../home_screens/meal_plan_progress.dart';
import '../medical_program_feedback_screen/medical_feedback_form.dart';
import '../notification_screen.dart';
import '../post_program_screens/new_post_program/pp_levels_demo.dart';
import '../post_program_screens/protcol_guide_details.dart';
import '../prepratory plan/prepratory_meal_completed_screen.dart';
import '../prepratory plan/schedule_screen.dart';
import '../program_plans/program_start_screen.dart';

class NewHomeScreens extends StatefulWidget {
  const NewHomeScreens({Key? key}) : super(key: key);

  @override
  State<NewHomeScreens> createState() => _NewHomeScreensState();
}

class _NewHomeScreensState extends State<NewHomeScreens> {
  final carouselController = CarouselController();
  String? badgeNotification;
  final SharedPreferences _pref = AppConfig().preferences!;
  String? currentUser, bmi, bmr;
  bool isLoading = false;
  bool isNextStep = false;
  bool isProgress = true;

  List reviewList = [
    "assets/images/eval.png",
    "assets/images/slide_start_popup.png",
    "assets/images/Pop up.png",
    "assets/images/meal_popup.png",
    "assets/images/chk_user_report.png",
  ];

  @override
  void initState() {
    super.initState();
    if (_pref.getString(AppConfig().shipRocketBearer) == null ||
        _pref.getString(AppConfig().shipRocketBearer)!.isEmpty) {
      getShipRocketToken();
    } else {
      String token = _pref.getString(AppConfig().shipRocketBearer)!;
      Map<String, dynamic> payload = Jwt.parseJwt(token);
      print('shiprocketToken : $payload');
      var date = DateTime.fromMillisecondsSinceEpoch(payload['exp'] * 1000);
      if (!DateTime.now().difference(date).isNegative) {
        getShipRocketToken();
      }
    }
    getNewHomeDetails();
    // getStories();
    getData();
    print("_currentUser: ${_pref.getString(AppConfig.User_Name)}");
    currentUser = _pref.getString(AppConfig.User_Name) ?? '';
  }

  void getShipRocketToken() async {
    print("getShipRocketToken called");
    ShipTrackService _shipTrackService =
        ShipTrackService(repository: shipTrackRepository);
    final getToken = await _shipTrackService.getShipRocketTokenService(
        AppConfig().shipRocketEmail, AppConfig().shipRocketPassword);
    print(getToken);
  }

  String generateAvatarFromName(String string, int limitTo) {
    var buffer = StringBuffer();
    var split = string.split(' ');
    for (var i = 0; i < (limitTo); i++) {
      buffer.write(split[i][0]);
    }
    return buffer.toString();
  }

  List<Feed> feedList = [];

  List<String> cardList = [];

  List<Feed> feedsData = [];

  List<Feedbacks> testimonialList = [];

  List<String> recentList = [];

  late final HomeService homeService = HomeService(repository: homeRepository);

  getNewHomeDetails() async {
    setState(() {
      isLoading = true;
    });
    final result = await homeService.getNewHomeDetailsService().then((value) {
      print("result: $value");

      if (value.runtimeType == NewHomeDetailsModel) {
        setState(() {
          isLoading = false;
        });

        print("Ticket List");
        NewHomeDetailsModel model = value as NewHomeDetailsModel;

        testimonialList = model.homeData![0].feedback ?? [];

        feedsData = model.homeData![0].feeds ?? [];

        for (var element in feedsData) {
          print("element :$element");

          if (element.feed.isFeed == "1") {
            feedList.add(element);

            print("New feed : $feedList");
            print("New feed : ${feedList.length}");
          }
        }

        final _slotsData = model.homeData![0].followUp ?? [];

        for (var element in _slotsData) {
          if (element.date != null) {
            print("getFollowUpCallDetails date: ${element.date}");

            final today = DateTime.now();

            var date = DateFormat('dd-MM-yyyy').parse(element.date ?? '');

            print(DateFormat('dd-MM-yyyy').parse(element.date ?? ''));

            print("${date.day} == ${today.day + 1}");

            print((date.day == today.day + 1));
            if (date.day == today.day + 1) {
              if (element.slot == null || element.slot == '') {
                setState(() {
                  print("slot time :  ${element.slot.toString()}");
                });

                isNextStep = true;
              } else {
                // showFollowUpDetailsInPopup(isBook: true, details: element);
              }
            } else if (date.day == today.day) {
              print("${date.day} == ${today.day}");
              print("call status : ${element.callStatus}");
              if (element.callStatus == "null") {
                print("${element.callStatus} == null");
                isNextStep = true;
              }
              if (element.slot == null || element.slot == '') {
                isNextStep = false;
              } else {}
            }

            // if (DateFormat('dd-MM-yyyy')
            //         .parse(element.date ?? '')
            //         .difference(today)
            //         .inDays ==
            //     0) {
            //   print("slot date : ${element.date == "${today.day}-${today.month}-${today.year}"}");
            //   print("slot : ${element.slot}");
            //   if (element.slot == null || element.slot == '') {
            //     setState(() {print("slot time :  ${element.slot.toString()}"); });
            //
            //     showFollowUpDetailsInPopup(isBook: true,details: element);
            //
            //   } else {
            //     showFollowUpDetailsInPopup(isBook: false, details: element);
            //   }
            // }
          }
        }
      } else {
        ErrorModel model = value as ErrorModel;
        setState(() {
          isLoading = false;
        });
        print("error: ${model.message}");
      }

      print(value);
    });

    print(result);
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Color(0xffF2F3F8),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 3.w, bottom: 1.h, top: 1.h),
              child: buildAppBar(
                () {},
                badgeNotification: badgeNotification,
                showNotificationIcon: true,
                isBackEnable: false,
                showLogo: false,
                showChild: true,
                notificationOnTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NotificationScreen(),
                    ),
                  );
                },
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 2.5.h,
                      backgroundColor: kNumberCircleRed,
                      child: Center(
                        child: Text(
                          generateAvatarFromName("$currentUser", 2),
                          style: TextStyle(
                            color: eUser().threeBounceIndicatorColor,
                            fontFamily: eUser().userFieldLabelFont,
                            fontSize: eUser().userFieldLabelFontSize,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Hello..!!",
                          textAlign: TextAlign.start,
                          style: TextStyle(
                            color: eUser().mainHeadingColor,
                            fontFamily: eUser().mainHeadingFont,
                            fontSize: eUser().userFieldLabelFontSize,
                          ),
                        ),
                        SizedBox(height: 0.3.h),
                        Text(
                          "$currentUser",
                          textAlign: TextAlign.start,
                          style: TextStyle(
                            color: eUser().mainHeadingColor,
                            fontFamily: eUser().userTextFieldFont,
                            fontSize: eUser().userFieldLabelFontSize,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            (isLoading)
                ? Padding(
                    padding: EdgeInsets.symmetric(vertical: 25.h),
                    child: buildCircularIndicator(),
                  )
                : Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          isNextStep ? nextStepWidget() : const SizedBox(),
                          // buildMotivationWidget(),

                          isProgress
                              ? const ProgramProgress()
                              : buildCurrentCard(),
                          feedList.isNotEmpty
                              ? buildFeedsWidget()
                              : const SizedBox(),
                          testimonialList.isNotEmpty
                              ? buildTestimonials()
                              : const SizedBox(),
                          buildSocialLinksWidget(),
                          SizedBox(height: 10.h),
                        ],
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  nextStepWidget() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) {
              return const FollowUpCallScreen();
            },
          ),
        );
      },
      child: Container(
        width: double.maxFinite,
        margin: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
        padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 1.5.w),
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius: BorderRadius.circular(15),
          boxShadow: const [
            BoxShadow(
              color: gGreyColor,
              blurRadius: 1,
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 1.5.w),
              decoration: BoxDecoration(
                color: gPrimaryColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.check_circle,
                color: gWhiteColor,
                size: 3.5.h,
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Text(
                "Your Next Steps",
                style: TextStyle(
                  fontFamily: kFontMedium,
                  fontSize: headingFont,
                  color: gBlackColor,
                ),
              ),
            ),
            GestureDetector(
              onTap: () {},
              child: Icon(
                Icons.arrow_forward_ios_sharp,
                color: gBlackColor,
                size: 2.5.h,
              ),
            ),
            SizedBox(width: 1.5.w),
          ],
        ),
      ),
    );
  }

  buildFeedsWidget() {
    int count = (feedList.length > 3 ? 3 : feedList.length);

    print("count: ${feedList.length}");

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 3.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Feeds",
            textAlign: TextAlign.start,
            style: TextStyle(
              color: eUser().mainHeadingColor,
              fontFamily: eUser().mainHeadingFont,
              fontSize: eUser().buttonTextSize,
            ),
          ),
          SizedBox(
            height: 40.h,
            child: ListView(
              scrollDirection: Axis.horizontal,
              shrinkWrap: true,
              physics: const ScrollPhysics(),
              children: <Widget>[
                ListView.builder(
                  physics: const ScrollPhysics(),
                  itemCount: count,
                  shrinkWrap: true,
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (_, i) {
                    return StreamBuilder<Object>(
                        stream: null,
                        builder: (context, snapshot) {
                          final String subText =
                              "${feedList[i].feed.description}";

                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => FeedsDetailsScreen(
                                    profile: '',
                                    userName: '',
                                    userAddress: '',
                                    reelsImage: '',
                                    comments: '',
                                    description: '',
                                  ),
                                ),
                              );
                            },
                            child: Stack(
                              children: [
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 2.h, horizontal: 3.w),
                                  child: ThumbnailView(
                                    context: context,
                                    imageUrl: feedList[i].image[0],
                                    height: 30.h,
                                    width: 80.w,
                                  ),
                                  // ImageNetwork(
                                  //   image: feedList[i].image[0],
                                  //   height: 30.h,
                                  //   width: 80.w,
                                  //   duration: 1500,
                                  //   curve: Curves.easeIn,
                                  //   onPointer: true,
                                  //   debugPrint: false,
                                  //   fitAndroidIos: BoxFit.fill,
                                  //   fitWeb: BoxFitWeb.fill,
                                  //   borderRadius: BorderRadius.circular(15),
                                  //   onLoading: const CircularProgressIndicator(
                                  //     color: Colors.indigoAccent,
                                  //   ),
                                  //   onError: const Icon(
                                  //     Icons.error,
                                  //     color: Colors.red,
                                  //   ),
                                  //   onTap: () {
                                  //     debugPrint("©gabriel_patrick_souza");
                                  //   },
                                  // ),
                                ),
                                Positioned(
                                  bottom: -1.5.h,
                                  left: 0.w,
                                  right: 5.w,
                                  child: Container(
                                    height: 18.h,
                                    width: 70.w,
                                    margin: EdgeInsets.only(
                                        left: 3.w,
                                        right: 3.w,
                                        top: 6.h,
                                        bottom: 2.h),
                                    padding: EdgeInsets.only(
                                        top: 2.5.h, left: 3.w, right: 3.w),
                                    decoration: BoxDecoration(
                                      color: gWhiteColor,
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: [
                                        BoxShadow(
                                          color: gGreyColor.withOpacity(0.5),
                                          blurRadius: 5,
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              decoration: BoxDecoration(
                                                  color: gWhiteColor,
                                                  boxShadow: const [
                                                    BoxShadow(
                                                      color: gGreyColor,
                                                      blurRadius: 2,
                                                    ),
                                                  ],
                                                  shape: BoxShape.circle),
                                              child: ThumbnailView(
                                                context: context,
                                                imageUrl: feedList[i]
                                                        .feed
                                                        .addedBy
                                                        .profile ??
                                                    '',
                                                height: 30,
                                                width: 30,
                                              ),
                                              // ImageNetwork(
                                              //   image: feedList[i]
                                              //           .feed
                                              //           ?.addedBy
                                              //           ?.profile ??
                                              //       '',
                                              //   height: 30,
                                              //   width: 30,
                                              //   duration: 1500,
                                              //   curve: Curves.easeIn,
                                              //   onPointer: true,
                                              //   debugPrint: false,
                                              //   fitAndroidIos: BoxFit.contain,
                                              //   fitWeb: BoxFitWeb.fill,
                                              //   borderRadius:
                                              //       BorderRadius.circular(70),
                                              //   onLoading: const SizedBox(),
                                              //   onError: const Icon(
                                              //     Icons.error,
                                              //     color: Colors.red,
                                              //   ),
                                              //   onTap: () {
                                              //     debugPrint(
                                              //         "©gabriel_patrick_souza");
                                              //   },
                                              // ),
                                            ),
                                            SizedBox(width: 2.w),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    feedList[i]
                                                            .feed
                                                            ?.addedBy
                                                            ?.name ??
                                                        "Mr. Lorem Ipsum",
                                                    style: TextStyle(
                                                        fontFamily: kFontMedium,
                                                        color: gBlackColor,
                                                        fontSize: 11.sp),
                                                  ),
                                                  SizedBox(height: 0.h),
                                                  Text(
                                                    feedList[i].ago ??
                                                        "2 minutes ago",
                                                    style: TextStyle(
                                                      fontFamily: kFontMedium,
                                                      color: gTextColor,
                                                      fontSize: 8.sp,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Text(
                                              DateFormat('dd MMM yyyy')
                                                  .format(DateTime.parse(
                                                      (feedList[i]
                                                          .feed!
                                                          .updatedAt
                                                          .toString())))
                                                  .toString(),
                                              style: TextStyle(
                                                fontFamily: kFontMedium,
                                                color: gTextColor,
                                                fontSize: 8.sp,
                                              ),
                                            ),
                                            Visibility(
                                              visible: false,
                                              child: GestureDetector(
                                                onTap: () {},
                                                child: const Icon(
                                                  Icons.more_vert,
                                                  color: gTextColor,
                                                ),
                                              ),
                                            )
                                          ],
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          feedList[i].feed?.title ?? "Lorem",
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                              fontSize: 11.sp,
                                              fontFamily: kFontMedium,
                                              color: gTextColor),
                                        ),
                                        SizedBox(height: 0.5.h),
                                        subText.isEmpty
                                            ? const SizedBox()
                                            : RichText(
                                                textAlign: TextAlign.start,
                                                textScaleFactor: 0.85,
                                                maxLines: 4,
                                                text: TextSpan(
                                                  children: [
                                                    TextSpan(
                                                      text: subText.substring(
                                                              0,
                                                              int.parse(
                                                                  "${(subText.length * 0.498).toInt()}")) +
                                                          "...",
                                                      style: TextStyle(
                                                          height: 1.3,
                                                          fontFamily: kFontBook,
                                                          color: eUser()
                                                              .mainHeadingColor,
                                                          fontSize:
                                                              bottomSheetSubHeadingSFontSize),
                                                    ),
                                                    WidgetSpan(
                                                      child: Text(
                                                        "more",
                                                        style: TextStyle(
                                                            height: 1.3,
                                                            fontFamily:
                                                                kFontBook,
                                                            color:
                                                                gsecondaryColor,
                                                            fontSize:
                                                                bottomSheetSubHeadingSFontSize),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                        SizedBox(height: 1.h),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        });
                  },
                ),
                buildListTap(() {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DashboardScreen(index: 0),
                    ),
                  );
                }),
                // count >= 3
                //     ? buildListTap(() {
                //         Navigator.push(
                //           context,
                //           MaterialPageRoute(
                //             builder: (_) => const DashboardScreen(index: 1),
                //           ),
                //         );
                //       })
                //     : const SizedBox(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  buildTestimonials() {
    int count =
        // (10 > 3 ? 3 : 10);
        (testimonialList.length > 3 ? 3 : testimonialList.length);

    print("count : $count");

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 3.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Testimonials",
            textAlign: TextAlign.start,
            style: TextStyle(
              color: eUser().mainHeadingColor,
              fontFamily: eUser().mainHeadingFont,
              fontSize: eUser().buttonTextSize,
            ),
          ),
          SizedBox(
            height: 32.h,
            child: ListView(
              scrollDirection: Axis.horizontal,
              shrinkWrap: true,
              physics: const ScrollPhysics(),
              children: <Widget>[
                ListView.builder(
                  physics: const ScrollPhysics(),
                  itemCount: count,
                  shrinkWrap: true,
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (_, i) {
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FeedsDetailsScreen(
                              profile: '',
                              userName: '',
                              userAddress: '',
                              reelsImage: '',
                              comments: '',
                              description: '',
                            ),
                          ),
                        );
                      },
                      child: Container(
                        height: 30.h,
                        width: 40.w,
                        margin: EdgeInsets.only(
                            left: 3.w, right: 3.w, top: 2.h, bottom: 2.h),
                        decoration: BoxDecoration(
                          color: gWhiteColor,
                          borderRadius: BorderRadius.circular(5),
                          boxShadow: const [
                            BoxShadow(
                              color: gGreyColor,
                              blurRadius: 2,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Align(
                                  alignment: Alignment.topRight,
                                  child: Padding(
                                    padding:
                                        EdgeInsets.only(right: 3.w, top: 2.h),
                                    child: Icon(
                                      Icons.format_quote,
                                      size: 3.h,
                                      color: gGreyColor.withOpacity(0.5),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(
                                      top: 1.5.h,
                                      left: 3.w,
                                      right: 3.w,
                                      bottom: 1.5.h),
                                  child: Text(
                                    testimonialList[i].feedback ?? '',
                                    textAlign: TextAlign.start,
                                    maxLines: 5,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: eUser().mainHeadingColor,
                                      fontFamily: eUser().userFieldLabelFont,
                                      fontSize: eUser().resendOtpFontSize,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Stack(
                              children: [
                                ClipPath(
                                  clipper: WaveClipperTwo(reverse: true),
                                  child: Container(
                                    height: 12.h,
                                    padding: EdgeInsets.only(
                                      top: 5.h,
                                    ),
                                    color: const Color(0xff852828),
                                    child: Center(
                                      child: Text(
                                        testimonialList[i].addedBy?.name ?? '',
                                        textAlign: TextAlign.start,
                                        style: TextStyle(
                                          color:
                                              eUser().threeBounceIndicatorColor,
                                          fontFamily:
                                              eUser().userFieldLabelFont,
                                          fontSize: eUser().resendOtpFontSize,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  top: 0.5.h,
                                  child: Container(
                                    padding: EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                        color: gWhiteColor,
                                        shape: BoxShape.circle),
                                    child: Container(
                                      height: 5.h,
                                      width: 20.w,
                                      decoration: BoxDecoration(
                                        color: gWhiteColor,
                                        shape: BoxShape.circle,
                                        image: DecorationImage(
                                          image: AssetImage(
                                              "assets/images/cheerful.png"),
                                          fit: BoxFit.contain,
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
                    );
                  },
                ),
                buildListTap(() {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DashboardScreen(index: 0),
                    ),
                  );
                }),
                // count >= 3
                //     ? buildListTap(() {
                //         Navigator.push(
                //           context,
                //           MaterialPageRoute(
                //             builder: (_) => const DashboardScreen(index: 3),
                //           ),
                //         );
                //       })
                //     : const SizedBox(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  buildSocialLinksWidget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 3.w),
          child: Text(
            "Social Media Links",
            textAlign: TextAlign.start,
            style: TextStyle(
              color: eUser().mainHeadingColor,
              fontFamily: eUser().mainHeadingFont,
              fontSize: eUser().buttonTextSize,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(vertical: 3.h, horizontal: 5.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              GestureDetector(
                onTap: () async {
                  if (!await launchUrl(
                      Uri.parse(
                          "https://www.instagram.com/gutwellnessclub?igsh=MTAwZ3pqZXl3Z3NkMw=="),
                      mode: LaunchMode.externalApplication)) {
                    throw 'Could not launch ';
                  }
                },
                child: Image(
                  image: const AssetImage(
                      "assets/images/social_media_links/instagram.png"),
                  height: 3.h,
                ),
              ),
              GestureDetector(
                onTap: () async {
                  if (!await launchUrl(
                      Uri.parse(
                          "https://www.facebook.com/profile.php?id=100088839889561&mibextid=ZbWKwL"),
                      mode: LaunchMode.externalApplication)) {
                    throw 'Could not launch ';
                  }
                },
                child: Image(
                  image: const AssetImage(
                      "assets/images/social_media_links/facebook.png"),
                  height: 3.h,
                ),
              ),
              GestureDetector(
                onTap: () async {
                  if (!await launchUrl(
                      Uri.parse("https://twitter.com/gutwellnessclub"),
                      mode: LaunchMode.externalApplication)) {
                    throw 'Could not launch ';
                  }
                },
                child: Image(
                  image: const AssetImage(
                      "assets/images/social_media_links/twitter.png"),
                  height: 3.h,
                ),
              ),
              GestureDetector(
                onTap: () async {
                  if (!await launchUrl(
                      Uri.parse("https://www.threads.net/@gutwellnessclub"),
                      mode: LaunchMode.externalApplication)) {
                    throw 'Could not launch ';
                  }
                },
                child: Image(
                  image: const AssetImage(
                      "assets/images/social_media_links/threads.png"),
                  height: 3.h,
                ),
              ),
              GestureDetector(
                onTap: () async {
                  if (!await launchUrl(
                      Uri.parse(
                          "https://www.quora.com/profile/Gut-Wellness-Club"),
                      mode: LaunchMode.externalApplication)) {
                    throw 'Could not launch ';
                  }
                },
                child: Image(
                  image: const AssetImage(
                      "assets/images/social_media_links/quora.png"),
                  height: 3.h,
                ),
              ),
              GestureDetector(
                onTap: () async {
                  if (!await launchUrl(
                      Uri.parse(
                          "https://medium.com/@gutwellnessclub/how-can-i-maintain-my-gut-health-naturally-f2c90c708f5d"),
                      mode: LaunchMode.externalApplication)) {
                    throw 'Could not launch ';
                  }
                },
                child: Image(
                  image: const AssetImage(
                      "assets/images/social_media_links/medium.png"),
                  height: 3.h,
                ),
              ),
              GestureDetector(
                onTap: () async {
                  if (!await launchUrl(
                      Uri.parse("https://www.youtube.com/@gutwellnessclub3789"),
                      mode: LaunchMode.externalApplication)) {
                    throw 'Could not launch ';
                  }
                },
                child: Image(
                  image: const AssetImage(
                      "assets/images/social_media_links/youtube.png"),
                  height: 3.h,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  buildListTap(VoidCallback func) {
    return GestureDetector(
      onTap: func,
      child: Container(
        padding: const EdgeInsets.all(8),
        margin: EdgeInsets.symmetric(horizontal: 2.w),
        decoration: BoxDecoration(
          color: gWhiteColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: gGreyColor.withOpacity(0.5),
              blurRadius: 5,
            ),
          ],
        ),
        child: Icon(
          Icons.arrow_forward_ios_sharp,
          size: 2.5.h,
          color: gGreyColor.withOpacity(0.5),
        ),
      ),
    );
  }

  final HomeRepository homeRepository = HomeRepository(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );

  final GutDataRepository dashboardRepository = GutDataRepository(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );

  buildMotivationWidget() {
    return Container(
      width: double.maxFinite,
      margin: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
      padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 5.w),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: gGreyColor.withOpacity(0.3),
            blurRadius: 15,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            "Motivation",
            style: TextStyle(
              fontFamily: kFontBold,
              fontSize: eUser().mainHeadingFontSize,
              color: gBlackColor,
            ),
          ),
          Container(
            margin: EdgeInsets.symmetric(vertical: 2.h),
            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.5.h),
            decoration: BoxDecoration(
              color: gWhiteColor,
              border: Border.all(
                color: gGreyColor.withOpacity(0.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.format_quote,
                  size: 3.h,
                  color: gGreyColor.withOpacity(0.5),
                ),
                SizedBox(height: 1.h),
                Text(
                  "Lorem lpsum is simply dummy text of the printing and typesetting industry.Lorem lpsum has been the industry\'s standard dummy text ever since the 1500s,when an unknown printer took a gallery of type and scrambled it to make a type specimen book.",
                  style: TextStyle(
                    fontSize: eUser().userFieldLabelFontSize,
                    fontFamily: kFontBook,
                    color: gBlackColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  final _scrollController = ScrollController();
  static const newCompletedStageColor = Color(0xff68B881);
  static const newCompletedStageBtnColor = Color(0xFF93C2A2);
  static const newCurrentStageColor = Color(0xffFFD23F);
// static const newCurrentStageButtonColor = Color(0xffFD8B7B);
  static const newCurrentStageButtonColor = Color(0xffFd10034);

  ScrollPhysics physics = const AlwaysScrollableScrollPhysics();

  /// need to add the current stage 1-8
  int current = 1;

  double heightFactor = 0.15;

// final CategoriesScroller categoriesScroller = const CategoriesScroller();
// ScrollController controller = ScrollController();
  bool closeTopContainer = false;
  double topContainer = 0;

  String? isMrRead;

  late GutDataService _gutDataService;

  /// THIS IS FOR ABC DIALOG MEAL PLAN
  bool isMealProgressOpened = false;

  bool isProgressDialogOpened = true;

  String? consultationStage,
      shippingStage,
      prepratoryMealStage,
      programOptionStage,
      transStage,
      postProgramStage;

  /// this is used when data=appointment_booked status
  GetAppointmentDetailsModel? _getAppointmentDetailsModel,
      _postConsultationAppointment;

  /// ths is used when data = shipping_approved status
  ShippingApprovedModel? _shippingApprovedModel;

  GetProgramModel? _gutProgramModel;

  GetPrePostMealModel? _prepratoryModel, _transModel;

  /// for other status we use this one(except shipping_approved & appointment_booked)
  GutDataModel? _gutDataModel,
      _gutShipDataModel,
      _gutNormalProgramModel,
      _gutPostProgramModel,
      _prepProgramModel,
      _transMealModel;

  static const _bookedCallHeading = "Gut Review Reminder";
  static const _needToBookCallHeading = "Book Gut Review Call";
  static const _needToBookCallContent =
      "Your doctor would like to connect with you. Please book your call now!";

  /// calling of getdashboard api
  Future getData() async {
    isProgressDialogOpened = true;
    print("isProgressDialogOpened: $isProgressDialogOpened");

    _gutDataService = GutDataService(repository: dashboardRepository);
    print("isProgressDialogOpened: $isProgressDialogOpened");

    final _getData = await _gutDataService.getGutDataService();
    print("_getData: $_getData");
    if (_getData.runtimeType == ErrorModel) {
      ErrorModel model = _getData;
      print(model.message);
      isProgressDialogOpened = false;
      // if we get connection closed message again we calling this function
      if (model.message!.toLowerCase().contains("connection closed")) {
        getData();
      } else {
        String errorMsg = "";
        if (model.message!.contains("Failed host lookup")) {
          errorMsg = AppConfig.networkErrorText;
        } else {
          errorMsg = AppConfig.oopsMessage;
        }
        Future.delayed(Duration(seconds: 0)).whenComplete(
            () => AppConfig().showSnackbar(context, errorMsg ?? '',
                isError: true,
                duration: 50000,
                action: SnackBarAction(
                  label: 'Retry',
                  onPressed: () {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    getData();
                  },
                )));
      }
    } else {
      isProgressDialogOpened = false;
      print("isProgressDialogOpened: $isProgressDialogOpened");
      GetDashboardDataModel _getDashboardDataModel =
          _getData as GetDashboardDataModel;

      print(
          "_getDashboardDataModel.notification: ${_getDashboardDataModel.notification}");
      badgeNotification = _getDashboardDataModel.notification;
      print("mrread: ${_getDashboardDataModel.isMrRead}");
      isMrRead = _getDashboardDataModel.isMrRead;

      print(
          "_getDashboardDataModel.app_consulation: ${_getDashboardDataModel.app_consulation}");

      // checking for the consultation data if data = appointment_booked
      // else we will keep it in normal_consultation
      setState(() {
        if (_getDashboardDataModel.app_consulation != null) {
          _getAppointmentDetailsModel = _getDashboardDataModel.app_consulation;
          consultationStage = _getAppointmentDetailsModel?.data ?? '';
        } else {
          print("consultation else");
          _gutDataModel = _getDashboardDataModel.normal_consultation;
          consultationStage = _gutDataModel?.data ?? '';
          print(consultationStage);
        }
        updateNewStage(consultationStage);

        // if prep stage has empty string than normal program else
        // if its in object than prepratory_program
        if (_getDashboardDataModel.prepratory_normal_program != null) {
          _prepProgramModel = _getDashboardDataModel.prepratory_normal_program;
          prepratoryMealStage = _prepProgramModel?.data ?? '';
        } else if (_getDashboardDataModel.prepratory_program != null) {
          _prepratoryModel = _getDashboardDataModel.prepratory_program;
          print("_prepratoryModel: $_prepratoryModel");
          print(_prepratoryModel!.value!.toJson());
          prepratoryMealStage = _prepratoryModel?.data ?? '';
        }
        updateNewStage(prepratoryMealStage);

        // if shipping stage has empty string than normal_shipping else
        // if its in object than approved_shipping
        if (_getDashboardDataModel.approved_shipping != null) {
          _shippingApprovedModel = _getDashboardDataModel.approved_shipping;
          shippingStage = _shippingApprovedModel?.data ?? '';
        } else {
          _gutShipDataModel = _getDashboardDataModel.normal_shipping;
          shippingStage = _gutShipDataModel?.data ?? '';
        }
        updateNewStage(shippingStage);

        // if program stage has empty string than normal_program else
        // if its in object than data_program
        if (_getDashboardDataModel.data_program != null) {
          _gutProgramModel = _getDashboardDataModel.data_program;
          print("programOptionStage if: ${programOptionStage}");
          programOptionStage = _gutProgramModel!.data;
        } else {
          _gutNormalProgramModel = _getDashboardDataModel.normal_program;
          print("programOptionStage else: ${programOptionStage}");
          programOptionStage = _gutNormalProgramModel!.data;
          // mealPlanCompleteSheet();
        }
        updateNewStage(programOptionStage);

        // if transition stage has empty string than trans_program else
        // if its in object than transition_meal_program
        if (_getDashboardDataModel.transition_meal_program != null) {
          _transMealModel = _getDashboardDataModel.transition_meal_program;
          transStage = _transMealModel?.data;
        } else if (_getDashboardDataModel.trans_program != null) {
          _transModel = _getDashboardDataModel.trans_program;
          transStage = _transModel!.data;
        }
        updateNewStage(transStage);

        // post program will open once transition meal plan is completed
        // this is for other postprogram model
        if (_getDashboardDataModel.normal_postprogram != null) {
          _gutPostProgramModel = _getDashboardDataModel.normal_postprogram;
          postProgramStage = _gutPostProgramModel?.data;
        } else {
          _postConsultationAppointment =
              _getDashboardDataModel.postprogram_consultation;
          _pref!.setString(AppConfig.appointmentId,
              _postConsultationAppointment?.value?.id.toString() ?? '');
          print(
              "RESCHEDULE : ${_getDashboardDataModel.postprogram_consultation?.data}");
          postProgramStage = _postConsultationAppointment?.data;
        }

        updateNewStage(postProgramStage);
      });
    }
  }

  checkAllUserDataIsAdded() {
    _pref!.getBool(AppConfig.IS_ALL_USER_DATA_AVAILABLE);
  }

  Future<void> reloadUI() async {
    await getData();
    setState(() {});
  }

  final ShipTrackRepository shipTrackRepository = ShipTrackRepository(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );

  goToScreen(screenName) {
    print(screenName);
    Navigator.of(context)
        .push(
      MaterialPageRoute(
        builder: (context) => screenName,
        // builder: (context) => isConsultationCompleted ? ConsultationSuccess() : const DoctorCalenderTimeScreen(),
      ),
    )
        .then((value) {
      print(value);
      setState(() {
        getData();
      });
    });
  }

  buildCurrentCard() {
    return ListView.builder(
        physics: const ScrollPhysics(),
        shrinkWrap: true,
        scrollDirection: Axis.vertical,
        itemCount: stageData.length,
        itemBuilder: (_, index) {
          print("index---> $index $current ");
          return (index == current - 1
              // && current != 7
              )
              ? bigCard(
                  title: stageData[index].title,
                  subText: stageData[index].subTitle,
                  image: stageData[index].rightImage,
                  steps: stageData[index].step,
                  index: index,
                  btn1Name: stageData[index].btn1Name,
                  btn2Name: stageData[index].btn2Name,
                  btn3Name: stageData[index].btn3Name,
                  type: stageData[index].type,
                  bgColor: newCurrentStageColor,
                  btn1Color: stageData[index].btn1Color,
                  btn2Color: stageData[index].btn2Color,
                  btn3Color: stageData[index].btn3Color,
                )
              : const SizedBox();
        });
  }

  bigCard(
      {required String title,
      required String subText,
      required String image,
      required String steps,
      required int index,
      String? btn1Name,
      String? btn2Name,
      String? btn3Name,
      required StageType type,
      Color? bgColor,
      Color? btn1Color,
      Color? btn2Color,
      Color? btn3Color,
      bool? showCard}) {
    print("INDEX : $index == $current  ${heightFactor}");
    return GestureDetector(
      onTap: () {},
      child: Stack(
        children: [
          GestureDetector(
            // onVerticalDragUpdate: (heightFactor == 1.0)
            //     ? null
            //     : (details) {
            //   print("drag");
            //   print(details.delta);
            //   print(details.localPosition);
            //
            //   heightFactor = 1.0;
            //   setState(() {});
            // },
            child: IntrinsicHeight(
              child: Container(
                constraints: BoxConstraints(
                  minHeight: 150,
                ),
                width: double.maxFinite,
                // height: MediaQuery.of(context).size.width <= 400 ? 180 : 220,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: (bgColor != null)
                        ? bgColor
                        : index == current - 1
                            ? newCurrentStageColor
                            : newCompletedStageColor,
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withAlpha(100), blurRadius: 10)
                    ]),
                margin: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
                padding: EdgeInsets.only(left: 3.w, right: 3.w, top: 1.5.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 1.5.h),
                                Text(
                                  title,
                                  style: TextStyle(
                                      height: 1.2,
                                      fontFamily: eUser().mainHeadingFont,
                                      color: eUser().mainHeadingColor,
                                      fontSize: 13.sp),
                                ),
                                SizedBox(height: 0.5.h),
                                Flexible(
                                  child: Text(
                                    subText,
                                    style: TextStyle(
                                        height: 1.3,
                                        fontFamily: kFontBook,
                                        color: eUser().mainHeadingColor,
                                        fontSize: 10.5.sp),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              if (btn1Name != null)
                                buildButton(
                                    btn1Name ?? '',
                                    (btn1Color != null)
                                        ? btn1Color
                                        : index == current - 1
                                            ? newCurrentStageButtonColor
                                            : newCompletedStageBtnColor,
                                    1,
                                    type),
                              SizedBox(
                                width: 8,
                              ),
                              if (btn2Name != null)
                                buildButton(
                                    btn2Name,
                                    (btn2Color != null)
                                        ? btn2Color
                                        : index == current - 1
                                            ? newCurrentStageButtonColor
                                            : newCompletedStageBtnColor,
                                    2,
                                    type),
                              SizedBox(
                                width: 8,
                              ),
                              if (btn3Name != null)
                                buildButton(
                                    btn3Name,
                                    (btn3Color != null)
                                        ? btn3Color
                                        : index == current - 1
                                            ? newCurrentStageButtonColor
                                            : newCompletedStageBtnColor,
                                    3,
                                    type)
                            ],
                          ),
                          if (btn1Name == null &&
                              btn2Name == null &&
                              btn3Name == null)
                            SizedBox(
                              height: 20,
                            )
                        ],
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Padding(
                      padding: EdgeInsets.only(top: 3.h),
                      child: Image.asset(
                        image,
                        height: 7.h,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 8.w,
            top: 1.1.h,
            child: Container(
              height: 3.h,
              width: 15.w,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: index == current - 1
                      ? const AssetImage(
                          "assets/images/dashboard_stages/Group 76451.png")
                      : const AssetImage(
                          "assets/images/dashboard_stages/Group 76452.png"),
                  fit: BoxFit.fill,
                ),
              ),
              child: Center(
                child: Text(
                  "Step $steps",
                  style: TextStyle(
                    fontFamily: (index == current - 1)
                        ? kFontSensaBrush
                        : eUser().userFieldLabelFont,
                    color: eUser().threeBounceIndicatorColor,
                    fontSize: (index == current - 1) ? 10.sp : 7.sp,
                  ),
                ),
              ),
            ),
          ),
          index == current - 1
              ? Positioned(
                  left: 35.w,
                  right: 35.w,
                  top: 1.2.h,
                  child: Container(
                    height: 3.h,
                    // width: 2.w,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: index == current - 1
                            ? const AssetImage(
                                "assets/images/dashboard_stages/Group 76450.png")
                            : const AssetImage(
                                "assets/images/dashboard_stages/Group 76453.png"),
                        fit: BoxFit.fill,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        "Your Current Stage",
                        style: TextStyle(
                          fontFamily: eUser().userFieldLabelFont,
                          color: eUser().threeBounceIndicatorColor,
                          fontSize: 7.sp,
                        ),
                      ),
                    ),
                  ),
                )
              : const SizedBox(),
        ],
      ),
    );
  }

  /// button widget
  buildButton(String title, Color color, int buttonId, StageType stageType) {
    return Flexible(
      child: GestureDetector(
        behavior: HitTestBehavior.deferToChild,
        onTap: () {
          handleButtonOnTapByType(stageType, buttonId);
        },
        child: Container(
          constraints: BoxConstraints(maxWidth: 40.w, minWidth: 28.w),
          height: 5.h,
          padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.7.h),
          margin: EdgeInsets.symmetric(
            vertical: 1.4.h,
          ),
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(20.0)),
            color: color,
            boxShadow: [
              BoxShadow(color: Colors.black.withAlpha(100), blurRadius: 10.0),
            ],
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                fontFamily: kFontMedium,
                color: gWhiteColor,
                fontSize: 9.5.sp,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// used to update if there is new stage
  /// once its updated cards will change in ui
  /// Cards-> Total 9 Cards
  /// 0-> Evaluation, 1-> Consultation, 2-> Request Report, 3-> Analysis,
  /// 4-> Medical Report, 5-> Kit Under Process(shipping), 6-> Programs(prep, detox, healing, nourish),
  /// 7-> Post Program consultaion(with feedback), 8-> GMG(Reports)
  void updateNewStage(String? stage) {
    print("consultationStage: ==> ${stage}");
    switch (stage) {
      case 'evaluation_done':
        current = 2;
        stageData[0].subTitle = stageCompletedSubText;

        break;
      case 'pending':
        current = 2;
        stageData[0].subTitle = stageCompletedSubText;
        break;
      case 'consultation_reschedule':
        current = 2;

        final model = _getAppointmentDetailsModel;
        final prevBookingDate = model!.value!.date;
        final prevBookingTime = model!.value!.appointmentStartTime;
        stageData[1].subTitle =
            "You missed your scheduled slot at $prevBookingDate:$prevBookingTime  \n$consultationRescheduleStageSubText";
        stageData[1].btn1Name = "Join";
        stageData[1].btn1Color = newCurrentStageButtonColor.withOpacity(0.6);
        stageData[1].btn2Name = "Reschedule";

        stageData[0].subTitle = stageCompletedSubText;

        break;
      case 'appointment_booked':
        current = 2;

        stageData[0].subTitle = stageCompletedSubText;

        stageData[1].btn1Name = "Join";
        stageData[1].btn2Name = "Reschedule";
        final model = _getAppointmentDetailsModel;

        if (model!.value!.date != null && model.value!.slotStartTime != null) {
          final bookingDate = model!.value!.date;
          final bookingTime = model.value!.slotStartTime!;

          final curTime = DateTime.now();
          var res = DateFormat("yyyy-MM-dd HH:mm:ss")
              .parse("${bookingDate} ${bookingTime}:00");

          if (res.difference(curTime).inMinutes > 5 ||
              res.difference(curTime).inMinutes < -15) {
            stageData[1].btn1Color =
                newCurrentStageButtonColor.withOpacity(0.6);
            print(
                "res.difference(curTime).inMinutes: ${res.difference(curTime).inMinutes}");
            print(res.difference(curTime).inMinutes < -15);

            if (res.difference(curTime).inMinutes < -15) {
              stageData[1].subTitle =
                  "You missed your scheduled slot at $bookingDate:$bookingTime  \n$consultationRescheduleStageSubText";
            } else if (res.difference(curTime).inMinutes > 5) {
              stageData[1].subTitle =
                  "Your consultation has been booked for $bookingDate:$bookingTime \n$consultationStage2SubText";
            }
          } else {
            stageData[1].btn1Color = newCurrentStageButtonColor;
            stageData[1].subTitle =
                "Your consultation has been booked for $bookingDate:$bookingTime \n$consultationStage2SubText";
          }
        }
        break;
      case 'consultation_done':
        current = 2;

        stageData[0].subTitle = stageCompletedSubText;

        stageData[1].btn1Name = "Status";
        stageData[1].btn2Name = null;
        stageData[1].subTitle = consultationStage3SubText;

        break;
      case 'consultation_waiting':
        current = 3;
        stageData[0].subTitle = stageCompletedSubText;
        stageData[1].subTitle = stageCompletedSubText;

        stageData[1].btn1Name = "Status";
        // stageData[1].subTitle = consultationStage3SubText;
        stageData[1].btn1Color = newCompletedStageBtnColor;
        stageData[1].btn2Name = null;

        stageData[2].btn1Name = "Upload Report";
        stageData[2].subTitle = requestedReportStage1SubText;
        stageData[2].bgColor = newCurrentStageColor;

        break;
      case 'consultation_accepted':
        // no button for accepted and rejected
        current = 4;

        stageData[0].subTitle = stageCompletedSubText;
        stageData[1].subTitle = stageCompletedSubText;

        stageData[1].btn1Name = "Status";
        // stageData[1].subTitle = consultationStage3SubText;
        stageData[1].btn2Name = null;

        stageData[2].btn1Name = "View User Reports";
        stageData[2].bgColor = newCompletedStageColor;

        stageData[3].btn1Name = "Status";
        stageData[3].subTitle = consultationStage3SubText;

        break;
      case 'check_user_reports':
        current = 3;
        stageData[0].subTitle = stageCompletedSubText;
        stageData[1].subTitle = stageCompletedSubText;

        // stageData[1].subTitle = consultationStage3SubText;

        //awaiting-> status
        stageData[2].btn1Name = "Status";
        stageData[2].bgColor = newCurrentStageColor;
        stageData[2].subTitle = requestedReportStage2SubText;

        break;
      case 'consultation_rejected':
        stageData[0].subTitle = stageCompletedSubText;
        stageData[1].subTitle = stageCompletedSubText;
        stageData[3].subTitle = stageCompletedSubText;

        // no button for accepted and rejected
        // stageData[1].subTitle = consultationStage3SubText;
        stageData[1].btn2Name = null;

        current = 5;

        stageData[2].btn1Name = null;
        stageData[2].bgColor = gsecondaryColor;
        stageData[2].subTitle = _gutDataModel?.rejectedCase?.reason ?? '';

        stageData[4].btn1Name = "View MR";
        break;
      case 'report_upload':
        stageData[0].subTitle = stageCompletedSubText;
        stageData[1].subTitle = stageCompletedSubText;
        stageData[3].subTitle = stageCompletedSubText;
        stageData[2].subTitle = requestedReportStage3SubText;

        current = 5;
        print("stageData: ${stageData[2].subTitle}");
        // stageData[0].btn1Name = null;

        stageData[1].btn1Name = "Status";

        stageData[2].btn1Name = "View User Reports";
        stageData[4].btn1Name = "View MR";
        stageData[2].bgColor = newCompletedStageColor;

        break;

      case 'prep_meal_plan_completed':
        stageData[0].subTitle = stageCompletedSubText;
        stageData[1].subTitle = stageCompletedSubText;
        stageData[3].subTitle = stageCompletedSubText;

        if (isMrRead != null && isMrRead == "0") {
          current = 5;
        } else if (isMrRead != null && isMrRead == "1") {
          current = 6;
        }
        stageData[1].btn1Name = "Status";
        stageData[2].btn1Name = "View User Reports";
        stageData[2].subTitle = requestedReportStage3SubText;

        // stageData[3].btn1Name = "Status";
        // stageData[3].subTitle = consultationStage3SubText;

        if (_prepratoryModel!.value!.isPrepratoryStarted == false) {
          // stageData[5].btn1Name = "Prep Plan";
          stageData[5].btn1Name = null;
          stageData[5].btn2Name = null;
        } else {
          stageData[5].btn1Name = null;
          // stageData[5].btn1Name = "Prep";
          stageData[5].subTitle = prepStage2SubText;
          stageData[5].btn2Color = newCurrentStageButtonColor.withOpacity(0.6);
        }

        stageData[3].subTitle = stageCompletedSubText;
        stageData[3].btn1Name = null;

        if (stage == "shipping_delivered") {
          stageData[5].btn1Name = null;
        }

        break;
      case 'meal_plan_completed':
        stageData[0].subTitle = stageCompletedSubText;
        stageData[1].subTitle = stageCompletedSubText;
        stageData[3].subTitle = stageCompletedSubText;

        if (isMrRead != null && isMrRead == "0") {
          current = 5;
        } else if (isMrRead != null && isMrRead == "1") {
          current = 6;
        }
        // current = 6;
        stageData[1].btn1Name = "View History";
        stageData[2].btn1Name = "View User Reports";
        stageData[2].subTitle = requestedReportStage3SubText;
        // stageData[3].btn1Name = "Status";
        // stageData[3].subTitle = consultationStage3SubText;

        // if (_prepratoryModel!.value!.isPrepratoryStarted == false) {
        //   stageData[5].btn1Name = "Start Prep";
        // }

        stageData[5].subTitle = prepStage2SubText;
        stageData[5].btn2Color = newCurrentStageButtonColor;
        stageData[5].btn2Name = "Ship Now";

        break;

      case 'shipping_packed':
        current = 6;
        stageData[0].subTitle = stageCompletedSubText;
        stageData[1].subTitle = stageCompletedSubText;
        stageData[3].subTitle = stageCompletedSubText;

        stageData[1].btn1Name = "View History";
        stageData[2].btn1Name = "View User Reports";
        stageData[2].subTitle = requestedReportStage3SubText;

        // stageData[3].btn1Name = "Status";
        // stageData[3].subTitle = consultationStage3SubText;

        stageData[5].title = "Kit Under Process";
        final _consultationHistory =
            _gutDataModel!.historyWithMrValue!.consultationHistory;
        stageData[5].subTitle =
            "$shippingProcess1 ${_consultationHistory?.shippingDeliveryDate}." +
                '\n' +
                shippingProcess2;

        // stageData[5].subTitle = prepStage3SubText;
        stageData[5].btn2Color = newCurrentStageButtonColor;
        stageData[5].btn2Name = "Track Kit";

        break;
      case 'shipping_paused':
        current = 6;
        stageData[0].subTitle = stageCompletedSubText;
        stageData[1].subTitle = stageCompletedSubText;
        stageData[3].subTitle = stageCompletedSubText;

        stageData[1].btn1Name = "View History";
        stageData[2].btn1Name = "View User Reports";
        stageData[2].subTitle = requestedReportStage3SubText;

        // stageData[3].btn1Name = "Status";
        // stageData[3].subTitle = consultationStage3SubText;

        stageData[5].title = "Kit Under Process";
        final _consultationHistory =
            _gutDataModel!.historyWithMrValue!.consultationHistory;
        stageData[5].subTitle =
            "$shippingProcess1 ${_consultationHistory?.shippingDeliveryDate}." +
                '\n' +
                shippingProcess2;

        // stageData[5].subTitle = prepStage3SubText;
        stageData[5].btn2Color = newCurrentStageButtonColor;
        stageData[5].btn2Name = "Track Kit";

        break;
      case 'shipping_approved':
        current = 6;
        stageData[0].subTitle = stageCompletedSubText;
        stageData[1].subTitle = stageCompletedSubText;
        stageData[3].subTitle = stageCompletedSubText;

        stageData[1].btn1Name = "View History";
        stageData[2].btn1Name = "View User Reports";
        stageData[2].subTitle = requestedReportStage3SubText;

        // stageData[3].btn1Name = "Status";
        // stageData[3].subTitle = consultationStage3SubText;

        stageData[5].title = "Kit Under Process";
        final _consultationHistory =
            _gutDataModel!.historyWithMrValue!.consultationHistory;
        stageData[5].subTitle =
            "$shippingProcess1 ${_consultationHistory?.shippingDeliveryDate}." +
                '\n' +
                shippingProcess2;

        // stageData[5].subTitle = prepStage3SubText;
        stageData[5].btn2Color = newCurrentStageButtonColor;
        stageData[5].btn2Name = "Track Kit";

        break;
      case 'shipping_delivered':
        current = 7;
        stageData[0].subTitle = stageCompletedSubText;
        stageData[1].subTitle = stageCompletedSubText;
        stageData[3].subTitle = stageCompletedSubText;

        stageData[1].btn1Name = "View History";
        stageData[2].btn1Name = "View User Reports";
        stageData[2].subTitle = requestedReportStage3SubText;

        // stageData[3].btn1Name = "Status";
        // stageData[3].subTitle = consultationStage3SubText;

        stageData[5].title = "Kit Under Process";

        // final _consultationHistory = _gutDataModel!.historyWithMrValue!.consultationHistory;
        // stageData[5].subTitle = "$shippingProcess1${_consultationHistory?.shippingDeliveryDate}" + '\n' + shippingProcess2;

        stageData[5].btn1Name = null;
        // stageData[5].subTitle = prepStage3SubText;
        stageData[5].btn2Color = newCurrentStageButtonColor;
        stageData[5].btn2Name = "Track Kit";

        if (_prepratoryModel!.value!.isPrepratoryStarted == false) {
          stageData[6].btn1Name = "Start Prep";
        } else if (_prepratoryModel!.value!.isPrepratoryStarted == true) {
          stageData[6].btn1Name = "Prep";
        }
        stageData[6].btn2Name = null;
        // stageData[6].btn2Name = "Start Program";
        stageData[6].btn1Color = newCurrentStageButtonColor;
        stageData[6].btn2Color = newCurrentStageButtonColor.withOpacity(0.6);

        break;
      case 'start_program':
        current = 7;

        stageData[0].subTitle = stageCompletedSubText;
        stageData[1].subTitle = stageCompletedSubText;
        stageData[3].subTitle = stageCompletedSubText;
        stageData[5].subTitle = stageCompletedSubText;

        stageData[1].btn1Name = "View History";
        stageData[2].btn1Name = "View User Reports";
        stageData[2].subTitle = requestedReportStage3SubText;

        // stageData[3].btn1Name = "Status";
        // stageData[3].subTitle = consultationStage3SubText;

        stageData[5].btn1Name = null;

        stageData[5].btn2Color = null;

        if (_prepratoryModel!.value!.isPrepCompleted == true) {
          stageData[6].btn1Name = null;
          stageData[6].btn2Name = "Prep Tracker";
          stageData[6].btn2Color = newCurrentStageButtonColor;
          stageData[6].subTitle = prepTrackerText;
        }

        _pref!.setBool(AppConfig.isPrepTrackerCompleted,
            _prepratoryModel!.value!.isPrepTrackerCompleted ?? false);

        if (_prepratoryModel!.value!.isPrepTrackerCompleted == true) {
          stageData[6].btn1Name = null;
          stageData[6].btn2Name = "Start Program";
          stageData[6].btn2Color = newCurrentStageButtonColor;
          stageData[6].subTitle = mealStartText;
        }

        print(
            "_gutProgramModel!.value!.startProgram != '0': ${_gutProgramModel!.value!.startProgram != '0'}");

        print(
            "_gutProgramModel!.value!.isDetoxCompleted != '1': ${_gutProgramModel!.value!.isDetoxCompleted != '1'}");

        print(_gutProgramModel!.value!.isDetoxCompleted);

        /// start program text will come 1st time
        /// once started start day1, day2, day3......
        if (_gutProgramModel!.value!.startProgram == '1' &&
            _gutProgramModel!.value!.isDetoxCompleted != '1' &&
            _gutProgramModel!.value!.isDetoxCompleted != 'null') {
          final currentday = _gutProgramModel?.value?.mealCurrentDay;
          stageData[6].btn1Name = (currentday == "0" || currentday == "null")
              ? "Detox Plan"
              : "Day $currentday of Detox";
          stageData[6].btn2Name = null;
          stageData[6].subTitle = afterStartProgramText;
        }

        // healing phase
        if (_gutProgramModel!.value!.isDetoxCompleted == "1" &&
            _gutProgramModel!.value!.healingStartProgram != "1") {
          print('callinggg');
          // stageData[6].btn1Name = "Day 1 of Healing";
          stageData[6].btn1Name = "Healing Plan";
          stageData[6].btn2Name = null;
          stageData[6].subTitle = afterStartProgramText;
        }

        if (_gutProgramModel!.value!.healingStartProgram == '1' &&
            _gutProgramModel!.value!.isDetoxCompleted == "1") {
          print("this also called");
          final currentday = _gutProgramModel?.value?.healingCurrentDay;
          stageData[6].btn1Name = (currentday == "0" || currentday == "null")
              ? "Healing Plan"
              : "Day $currentday of Healing";
          stageData[6].btn2Name = null;
          stageData[6].subTitle = afterStartProgramText;
        }

        if (_gutProgramModel!.value!.startProgram == '1' &&
            _gutProgramModel!.value!.healingStartProgram != '1') {
          isProgress = true;
        } else {
          isProgress = false;
        }

        // if (_gutProgramModel!.value!.isHealingCompleted == '1'){
        //   print("this also called");
        //   stageData[6].btn1Name = "Start Nourish";
        //   stageData[6].btn2Name = null;
        //   stageData[6].subTitle = mealTransText;
        // }

        break;
      case 'trans_program':
        stageData[0].subTitle = stageCompletedSubText;
        stageData[1].subTitle = stageCompletedSubText;
        stageData[3].subTitle = stageCompletedSubText;
        stageData[5].subTitle = stageCompletedSubText;

        print("case : trans_program");
        if (_prepratoryModel!.value!.isPrepTrackerCompleted != null &&
            _prepratoryModel!.value!.isPrepTrackerCompleted == true) {
          current = 7;

          final dayNumber = _transModel?.value?.currentDay ?? '';

          if (_transModel!.value!.isTransMealStarted == false) {
            stageData[6].btn1Name = "Start Nourish";
            stageData[6].subTitle = mealTransText;
          } else {
            stageData[6].btn1Name = (dayNumber == "0" || dayNumber == "")
                ? "Nourish Plan"
                : "Day $dayNumber of Nourish";
            stageData[6].subTitle = afterStartProgramText;
          }
          stageData[6].btn2Name = null;
        }
        // else {
        //   current = 6;
        //   stageData[5].btn1Name = "Submit Prep Tracker";
        // }
        stageData[1].btn1Name = "View History";
        stageData[2].btn1Name = "View User Reports";
        stageData[2].subTitle = requestedReportStage3SubText;

        // stageData[3].btn1Name = "Status";
        // stageData[3].subTitle = consultationStage3SubText;

        stageData[5].btn1Name = null;

        stageData[5].btn2Color = null;

        break;
      case 'post_program':
        print("post pro");
        current = 8;
        stageData[0].subTitle = stageCompletedSubText;
        stageData[1].subTitle = stageCompletedSubText;
        stageData[3].subTitle = stageCompletedSubText;
        stageData[5].subTitle = stageCompletedSubText;
        stageData[6].subTitle = stageCompletedSubText;

        stageData[1].btn1Name = "View History";
        stageData[2].btn1Name = "View User Reports";
        stageData[2].subTitle = requestedReportStage3SubText;

        // stageData[3].btn1Name = "Status";
        // stageData[3].subTitle = consultationStage3SubText;

        stageData[6].btn1Name = "Completed";
        stageData[6].btn1Color = newCompletedStageBtnColor;

        print(
            "_gutPostProgramModel!.isProgramFeedbackSubmitted: ${_gutPostProgramModel!.isProgramFeedbackSubmitted}");
        if (_gutPostProgramModel!.isProgramFeedbackSubmitted != "1") {
          stageData[7].btn2Color = newCurrentStageButtonColor.withOpacity(0.6);
        } else {
          stageData[7].btn1Name = null;
          stageData[7].btn2Color = newCurrentStageButtonColor;
          stageData[7].subTitle = PpcScheduleText;
        }

        stageData[5].btn2Color = null;
        stageData[5].btn1Name = null;

        break;
      case 'post_appointment_booked':
        stageData[0].subTitle = stageCompletedSubText;
        stageData[1].subTitle = stageCompletedSubText;
        stageData[3].subTitle = stageCompletedSubText;
        stageData[5].subTitle = stageCompletedSubText;
        stageData[6].subTitle = stageCompletedSubText;

        current = 8;
        stageData[1].btn1Name = "View History";
        stageData[2].btn1Name = "View User Reports";
        stageData[2].subTitle = requestedReportStage3SubText;

        // stageData[3].btn1Name = "Status";
        // stageData[3].subTitle = consultationStage3SubText;
        stageData[4].btn1Name = "View MR";

        stageData[5].btn1Name = "Completed";

        stageData[6].btn1Name = "Completed";
        stageData[6].btn1Color = newCompletedStageBtnColor;

        stageData[7].btn1Name = "Join";
        stageData[7].btn2Name = "Reschedule";

        stageData[5].btn2Color = null;
        stageData[5].btn1Name = null;

        final slotDate = _postConsultationAppointment!.value!.date!;
        final slotTime = _postConsultationAppointment!.value!.slotStartTime!;

        final curTime = DateTime.now();
        var res = DateFormat("yyyy-MM-dd HH:mm:ss")
            .parse("${slotDate} ${slotTime}:00");

        stageData[7].subTitle =
            "Your consultation has been booked for $slotDate $slotTime.\n" +
                PpcBookedText;

        if (res.difference(curTime).inMinutes > 5 ||
            res.difference(curTime).inMinutes < -15) {
          stageData[7].btn1Color = newCurrentStageButtonColor.withOpacity(0.6);

          if (res.difference(curTime).inMinutes < -15) {
            stageData[7].subTitle =
                "You missed your scheduled slot at $slotDate:$slotTime";
          }
        } else {
          stageData[7].btn1Color = newCurrentStageButtonColor;
          stageData[7].subTitle =
              "Your consultation has been booked for $slotDate $slotTime.\n" +
                  PpcBookedText;
        }

        break;
      case 'post_appointment_reschedule':
        stageData[0].subTitle = stageCompletedSubText;
        stageData[1].subTitle = stageCompletedSubText;
        stageData[3].subTitle = stageCompletedSubText;
        stageData[5].subTitle = stageCompletedSubText;
        stageData[6].subTitle = stageCompletedSubText;

        current = 8;
        stageData[1].btn1Name = "View History";
        stageData[2].btn1Name = "View User Reports";
        stageData[2].subTitle = requestedReportStage3SubText;

        // stageData[3].btn1Name = "Status";
        // stageData[3].subTitle = consultationStage3SubText;
        stageData[4].btn1Name = "View MR";

        stageData[5].btn1Name = null;

        stageData[6].btn1Name = "Completed";
        stageData[6].btn1Color = newCompletedStageBtnColor;

        stageData[7].btn1Name = null;
        stageData[7].btn2Name = "Reschedule";

        break;
      case 'post_appointment_done':
        stageData[0].subTitle = stageCompletedSubText;
        stageData[1].subTitle = stageCompletedSubText;
        stageData[3].subTitle = stageCompletedSubText;
        stageData[5].subTitle = stageCompletedSubText;
        stageData[6].subTitle = stageCompletedSubText;
        // stageData[7].subTitle = stageCompletedSubText;

        current = 8;

        stageData[1].btn1Name = "View History";
        stageData[2].btn1Name = "View User Reports";
        stageData[2].subTitle = requestedReportStage3SubText;

        stageData[4].btn1Name = "View MR";

        stageData[6].btn1Name = "Completed";
        stageData[6].btn1Color = newCompletedStageBtnColor;

        stageData[7].btn1Name = null;
        stageData[7].btn2Name = null;
        stageData[7].subTitle = ppcAfterConsultationText;

        stageData[5].btn1Name = null;

        stageData[5].btn2Color = null;

        break;
      case 'gmg_submitted':
        stageData[0].subTitle = stageCompletedSubText;
        stageData[1].subTitle = stageCompletedSubText;
        stageData[3].subTitle = stageCompletedSubText;
        stageData[5].subTitle = stageCompletedSubText;
        stageData[6].subTitle = stageCompletedSubText;
        stageData[7].subTitle = stageCompletedSubText;

        current = 9;
        stageData[1].btn1Name = "View History";
        stageData[2].btn1Name = "View User Reports";
        stageData[2].subTitle = requestedReportStage3SubText;

        // stageData[3].btn1Name = "Status";
        // stageData[3].subTitle = consultationStage3SubText;
        stageData[4].btn1Name = "View MR";

        stageData[6].btn1Name = "Completed";
        stageData[6].btn1Color = newCompletedStageBtnColor;

        stageData[5].btn2Color = null;
        stageData[5].btn1Name = null;

        stageData[7].btn1Name = null;
        stageData[7].btn2Name = null;

        break;
      case 'protocol_guide':
        print("Protcol guide called");
        stageData[0].subTitle = stageCompletedSubText;
        stageData[1].subTitle = stageCompletedSubText;
        stageData[3].subTitle = stageCompletedSubText;
        stageData[5].subTitle = stageCompletedSubText;
        stageData[6].subTitle = stageCompletedSubText;
        stageData[7].subTitle = stageCompletedSubText;

        current = 9;
        stageData[1].btn1Name = "View History";
        stageData[2].btn1Name = "View User Reports";
        stageData[2].subTitle = requestedReportStage3SubText;

        // stageData[3].btn1Name = "Status";
        // stageData[3].subTitle = consultationStage3SubText;
        stageData[4].btn1Name = "View MR";

        stageData[6].btn1Name = "Completed";
        stageData[6].btn1Color = newCompletedStageBtnColor;

        stageData[5].btn2Color = null;
        stageData[5].btn1Name = null;

        stageData[7].btn1Name = null;
        stageData[7].btn2Name = null;

        break;
    }
  }

  /// kept 3 buttons on each card
  /// buttonId willgive 1,2,3 onClick of each buttons respectively
  /// based on the buttonId we r adding the click events
  /// type will gives the clicked card stage
  handleButtonOnTapByType(StageType type, int buttonId) {
    print(type);
    switch (type) {
      case StageType.evaluation:
        goToScreen(EvaluationGetDetails());
        break;
      //******* Medical consultation stage Card 2 ******************
      case StageType.med_consultation:
        print("Medical consultation ${buttonId} $consultationStage");
        if (buttonId == 1) {
          switch (consultationStage) {
            case 'evaluation_done':
              goToScreen(DoctorCalenderTimeScreen());
              break;
            case 'pending':
              goToScreen(DoctorCalenderTimeScreen());
              break;
            case 'appointment_booked':
              final model = _getAppointmentDetailsModel;
              _pref!.setString(
                  AppConfig.appointmentId, model?.value?.id.toString() ?? '');
              final curTime = DateTime.now();
              var res = DateFormat("yyyy-MM-dd HH:mm:ss").parse(
                  "${model!.value!.date!} ${model.value!.slotStartTime!}:00");

              /// join button click will work before 5 min to 15 min
              /// after 15min join button will not work
              if (res.difference(curTime).inMinutes > 5 ||
                  res.difference(curTime).inMinutes < -15) {
              } else {
                goToScreen(DoctorSlotsDetailsScreen(
                  bookingDate: model.value!.date!,
                  bookingTime: model.value!.slotStartTime!,
                  dashboardValueMap: model.value!.toJson(),
                  isFromDashboard: true,
                ));
              }

              break;
            case 'consultation_reschedule':
              AppConfig().showSnackbar(context, "Please Reschedule Appointment",
                  isError: true);
              break;
            case 'consultation_done':
              final _consultationHistory =
                  _gutDataModel!.historyWithMrValue!.consultationHistory;
              goToScreen(ConsultationHistoryScreen(
                consultationHistory: _consultationHistory,
              ));
              break;
            // goToScreen(const ConsultationSuccess());
            // break;
            case 'consultation_accepted':
              final _consultationHistory =
                  _gutDataModel!.historyWithMrValue!.consultationHistory;
              goToScreen(ConsultationHistoryScreen(
                consultationHistory: _consultationHistory,
              ));
              break;
            // goToScreen(const ConsultationSuccess());
            // break;
            case 'consultation_waiting':
              final _consultationHistory =
                  _gutDataModel!.historyWithMrValue!.consultationHistory;
              goToScreen(ConsultationHistoryScreen(
                consultationHistory: _consultationHistory,
              ));
              break;
            case 'consultation_rejected':
              final _consultationHistory =
                  _gutDataModel!.historyWithMrValue!.consultationHistory;
              goToScreen(ConsultationHistoryScreen(
                consultationHistory: _consultationHistory,
              ));
              break;
            // goToScreen(ConsultationRejected(
            //   reason: _gutDataModel?.rejectedCase?.reason ?? '',
            // ));
            // break;
            case 'check_user_reports':
              //   goToScreen(const ConsultationSuccess());
              final _consultationHistory =
                  _gutDataModel!.historyWithMrValue!.consultationHistory;
              goToScreen(ConsultationHistoryScreen(
                consultationHistory: _consultationHistory,
              ));
              break;
            case 'report_upload':
              // show history screen
              final _consultationHistory =
                  _gutDataModel!.historyWithMrValue!.consultationHistory;
              goToScreen(ConsultationHistoryScreen(
                consultationHistory: _consultationHistory,
              ));
              break;
          }
        } else {
          print(consultationStage);
          switch (consultationStage) {
            case 'consultation_reschedule':
              final model = _getAppointmentDetailsModel;

              print(model!.value!.date);
              List<String> doctorNames = [];
              String? doctorName;
              String? doctorImage;

              model.value?.teamMember?.forEach((element) {
                if (element.user != null) {
                  if (element.user!.roleId == "2") {
                    doctorNames.add('Dr. ${element.user!.name}' ?? '');
                    doctorName = 'Dr. ${element.user!.name}';
                    doctorImage = element.user?.profile ?? '';
                  }
                }
              });

              print(model.value!.doctor!.toJson());

              goToScreen(DoctorCalenderTimeScreen(
                isReschedule: true,
                prevBookingDate: model.value!.date,
                prevBookingTime: model.value!.appointmentStartTime,
                doctorDetails: model.value!.doctor,
                doctorName: doctorName,
                doctorPic: doctorImage,
              ));
              break;
            case 'appointment_booked':
              final model = _getAppointmentDetailsModel;

              print(model!.value!.date);
              List<String> doctorNames = [];
              String? doctorName;
              String? doctorImage;

              model.value?.teamMember?.forEach((element) {
                if (element.user != null) {
                  if (element.user!.roleId == "2") {
                    doctorNames.add('Dr. ${element.user!.name}' ?? '');
                    doctorName = 'Dr. ${element.user!.name}';
                    doctorImage = element.user?.profile ?? '';
                  }
                }
              });

              // add this before calling calendertimescreen for reschedule
              _pref!.setString(AppConfig.appointmentId, '');
              goToScreen(
                DoctorCalenderTimeScreen(
                  isReschedule: true,
                  prevBookingDate: model.value!.date,
                  prevBookingTime: model.value!.appointmentStartTime,
                  doctorDetails: model.value!.doctor,
                  doctorName: doctorName,
                  doctorPic: doctorImage,
                ),
              );
              break;
            default:
              AppConfig().showSnackbar(context, "Can't access Locked Stage",
                  isError: true);
          }
        }
        break;
      //******* End Medical consultation stage card 2 ******************

      //******* Requested Report stage Card3 ******************

      case StageType.requested_report:
        // print(consultationStage);
        switch (consultationStage) {
          case 'consultation_waiting':
            goToScreen(UploadFiles());
            break;
          case 'check_user_reports':
            goToScreen(CheckUserReportsScreen());
            // goToScreen(UploadFiles(isFromSettings: true,));

            break;
          case 'consultation_accepted':
            goToScreen(UploadFiles(
              isFromSettings: true,
            ));
            break;
          case 'report_upload':
            // new ui need to add here
            goToScreen(UploadFiles(
              isFromSettings: true,
            ));

          // // show history screen
          //   final _consultationHistory = _gutDataModel!.historyWithMrValue!.consultationHistory;
          //   goToScreen(ConsultationHistoryScreen(consultationHistory: _consultationHistory,));
          //   break;
        }
        break;
      //******* End Requested Report stage Card3 ******************

      // ****** there is no buttons in Analysis stage card4 *********

      //******* Medical Report stage Card5******************

      case StageType.medical_report:
        switch (consultationStage) {
          case 'consultation_rejected':
            goToScreen(MedicalReportScreen(
              pdfLink:
                  _gutDataModel?.rejectedCase?.historyWithMrValue?.mr ?? '',
            ));
            break;
          case 'report_upload':
            // print(_gutDataModel!.toJson());
            // print(_gutDataModel!.value);
            // goToScreen(goToScreen(UploadFiles()));
            goToScreen(MedicalReportScreen(
              isMrRead: isMrRead ?? '1',
              pdfLink: _gutDataModel!.historyWithMrValue!.mr!,
            ));
            break;
        }
        break;
      //*******End Medical Report stage Card5******************

      //******* Kit Under Process stage Card6 ******************

      case StageType.prep_meal:
        if (buttonId == 1) {
          showPrepratoryMealScreen(isFromPrepCard: true);
        } else {
          if (shippingStage != null && shippingStage!.isNotEmpty) {
            if (shippingStage == 'meal_plan_completed') {
              Navigator.of(context)
                  .push(
                    MaterialPageRoute(
                      builder: (context) => CookKitTracking(
                        currentStage: shippingStage ?? '',
                        isForeign: '',
                      ),
                    ),
                  )
                  .then((value) => reloadUI());
            } else if (_shippingApprovedModel != null) {
              print("else if");
              Navigator.of(context)
                  .push(
                    MaterialPageRoute(
                      builder: (context) => CookKitTracking(
                        awb_number:
                            _shippingApprovedModel?.value?.awbCode ?? '',
                        currentStage: shippingStage!,
                        isForeign: '',
                      ),
                    ),
                  )
                  .then((value) => reloadUI());
            } else {
              Navigator.of(context)
                  .push(
                    MaterialPageRoute(
                      builder: (context) => CookKitTracking(
                        currentStage: shippingStage ?? '',
                        isForeign: '',
                      ),
                    ),
                  )
                  .then((value) => reloadUI());
            }
          } else {
            AppConfig().showSnackbar(context, "Can't access Locked Stage",
                isError: true);
          }
        }
        break;

      //******* End Kit Under Process stage Card6 ******************

      //******* Gut Reset Program(Prep, detox,healing, Nourish) stage Card7 ******************

      case StageType.normal_meal:
        if (buttonId == 1) {
          if (shippingStage == "shipping_delivered" &&
              _prepratoryModel!.value!.isPrepTrackerCompleted == false) {
            return showPrepratoryMealScreen();
          }
          if (transStage != null && transStage!.isNotEmpty) {
            // showProgramScreen();
            return showTransitionMealScreen();
          } else if (programOptionStage != null &&
              programOptionStage!.isNotEmpty &&
              (_prepratoryModel!.value!.isPrepTrackerCompleted != null &&
                  _prepratoryModel!.value!.isPrepTrackerCompleted == true)) {
            print("called");
            return showProgramScreen();
          } else {
            AppConfig().showSnackbar(context, "Can't access Locked Stage",
                isError: true);
          }
        } else {
          if (shippingStage == "shipping_delivered" &&
              _prepratoryModel!.value!.isPrepTrackerCompleted == false) {
            return showPrepratoryMealScreen();
          } else if (programOptionStage != null &&
              programOptionStage!.isNotEmpty &&
              (_prepratoryModel!.value!.isPrepTrackerCompleted != null &&
                  _prepratoryModel!.value!.isPrepTrackerCompleted == true)) {
            print("called");
            return showProgramScreen();
          }
        }
        break;
      //******* Gut Reset Program(Prep, detox,healing, Nourish) stage Card7 ******************

      //******* Post program Consultation(with Feedback) stage Card8 ******************

      case StageType.post_consultation:
        switch (postProgramStage) {
          case 'post_program':
            if (buttonId == 1) {
              if (postProgramStage == "post_program") {
                if (_gutPostProgramModel!.isProgramFeedbackSubmitted == "1") {
                  AppConfig()
                      .showSnackbar(context, "Feedback Already Submitted");
                } else {
                  goToScreen(MedicalFeedbackForm());
                }
              } else {
                // goToScreen(FinalFeedbackForm());

                AppConfig().showSnackbar(context, "Can't access Locked Stage",
                    isError: true);
              }
            } else {
              if (_gutPostProgramModel!.isProgramFeedbackSubmitted == "1") {
                Navigator.of(context)
                    .push(
                      MaterialPageRoute(
                          builder: (context) => DoctorCalenderTimeScreen(
                                isPostProgram: true,
                              )
                          // PostProgramScreen(postProgramStage: postProgramStage,),
                          ),
                    )
                    .then((value) => reloadUI());
              } else {
                AppConfig().showSnackbar(
                    context, "Please complete the Feedback",
                    isError: true);
              }
            }

            break;
          case 'check_user_reports':
            goToScreen(CheckUserReportsScreen());
            break;
          case 'post_appointment_booked':
            if (buttonId == 1) {
              final curTime = DateTime.now();
              final bookingDate = _postConsultationAppointment!.value!.date!;
              final bookingTime =
                  _postConsultationAppointment!.value!.slotStartTime!;
              var res = DateFormat("yyyy-MM-dd HH:mm:ss")
                  .parse("${bookingDate} ${bookingTime!}:00");

              if (res.difference(curTime).inMinutes > 5 ||
                  res.difference(curTime).inMinutes < -15) {
              } else {
                Navigator.of(context)
                    .push(
                      MaterialPageRoute(
                          builder: (context) => DoctorSlotsDetailsScreen(
                                bookingDate:
                                    _postConsultationAppointment!.value!.date!,
                                bookingTime: _postConsultationAppointment!
                                    .value!.slotStartTime!,
                                isPostProgram: true,
                                dashboardValueMap: _postConsultationAppointment!
                                    .value!
                                    .toJson(),
                              )
                          // PostProgramScreen(postProgramStage: postProgramStage,
                          //   consultationData: _postConsultationAppointment,),
                          ),
                    )
                    .then((value) => reloadUI());
              }
            } else {
              final model = _postConsultationAppointment;
              print(model!.value!.date);
              List<String> doctorNames = [];
              String? doctorName;
              String? doctorImage;

              model.value?.teamMember?.forEach((element) {
                if (element.user != null) {
                  if (element.user!.roleId == "2") {
                    doctorNames.add('Dr. ${element.user!.name}' ?? '');
                    doctorName = 'Dr. ${element.user!.name}';
                    doctorImage = element.user?.profile ?? '';
                  }
                }
              });

              // add this before calling calendertimescreen for reschedule
              // _pref!.setString(AppConfig.appointmentId , '');
              goToScreen(DoctorCalenderTimeScreen(
                isReschedule: true,
                isPostProgram: true,
                prevBookingDate: model.value!.date,
                prevBookingTime: model.value!.appointmentStartTime,
                doctorDetails: model.value!.doctor,
                doctorName: doctorName,
                doctorPic: doctorImage,
              ));
            }
            break;
          case 'post_appointment_done':
            break;
          case 'post_appointment_reschedule':
            if (buttonId == 1) {
              //none
              AppConfig().showSnackbar(context, "Can't access Locked Stage",
                  isError: true);
            } else if (buttonId == 2) {
              final model = _postConsultationAppointment;
              print(model);
              // if(model.value != null){
              //   print(model!.value!.date);
              // }
              List<String> doctorNames = [];
              String? doctorName;
              String? doctorImage;

              model?.value?.teamMember?.forEach((element) {
                if (element.user != null) {
                  if (element.user!.roleId == "2") {
                    doctorNames.add('Dr. ${element.user!.name}' ?? '');
                    doctorName = 'Dr. ${element.user!.name}';
                    doctorImage = element.user?.profile ?? '';
                  }
                }
              });

              _pref!.setString(
                  AppConfig.appointmentId, model?.value?.id.toString() ?? '');

              // add this before calling calendertimescreen for reschedule
              // _pref!.setString(AppConfig.appointmentId , '');
              goToScreen(DoctorCalenderTimeScreen(
                isReschedule: true,
                isPostProgram: true,
                prevBookingDate: model?.value!.date,
                prevBookingTime: model?.value!.appointmentStartTime,
                doctorDetails: model?.value!.doctor,
                doctorName: doctorName,
                doctorPic: doctorImage,
              ));
            }
            break;
        }
        break;
      //******* End Post program Consultation(with Feedback) stage Card8 ******************

      //******* GMG stage Card9 ******************
      // showing gmg and wnd report
      case StageType.gmg:
        if (buttonId == 1) {
          if (postProgramStage == "protocol_guide" ||
              postProgramStage == 'gmg_submitted') {
            if (_postConsultationAppointment!.value != null) {
              if (_postConsultationAppointment!.value!.gmgPdfUrl != null &&
                  _postConsultationAppointment!.value!.gmgPdfUrl!.isNotEmpty) {
                goToScreen(ProtocolGuideDetails(
                  pdfLink: _postConsultationAppointment!.value!.gmgPdfUrl!,
                  heading: "GMG",
                  headCircleIcon: bsHeadPinIcon,
                  isSheetCloseNeeded: true,
                ));
              } else {
                AppConfig()
                    .showSnackbar(context, "GMG Url is Empty", isError: true);
              }
            }
          } else {
            // goToScreen(FinalFeedbackForm());

            AppConfig().showSnackbar(context, "Can't access Locked Stage",
                isError: true);
          }
        } else if (buttonId == 2) {
          if (postProgramStage == "protocol_guide" ||
              postProgramStage == 'gmg_submitted') {
            if (_postConsultationAppointment!.value != null) {
              if (_postConsultationAppointment!.value!.programEndReportUser !=
                      null &&
                  _postConsultationAppointment!
                      .value!.programEndReportUser!.isNotEmpty) {
                goToScreen(ProtocolGuideDetails(
                  pdfLink: _postConsultationAppointment!
                      .value!.programEndReportUser!,
                  heading: "User EndReport",
                  headCircleIcon: bsHeadPinIcon,
                  isSheetCloseNeeded: true,
                ));
              } else {
                AppConfig().showSnackbar(context, "User EndReport is Empty",
                    isError: true);
              }
            }
          } else {
            // goToScreen(FinalFeedbackForm());

            AppConfig().showSnackbar(context, "Can't access Locked Stage",
                isError: true);
          }
        } else {
          showPostProgramScreen();
        }
        break;
      case StageType.analysis:
        // TODO: Handle this case.
        print(consultationStage);
        if (buttonId == 1) {
          switch (consultationStage) {
            case 'consultation_accepted':
              final _consultationHistory =
                  _gutDataModel!.historyWithMrValue!.consultationHistory;
              goToScreen(ConsultationHistoryScreen(
                consultationHistory: _consultationHistory,
                stageType: type,
              ));
              break;
            // goToScreen(const ConsultationSuccess());
            // break;
            case 'consultation_waiting':
              final _consultationHistory =
                  _gutDataModel!.historyWithMrValue!.consultationHistory;
              goToScreen(ConsultationHistoryScreen(
                consultationHistory: _consultationHistory,
              ));
              break;
            case 'consultation_rejected':
              final _consultationHistory =
                  _gutDataModel!.historyWithMrValue!.consultationHistory;
              goToScreen(ConsultationHistoryScreen(
                consultationHistory: _consultationHistory,
              ));
              break;
            // goToScreen(ConsultationRejected(
            //   reason: _gutDataModel?.rejectedCase?.reason ?? '',
            // ));
            // break;
            case 'check_user_reports':
              //   goToScreen(const ConsultationSuccess());
              final _consultationHistory =
                  _gutDataModel!.historyWithMrValue!.consultationHistory;
              goToScreen(ConsultationHistoryScreen(
                consultationHistory: _consultationHistory,
              ));
              break;
            case 'report_upload':
              // show history screen
              final _consultationHistory =
                  _gutDataModel!.historyWithMrValue!.consultationHistory;
              goToScreen(ConsultationHistoryScreen(
                consultationHistory: _consultationHistory,
              ));
              break;
          }
        }

        break;
    }
  }

  showPrepratoryMealScreen({bool isFromPrepCard = false}) {
    if (_prepratoryModel != null) {
      print(_prepratoryModel!.value!.toJson());
      print("BOOL : ${_prepratoryModel!.value!.isPrepratoryStarted}");

      // slide to program  if not started
      if (_prepratoryModel!.value!.isPrepratoryStarted == false &&
          !isFromPrepCard) {
        Navigator.of(context)
            .push(
              MaterialPageRoute(
                builder: (context) => ProgramPlanScreen(
                  from: ProgramMealType.prepratory.name,
                  videoLink: _prepratoryModel?.value?.startVideo ?? "",
                ),
              ),
            )
            .then((value) => reloadUI());
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => (_prepratoryModel!.value!.isPrepCompleted!)
                  ? const PrepratoryMealCompletedScreen()
                  : CombinedPrepMealTransScreen(stage: 0)),
        ).then((value) => reloadUI());
      }
    }
  }

  /// ProgramPlanScreen-> start program screen
  /// we r showing ProgramPlanScreen when isTransMealStarted is false
  showTransitionMealScreen() {
    if (_transModel != null) {
      if (_transModel!.value!.isTransMealStarted == false) {
        Navigator.of(context)
            .push(
              MaterialPageRoute(
                builder: (context) => ProgramPlanScreen(
                  from: ProgramMealType.transition.name,
                  videoLink: _transModel?.value?.startVideo ?? "",
                ),
              ),
            )
            .then((value) => reloadUI());
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => CombinedPrepMealTransScreen(
                    stage: 3,
                    postProgramStage: postProgramStage,
                  )),
        ).then((value) => reloadUI());
      }
    }
  }

  /// when user click on meal plan if still prep not completed than
  /// in meal slide to start need to show prep form submit
  /// in meal slide to start need to show prep form submit
  /// if already submitted than normal ui
  showProgramScreen() {
    print("func called");
    if (shippingStage == "shipping_delivered" && programOptionStage != null) {
      // to slide to start the program
      if (_gutProgramModel!.value!.recipeVideo != null) {
        _pref!.setString(
            AppConfig().receipeVideoUrl, _gutProgramModel!.value!.recipeVideo!);
      }
      if (_gutProgramModel!.value!.tracker_video_url != null) {
        _pref!.setString(AppConfig().trackerVideoUrl,
            _gutProgramModel!.value!.tracker_video_url!);
      }
      if (_gutProgramModel!.value!.startProgram != '1' ||
          (_gutProgramModel!.value!.healingStartProgram == '0' ||
              _gutProgramModel!.value!.healingStartProgram == 'null' &&
                  _gutProgramModel!.value!.isDetoxCompleted == '1')) {
        Navigator.of(context)
            .push(
              MaterialPageRoute(
                builder: (context) => ProgramPlanScreen(
                  from: (_gutProgramModel!.value!.startProgram == "1" &&
                          _gutProgramModel!.value!.isDetoxCompleted == "1")
                      ? ProgramMealType.healing.name
                      : ProgramMealType.detox.name,
                  // videoLink: _gutProgramModel?.value?.startVideoUrl ?? "",
                  isPrepCompleted: _prepratoryModel!.value!.isPrepCompleted,
                ),
              ),
            )
            .then((value) => reloadUI());
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => CombinedPrepMealTransScreen(
                  stage: (_gutProgramModel!.value!.startProgram == "1" &&
                          _gutProgramModel!.value!.isDetoxCompleted == "1")
                      ? 2
                      : 1)
              // MealPlanScreen(
              // transStage: transStage,
              // receipeVideoLink: _gutProgramModel!.value!.recipeVideo,
              // trackerVideoLink: _gutProgramModel!.value!.tracker_video_url
              // ),
              ),
        ).then((value) => reloadUI());
      }
    } else {
      AppConfig()
          .showSnackbar(context, "program stage not getting", isError: true);
    }
  }

// PPLevelsDemo not using Now
  showPostProgramScreen() {
    if (postProgramStage != null) {
      if (postProgramStage == "protocol_guide") {
        // goToScreen(PPLevelsScreen());
        goToScreen(PPLevelsDemo());
      } else {
        AppConfig()
            .showSnackbar(context, "Can't access Locked Stage", isError: true);
      }
    }
  }
}
