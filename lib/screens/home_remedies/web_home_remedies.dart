import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/utils/navigation_helper.dart';
import 'package:gwc_customer_web/utils/responsive_helper.dart';
import 'package:gwc_customer_web/widgets/app_bar_widgets/common_app_bar_widget.dart';
import 'package:gwc_customer_web/widgets/common_search_bar.dart';
import 'package:gwc_customer_web/widgets/iamge_picker_widget/thumbnail_view.dart';
import 'package:gwc_customer_web/widgets/loading_indicator.dart';
import 'package:provider/provider.dart';

import '../../controllers/providers/home_remedies_provider.dart';
import '../../model/home_remedies_model/home_remedies_model.dart';
import '../../widgets/constants.dart';
import '../../widgets/widgets.dart';
import '../combined_meal_plan/video_player/yoga_video_screen.dart';
import '../new_profile_screens/reports_screens/get_user_reports.dart';
import 'hover_remedy_card.dart';
import 'new_know_more_screen.dart';

class WebHomeRemedies extends StatefulWidget {
  const WebHomeRemedies({Key? key}) : super(key: key);

  @override
  State<WebHomeRemedies> createState() => _WebHomeRemediesState();
}

class _WebHomeRemediesState extends State<WebHomeRemedies>
    with SingleTickerProviderStateMixin {
  int selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<HomeRemediesProvider>();

      provider.fetchHomeRemedies(context);
      provider.fetchUserReports(context);
    });

    loadAsset('placeholder.png');
  }

  ByteData? placeHolderImage;

  void loadAsset(String name) async {
    var data = await rootBundle.load('assets/images/$name');
    setState(() => placeHolderImage = data);
  }

  Icon searchIcon = Icon(
    Icons.search,
    color: gBlackColor,
    size: 2.5.h,
  );

  bool searchItem = false;
  Widget searchBarTitle = const Text('');

  Widget searchBarTitle1 = const Text('');

  TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    final provider = context.watch<HomeRemediesProvider>();

    searchBarTitle = searchItem
        ? buildSearchWidget(provider.allList, responsive)
        : const SizedBox();

    return responsive.isDesktop
        ? Scaffold(
            backgroundColor: gBgColor,
            body: SafeArea(
              child: (provider.isLoading(HomeRemediesLoading.getHomeRemedies) &&
                      provider.isLoading(HomeRemediesLoading.getUserReports))
                  ? const Center(child: LoadingIndicator())
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: Container(
                            margin: EdgeInsets.symmetric(
                                vertical: 2.h, horizontal: 1.5.w),
                            padding: EdgeInsets.only(
                                left: 1.5.w, right: 1.5.w, top: 2.h),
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
                                buildAppBar(
                                  () {
                                    Navigator.pop(context);
                                  },
                                  showLogo: false,
                                  showChild: true,
                                  customAction: true,
                                  child: Text(
                                    "Home Remedies",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: kFontBold,
                                      color: gBlackColor,
                                      fontSize: 14.dp,
                                    ),
                                  ),
                                  actions: [
                                    AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 300),
                                      curve: Curves.easeInOut,
                                      width: searchItem
                                          ? 20.w
                                          : 0, // ✅ reduce width for web
                                      height: 4.5.h,

                                      child: AnimatedOpacity(
                                        duration:
                                            const Duration(milliseconds: 250),
                                        opacity: searchItem ? 1 : 0,
                                        child: IgnorePointer(
                                          ignoring: !searchItem,
                                          child: Center(
                                            // ✅ vertical center fix
                                            child: buildSearchWidget(
                                                provider.allList, responsive),
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 0.8.w),
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          searchItem = !searchItem;

                                          if (!searchItem) {
                                            searchController.clear();
                                            searchResults.clear();
                                          }
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: gWhiteColor,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color:
                                                  Colors.grey.withOpacity(0.4),
                                              blurRadius: 6,
                                              offset: const Offset(2, 3),
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          searchItem
                                              ? Icons.close
                                              : Icons.search,
                                          size: 2.3.h,
                                          color: gBlackColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 2.h),
                                if (searchController.text.isEmpty)
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        buildTabs(provider, responsive),
                                        Expanded(
                                          child: Container(
                                            color: gWhiteColor,
                                            child: getSelectedTabView(provider),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                else
                                  Expanded(
                                    child: SingleChildScrollView(
                                      child: buildGeneralProblems(
                                          provider, searchResults),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 4,
                          child: Container(
                            margin: EdgeInsets.only(
                                top: 2.h, bottom: 2.h, right: 2.w),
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
                            child: DefaultTabController(
                              length: 3,
                              child: Padding(
                                padding:
                                    EdgeInsets.symmetric(horizontal: 1.5.w),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(height: 2.h),
                                    TabBar(
                                      // padding: EdgeInsets.symmetric(horizontal: 3.w),
                                      labelColor: gBlackColor,
                                      unselectedLabelColor: gHintTextColor,
                                      isScrollable: true,
                                      tabAlignment: TabAlignment.start,
                                      indicatorColor: gsecondaryColor,
                                      labelPadding: EdgeInsets.only(
                                          right: 8.w, top: 1.h, bottom: 1.h),
                                      // indicatorPadding: EdgeInsets.only(right: 5.w),
                                      unselectedLabelStyle: TextStyle(
                                          fontFamily: kFontBook,
                                          color: gHintTextColor,
                                          fontSize: 12.dp),
                                      labelStyle: TextStyle(
                                          fontFamily: kFontMedium,
                                          color: gBlackColor,
                                          fontSize: 15.dp),
                                      tabs: const [
                                        Text('Know More'),
                                        Text("Heal At Home"),
                                        // Text('Heal Anywhere'),
                                        Text("When To Reach Us?"),
                                      ],
                                    ),
                                    Container(
                                      height: 1,
                                      color: Colors.grey.withOpacity(0.3),
                                    ),
                                    Center(
                                      child: Container(
                                        margin:
                                            EdgeInsets.symmetric(vertical: 2.h),
                                        padding: EdgeInsets.symmetric(
                                            vertical: 1.h, horizontal: 3.w),
                                        decoration: BoxDecoration(
                                          color: gsecondaryColor,
                                          borderRadius:
                                              BorderRadius.circular(50),
                                        ),
                                        child: Text(
                                          provider.selectedRemedies?.name ?? '',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              fontFamily:
                                                  eUser().mainHeadingFont,
                                              color: eUser().buttonTextColor,
                                              fontSize:
                                                  eUser().mainHeadingFontSize),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: TabBarView(
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        children: [
                                          buildZoomImage(
                                            // 'https://gutandhealth.com/storage/uploads/users/yoga_videos/Acidity calm.mp4',
                                            provider.selectedRemedies
                                                    ?.knowMore ??
                                                '',
                                          ),
                                          buildZoomImage(provider
                                                  .selectedRemedies
                                                  ?.healAtHome ??
                                              ''),
                                          // buildHealAnywhereDetails(),
                                          buildZoomImage(provider
                                                  .selectedRemedies
                                                  ?.whenToReachUs ??
                                              ''),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          )
        : mobileHomeScreen(provider, responsive);
  }

  Widget getSelectedTabView(HomeRemediesProvider provider) {
    switch (selectedTabIndex) {
      case 0:
        return buildGeneralProblems(provider, provider.generalList);

      case 1:
        return buildGeneralProblems(provider, provider.phaseList);

      case 2:
        return Align(
            alignment: Alignment.topCenter,
            child:
                GetUserReports(userReport: provider.supportDocs, isWeb: true));

      default:
        return const SizedBox();
    }
  }

  Widget buildTabs(HomeRemediesProvider provider, ResponsiveHelper responsive) {
    final tabs = [
      "General",
      "Program Phase",
      "Support Docs",
    ];

    return Container(
      height: responsive.isDesktop ? 7.h : 5.h,
      padding: EdgeInsets.all(0.6.w),
      decoration: BoxDecoration(
        color: gGreyColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final isSelected = selectedTabIndex == index;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedTabIndex = index;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? gWhiteColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          )
                        ]
                      : [],
                ),
                child: Text(
                  tabs[index],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: isSelected ? kFontMedium : kFontBook,
                    color: isSelected ? gsecondaryColor : gHintTextColor,
                    fontSize: 11.dp,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget buildSearchWidget(
      List<HomeRemedy> allList, ResponsiveHelper responsive) {
    return StatefulBuilder(
      builder: (_, setStateSB) {
        return CommonSearchBar(
          controller: searchController,
          width: responsive.isDesktop ? 20 : 40,
          onChanged: (value) {
            onSearchTextChanged(value, allList);
            setStateSB(() {}); // update clear icon if needed
          },
          onClear: () {
            searchController.clear();
            setStateSB(() {});
          },
        );
      },
    );
  }

  List<HomeRemedy> searchResults = [];

  onSearchTextChanged(String text, List<HomeRemedy> webList) async {
    searchResults.clear();
    if (text.isEmpty) {
      setState(() {});
      return;
    }

    print("searchResults pending : $webList");

    for (var userDetail in webList) {
      if (userDetail.name.toLowerCase().contains(text.toLowerCase())) {
        print("searchResults : $userDetail");
        searchResults.add(userDetail);
      }
    }
    print("searchResults : $searchResults");
    setState(() {});
  }

  buildGeneralProblems(HomeRemediesProvider provider, List<HomeRemedy> lst) {
    return GridView.builder(
      scrollDirection: Axis.vertical,
      physics: const ScrollPhysics(),
      shrinkWrap: true,
      padding: EdgeInsets.only(top: 2.h, left: 1.w, right: 1.w, bottom: 0.h),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        mainAxisSpacing: 25,
        crossAxisSpacing: 25,
        crossAxisCount: 3,
        mainAxisExtent: 20.h,
      ),
      itemCount: lst.length,
      itemBuilder: (context, index) {
        return showRemedies(provider, lst[index]);
      },
    );
  }

  Widget showRemedies(HomeRemediesProvider provider, HomeRemedy details) {
    bool isSelected = provider.selectedRemedies == details;

    return HoverRemedyCard(
      isSelected: isSelected,
      details: details,
      onTap: MediaQuery.of(context).size.shortestSide < 600
          ? () {
              NavigationHelper.push(
                context,
                NewKnowMoreScreen(
                  knowMore: details.knowMore,
                  healAtHome: details.healAtHome,
                  healAnywhere: details.healAnywhere,
                  whenToReachUs: details.whenToReachUs,
                  title: details.name.toString(),
                ),
              );
            }
          : () {
              setState(() {
                provider.selectedRemedies = details;
              });
            },
    );
  }

  buildZoomImage(String knowMore) {
    final file = knowMore.split(".").last;
    String format = file.toString();
    if (format == "mp4") {
      return Padding(
        padding: EdgeInsets.only(bottom: 2.h, top: 2.h),
        child: YogaVideoPlayer(
          videoUrl: knowMore,
          heading: '',
          isRemedies: true,
        ),
      );
    } else {
      return Center(
        child: Padding(
          padding: EdgeInsets.only(bottom: 2.h, top: 2.h),
          child: InteractiveViewer(
            panEnabled: false, // Set it to false
            boundaryMargin: const EdgeInsets.all(100),
            minScale: 0.5,
            maxScale: 2,
            child: ThumbnailView(
              context: context,
              imageUrl: knowMore,
              fit: BoxFit.contain,
            ),
          ),
        ),
      );
    }
  }

  /// mobile screen size
  mobileHomeScreen(HomeRemediesProvider provider, ResponsiveHelper responsive) {
    searchBarTitle = searchItem
        ? buildSearchWidget(provider.allList, responsive)
        : const SizedBox();

    return Scaffold(
      backgroundColor: gBgColor,
      appBar: CommonAppBarWidget(
        showBack: true,
        showTitleText: true,
        title: "Home Remedies",
        customAction: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOut,
              width: searchItem ? 45.w : 0,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 250),
                opacity: searchItem ? 1 : 0,
                child: IgnorePointer(
                  ignoring: !searchItem, // 👈 prevent clicks when closed
                  child: Padding(
                    padding: EdgeInsets.only(top: 1.6.h),
                    child: buildSearchWidget(provider.allList, responsive),
                  ),
                ),
              ),
            ),
            SizedBox(width: 1.w),
            GestureDetector(
              onTap: () {
                setState(() {
                  searchItem = !searchItem;

                  if (!searchItem) {
                    searchController.clear();
                    searchResults.clear();
                  }
                });
              },
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: gWhiteColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.5),
                      blurRadius: 8,
                      offset: const Offset(2, 3),
                    ),
                  ],
                ),
                child: Icon(
                  searchItem ? Icons.close : Icons.search,
                  size: 2.5.h,
                  color: gBlackColor,
                ),
              ),
            ),
            SizedBox(width: 2.w),
          ],
        ),
      ),
      body: SafeArea(
        child: (provider.isLoading(HomeRemediesLoading.getHomeRemedies))
            ? const Center(child: LoadingIndicator())
            : Padding(
                padding: EdgeInsets.only(left: 3.w, right: 3.w, top: 1.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (searchController.text.isEmpty)
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            buildTabs(provider, responsive),
                            SizedBox(height: 2.h),
                            Expanded(
                              child: Container(
                                color: gWhiteColor,
                                child: getSelectedTabView(provider),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Expanded(
                        child: SingleChildScrollView(
                          child: buildGeneralProblems(provider, searchResults),
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
