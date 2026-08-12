import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:lottie/lottie.dart';

import '../../../model/combined_meal_model/get_user_yoga_list_model.dart';
import '../../../repository/api_service.dart';
import '../../../repository/program_repository/program_repository.dart';
import '../../../services/program_service/program_service.dart';
import '../../../utils/app_config.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/pdf_view.dart';
import '../../../widgets/widgets.dart';
import '../../combined_meal_plan/meal_plan_portrait_video.dart';

class WebMyYoga extends StatefulWidget {
  const WebMyYoga({Key? key}) : super(key: key);

  @override
  State<WebMyYoga> createState() => _WebMyYogaState();
}

class _WebMyYogaState extends State<WebMyYoga>
    with SingleTickerProviderStateMixin {
  int currentPage = 0;

  final _pref = AppConfig().preferences!;

  List<YogaList> morningList = [];
  List<YogaList> eveningList = [];
  List<YogaList> nightList = [];

  List<YogaList> currentList = [];

  bool showProgress = false;
  int selectedTime = 0;

  final ProgramRepository repository = ProgramRepository(
    apiClient: ApiClient(httpClient: http.Client()),
  );

  late PageController _pageController;

  late AnimationController _floatController;
  late Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();

    _pageController = PageController(
      viewportFraction: 1.0, // 🔥 IMPORTANT
    );

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: 0, end: 10).animate(
      CurvedAnimation(
        parent: _floatController,
        curve: Curves.easeInOut,
      ),
    );

    getProgramData();
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  /// 🔥 API CALL
  Future<void> getProgramData() async {
    setState(() => showProgress = true);

    final result = await ProgramService(repository: repository)
        .getUserYogaListService("${_pref.getInt(AppConfig.userId)}");

    if (result is GetUserYogaListModel) {
      morningList.clear();
      eveningList.clear();
      nightList.clear();

      for (var e in result.data ?? []) {
        if (e.time == "B/W 6-8am") {
          morningList.add(e);
        } else if (e.time == "B/W 6-8pm") {
          eveningList.add(e);
        } else if (e.time == "During Sleep") {
          nightList.add(e);
        }
      }

      setInitialList();
    }

    setState(() => showProgress = false);
  }

  /// 🔥 INITIAL LIST
  void setInitialList() {
    if (morningList.isNotEmpty) {
      selectedTime = 0;
      currentList = morningList;
    } else if (eveningList.isNotEmpty) {
      selectedTime = 1;
      currentList = eveningList;
    } else {
      selectedTime = 2;
      currentList = nightList;
    }

    currentPage = 0;

    /// 🔥 FIX HERE
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
    });

    setState(() {});
  }

  /// 🔥 TAB SWITCH
  void onTimeTapped(int index) {
    setState(() {
      selectedTime = index;

      if (index == 0) {
        currentList = morningList;
      } else if (index == 1) {
        currentList = eveningList;
      } else {
        currentList = nightList;
      }

      currentPage = 0;
    });

    /// 🔥 SAFE CALL
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
    });
  }

  /// 🔥 ARROW
  Widget _arrow({bool isRight = false}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
          )
        ],
      ),
      child: Icon(
        isRight ? Icons.arrow_forward_ios : Icons.arrow_back_ios_new,
        size: 16,
        color: Colors.black54,
      ),
    );
  }

  /// 🔥 TAB UI
  Widget buildTab(String title, int index) {
    bool isSelected = selectedTime == index;

    return GestureDetector(
      onTap: () => onTimeTapped(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.2.h),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 11.dp,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected ? Colors.black : Colors.grey,
          ),
        ),
      ),
    );
  }

  void goToPrevious() {
    if (!_pageController.hasClients) return;

    final newIndex = currentPage - 1;

    if (newIndex >= 0) {
      _pageController.animateToPage(
        newIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void goToNext() {
    if (!_pageController.hasClients) return;

    final newIndex = currentPage + 1;

    if (newIndex < currentList.length) {
      _pageController.animateToPage(
        newIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  /// 🔥 MAIN UI
  Widget yogaUI() {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            /// 🔥 LEFT ARROW
            Expanded(
              flex: 4,
              child: Center(
                child: IgnorePointer(
                  ignoring: currentPage == 0,
                  child: Opacity(
                    opacity: currentPage == 0 ? 0 : 1,
                    child: GestureDetector(
                      onTap: goToPrevious,
                      child: _arrow(),
                    ),
                  ),
                ),
              ),
            ),

            /// 🔥 PAGEVIEW
            Expanded(
              flex: 5,
              child: SizedBox(
                height: 40.h,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: currentList.length,
                  onPageChanged: (index) {
                    setState(() => currentPage = index);
                  },
                  itemBuilder: (_, index) {
                    YogaList lst = currentList[index];

                    final file = (lst.url).split(".").last;
                    String format = file.toString();

                    return Card(
                      color: gWhiteColor,
                      elevation: 6,
                      margin:
                          EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
                      shadowColor: gBlackColor.withAlpha(
                        AlphaHelper.fromOpacity(0.2),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: gGreyColor
                              .withAlpha(AlphaHelper.fromOpacity(0.05)),
                          width: 1,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 1.w, vertical: 3.h),
                        child: Column(
                          children: [
                            /// 🔥 IMAGE (BIG + ELEVATION)
                            Expanded(
                              child: AnimatedBuilder(
                                animation: _floatAnimation,
                                builder: (context, child) {
                                  return Transform.translate(
                                    offset: Offset(0, -_floatAnimation.value),
                                    child: child,
                                  );
                                },
                                child: Stack(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(20),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                Colors.black.withOpacity(0.15),
                                            blurRadius: 15,
                                            offset: const Offset(0, 6),
                                          ),
                                        ],
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(20),
                                        child: Image.network(
                                          "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b",
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),

                                    /// PLAY BUTTON (no animation needed separately)
                                    Positioned(
                                      left: 0,
                                      right: 0,
                                      bottom: 1.h,
                                      child: GestureDetector(
                                        onTap: () async {
                                          if (areAnyTwoParametersNotEmpty(lst.url,
                                              lst.audioOnlyUrl, lst.videoOnlyUrl)) {
                                            showVideoType(lst);
                                          } else {
                                            if (lst.url.isNotEmpty) {
                                              if (format == "pdf") {
                                                print(lst.url);
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) => ReportsPdfViewScreen(
                                                      pdfUrl: lst.url,
                                                      title: lst.name ?? '',
                                                      videoType: "${lst.name}_pdf",
                                                    ),
                                                  ),
                                                );
                                                // if (await canLaunchUrl(
                                                //     Uri.parse(lst.url ?? ''))) {
                                                //   launch(lst.url ?? '');
                                                // } else {
                                                //   // can't launch url, there is some error
                                                //   throw "Could not launch ${lst.url}";
                                                // }
                                              } else {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (context) => MealPlanPortraitVideo(
                                                      videoUrl: lst.url.toString(),
                                                      heading: lst.name.toString(),videoType: lst.name.toString(),
                                                    ),
                                                  ),
                                                );
                                              }
                                            } else if (lst.audioOnlyUrl.isNotEmpty) {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) => MealPlanPortraitVideo(
                                                    videoUrl: lst.audioOnlyUrl.toString(),
                                                    heading: lst.name.toString(),videoType: lst.name.toString(),
                                                  ),
                                                ),
                                              );
                                            } else if (lst.videoOnlyUrl.isNotEmpty) {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) => MealPlanPortraitVideo(
                                                    videoUrl: lst.videoOnlyUrl.toString(),
                                                    heading: lst.name.toString(),videoType: lst.name.toString(),
                                                  ),
                                                ),
                                              );
                                            }
                                          }
                                        },
                                        child: SizedBox(
                                          height: 12.h,
                                          child: Lottie.asset(
                                            'assets/lottie/Animation - 1701175879899.json',
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            SizedBox(height: 1.h),

                            /// 🔥 TITLE
                            Text(
                              lst.name ?? "",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: fontSize13,
                                fontFamily: fontMedium,
                                color: gBlackColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            /// 🔥 RIGHT ARROW
            Expanded(
              flex: 4,
              child: Center(
                child: IgnorePointer(
                  ignoring: currentPage == currentList.length - 1,
                  child: Opacity(
                    opacity: currentPage == currentList.length - 1 ? 0 : 1,
                    child: GestureDetector(
                      onTap: goToNext,
                      child: _arrow(isRight: true),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: 3.h),

        /// 🔥 DOTS
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            currentList.length,
            (index) {
              bool active = currentPage == index;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 6,
                width: active ? 16 : 6,
                decoration: BoxDecoration(
                  color: active ? Colors.red : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  bool areAnyTwoParametersNotEmpty(
      String? param1, String? param2, String? param3) {
    param1 = param1?.trim() ?? '';
    param2 = param2?.trim() ?? '';
    param3 = param3?.trim() ?? '';
    int nonEmptyCount = 0;
    if (param1.isNotEmpty) nonEmptyCount++;
    if (param2.isNotEmpty) nonEmptyCount++;
    if (param3.isNotEmpty) nonEmptyCount++;

    print("count : $nonEmptyCount");

    return nonEmptyCount >= 2;
  }

  showVideoType(YogaList urls) {
    final a = urls.url;

    final file = a.split(".").last;

    String format = file.toString();

    print("video : $format");

    return Get.bottomSheet(
      StatefulBuilder(builder: (context, setstate) {
        return Container(
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: gWhiteColor,
            borderRadius: BorderRadius.circular(10),
          ),
          padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
          child: Wrap(
            children: <Widget>[
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Align(
                  alignment: Alignment.topRight,
                  child: Icon(
                    Icons.close,
                    size: 3.h,
                    color: gBlackColor,
                  ),
                ),
              ),
              Center(
                child: Padding(
                  padding: EdgeInsets.only(top: 1.h, bottom: 1.5.h),
                  child: Text(
                    'Type',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: gBlackColor,
                      fontFamily: kFontBold,
                      fontSize: 18.dp,
                    ),
                  ),
                ),
              ),
              Center(
                child: Text(
                  "Choose how you'd like to play this media",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: gBlackColor,
                    fontFamily: kFontMedium,
                    fontSize: 14.dp,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: 3.h, bottom: 1.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    urls.audioOnlyUrl.isNotEmpty
                        ? buildContainer(Icons.audiotrack_outlined,
                            "Audio only", () {}, 0, setstate)
                        : const SizedBox(),
                    urls.url.isNotEmpty
                        ? buildContainer(Icons.ondemand_video,
                            "Video with\ninstructions", () {}, 1, setstate)
                        : const SizedBox(),
                    urls.videoOnlyUrl.isNotEmpty
                        ? buildContainer(Icons.video_camera_back_outlined,
                            "Video without\ninstructions", () {}, 2, setstate)
                        : const SizedBox(),
                  ],
                ),
              ),
              Center(
                child: IntrinsicWidth(
                  child: GestureDetector(
                    onTap: () async {
                      if (selectedIndex == 0) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => MealPlanPortraitVideo(
                              videoUrl: urls.audioOnlyUrl.toString(),
                              heading: urls.name.toString(),
                              videoType: urls.name.toString(),
                            ),
                          ),
                        );
                      } else if (selectedIndex == 1) {
                        if (format == "pdf") {
                          print(urls.url);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ReportsPdfViewScreen(
                                pdfUrl: urls.url,
                                title: urls.name ?? '',
                                videoType: "${urls.name}_pdf",
                              ),
                            ),
                          );
                          // if (await canLaunchUrl(Uri.parse(urls.url ?? ''))) {
                          //   launch(urls.url ?? '');
                          // } else {
                          //   // can't launch url, there is some error
                          //   throw "Could not launch ${urls.url}";
                          // }
                        } else {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => MealPlanPortraitVideo(
                                videoUrl: urls.url.toString(),
                                heading: urls.name.toString(),
                                videoType: urls.name.toString(),
                              ),
                            ),
                          );
                        }
                      } else if (selectedIndex == 2) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => MealPlanPortraitVideo(
                              videoUrl: urls.videoOnlyUrl.toString(),
                              heading: urls.name.toString(),
                              videoType: urls.name.toString(),
                            ),
                          ),
                        );
                      }
                    },
                    child: Container(
                      margin: EdgeInsets.only(top: 3.h, bottom: 1.h),
                      padding: EdgeInsets.symmetric(
                          vertical: 1.5.h, horizontal: 5.w),
                      decoration: BoxDecoration(
                        color: gsecondaryColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          'Submit',
                          style: TextStyle(
                            fontFamily: eUser().buttonTextFont,
                            color: gWhiteColor,
                            fontSize: eUser().buttonTextSize,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
      isDismissible: false,
    );
  }

  int selectedIndex = -1;

  void onItemTapped(int index, Function setstate) {
    setstate(() {
      selectedIndex = index;
      print("selected : $selectedIndex");
    });
  }

  buildContainer(
      IconData icons, String title, func, int index, Function setstate) {
    bool isSelected = selectedIndex == index;
    return GestureDetector(
      onTap: () => onItemTapped(index, setstate),
      child: Container(
        padding: const EdgeInsets.all(5),
        margin: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: kLineColor.withOpacity(0.3),
        ),
        child: Container(
          height: 10.h,
          width: 17.w,
          // padding: EdgeInsets.symmetric(vertical: 1.5.h, horizontal: 3.w),
          color: isSelected ? gsecondaryColor : gWhiteColor,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icons,
                color: isSelected ? gWhiteColor : gBlackColor,
                size: 3.5.h,
              ),
              SizedBox(
                height: 1.h,
              ),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isSelected ? gWhiteColor : gBlackColor,
                  fontFamily: kFontMedium,
                  fontSize: 10.dp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 1.3.w, vertical: 2.h),
          child: Text(
            "My Yoga's",
            style: TextStyle(
                fontFamily: kFontBold, color: gBlackColor, fontSize: 16.dp),
          ),
        ),
        if (showProgress)
          Expanded(child: Center(child: buildCircularIndicator()))
        else
          Column(
            children: [
              /// TABS
              Center(
                child: Container(
                  padding: EdgeInsets.all(0.5.h),
                  decoration: BoxDecoration(
                    color: gBgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (morningList.isNotEmpty) buildTab("B/W 6-8AM", 0),
                      if (eveningList.isNotEmpty) buildTab("B/W 6-8PM", 1),
                      if (nightList.isNotEmpty) buildTab("DURING SLEEP", 2),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 5.h),

              yogaUI(),
            ],
          ),
      ],
    );
  }
}
