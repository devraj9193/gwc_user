import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import 'package:gwc_customer_web/utils/common_utils.dart';
import 'package:gwc_customer_web/utils/responsive_helper.dart';
import 'package:gwc_customer_web/widgets/common_divider.dart';
import 'package:gwc_customer_web/widgets/common_search_bar.dart';
import 'package:gwc_customer_web/widgets/constants.dart';
import 'package:gwc_customer_web/widgets/loading_indicator.dart';
import 'package:provider/provider.dart';

import '../controllers/providers/notification_provider.dart';
import '../model/notification_model/NotificationModel.dart';

const Color gBgColor = Color(0xFFF8F9FA);

class NotificationModel {
  final String title;
  final String desc;
  final String tag;
  final String day;
  final String time;
  final Color color;
  final IconData icon;

  NotificationModel({
    required this.title,
    required this.desc,
    required this.tag,
    required this.day,
    required this.time,
    required this.color,
    required this.icon,
  });
}

class NotificationPage extends StatefulWidget {
  const NotificationPage({Key? key}) : super(key: key);

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  final searchController = TextEditingController();
  List<String> tabs = ["All","Prep","Detox","Healing","Nourish"];
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<NotificationProvider>().getNotificationData(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    final provider = context.watch<NotificationProvider>();
    final selectedTab = tabs[selectedIndex];

    final baseList = provider.getListByTab(selectedTab);

    final searchText = searchController.text.toLowerCase();

    final list = baseList.where((item) {
      final subject = item.subject?.toLowerCase() ?? "";
      final message = item.userMsg?.toLowerCase() ?? "";

      return subject.contains(searchText) || message.contains(searchText);
    }).toList();

    return Scaffold(
      backgroundColor: gBgColor,
      body: SizedBox(
        height: 100.h,
        width: 100.w,
        child: Stack(
          children: [
            // Header Gradient Background
            Container(
              height: 28.h,
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                  horizontal: responsive.isDesktop ? 15.w : 3.w, vertical: 2.h),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFD90429), Color(0xFFEF233C)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Icon(Icons.arrow_back_ios,
                              color: gWhiteColor, size: 3.h)),
                      Image.asset("assets/images/Gut welness logo (1).png",
                          height: 6.h),
                    ],
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    "Notifications",
                    style: TextStyle(
                      color: gWhiteColor,
                      fontSize: fontSize18,
                      fontFamily: fontMedium,
                    ),
                  ),
                  Text(
                    "Stay updated with your wellness journey",
                    style: TextStyle(
                      color: gWhiteColor,
                      fontSize: fontSize12,
                      fontFamily: fontBook,
                    ),
                  ),
                ],
              ),
            ),

            // White Content Card
            Positioned(
              top: 20.h,
              left: responsive.isDesktop ? 15.w : 3.w,
              right: responsive.isDesktop ? 15.w : 3.w,
              bottom: 0,
              child: Container(
                margin: EdgeInsets.only(bottom: 2.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 15,
                      offset: const Offset(0, -5),
                    )
                  ],
                ),
                child: provider.isLoading(NotificationLoading.notification)
                    ? const Center(child: LoadingIndicator())
                    : Column(
                        children: [
                          SizedBox(height: 3.h),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 2.w),
                            child: responsive.isDesktop
                            /// 💻 DESKTOP → ROW
                                ? Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                /// TABS
                                Container(
                                  padding: EdgeInsets.all(0.4.w),
                                  decoration: BoxDecoration(
                                    color: gBgColor,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: List.generate(tabs.length, (index) {
                                      return Padding(
                                        padding: EdgeInsets.only(right: 0.5.w),
                                        child: GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              selectedIndex = index;
                                            });
                                          },
                                          child: tab(
                                            tabs[index],
                                            selectedIndex == index,
                                            responsive,
                                          ),
                                        ),
                                      );
                                    }),
                                  ),
                                ),

                                /// SEARCH
                                CommonSearchBar(
                                  controller: searchController,
                                  width: 25,
                                  onChanged: (_) => setState(() {}),
                                  onClear: () {
                                    searchController.clear();
                                    setState(() {});
                                  },
                                ),
                              ],
                            )

                            /// 📱 MOBILE / TABLET → COLUMN
                                : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                /// TABS
                                Container(
                                  padding: EdgeInsets.all(1.w),
                                  decoration: BoxDecoration(
                                    color: gBgColor,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: List.generate(tabs.length, (index) {
                                        return Padding(
                                          padding: EdgeInsets.only(right: 2.w),
                                          child: GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                selectedIndex = index;
                                              });
                                            },
                                            child: tab(
                                              tabs[index],
                                              selectedIndex == index,
                                              responsive,
                                            ),
                                          ),
                                        );
                                      }),
                                    ),
                                  ),
                                ),

                                SizedBox(height: 2.h),

                                /// SEARCH (FULL WIDTH)
                                Align(alignment: Alignment.centerRight,
                                  child: CommonSearchBar(
                                    controller: searchController,
                                    width:30,
                                    onChanged: (_) => setState(() {}),
                                    onClear: () {
                                      searchController.clear();
                                      setState(() {});
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: list.isEmpty
                                ? Center(
                              child: Text(
                                "No notifications found",
                                style: TextStyle(
                                  fontSize: fontSize13,
                                  fontFamily: fontMedium,
                                  color: gHintTextColor,
                                ),
                              ),
                            )
                                : ListView.builder(
                              itemCount: list.length,
                              itemBuilder: (_, index) {
                                return notificationItem(list[index], provider);
                              },
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget tab(String text, bool active, ResponsiveHelper responsive) {
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: responsive.isDesktop ? 1.5.w : 3.w,
          vertical: responsive.isDesktop ? 1.h : 0.5.h),
      decoration: BoxDecoration(
        color: active ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        boxShadow: active
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                )
              ]
            : [],
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: active ? fontSize13 : fontSize11,
          fontFamily: active ? fontMedium : fontBook,
          color: active ? gBlackColor : gHintTextColor,
        ),
      ),
    );
  }

  Widget notificationItem(
      ChildNotificationModel item, NotificationProvider provider) {
    final borderColor = provider.getLeftBorderColor(item);

    final color = item.color ?? Colors.grey;
    final icon = item.icon ?? Icons.notifications;

    return Container(
      color: gWhiteColor,
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                /// LEFT BORDER
                Container(
                  width: 5,
                  color: borderColor,
                ),

                Expanded(
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 2.h),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// ICON
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(icon, color: color, size: 2.5.h),
                        ),

                        SizedBox(width: 1.w),

                        /// TEXT
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.subject ?? "",
                                style: TextStyle(
                                  fontSize: fontSize13,
                                  fontFamily: fontMedium,
                                  color: gBlackColor,
                                ),
                              ),
                              SizedBox(height: 0.5.h),
                              Text(
                                SafeString.value(item.userMsg ?? ""),
                                style: TextStyle(
                                  fontSize: fontSize11,
                                  fontFamily: fontBook,
                                  color: gHintTextColor,
                                ),
                              ),
                              SizedBox(height: 1.5.h),

                              /// TAG
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 1.w, vertical: 0.6.h),
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  item.tag ?? "",
                                  style: TextStyle(
                                    fontSize: fontSize09,
                                    fontFamily: fontMedium,
                                    color: color,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        /// TIME
                        Text(
                          item.createdAt ?? "",
                          style: TextStyle(
                            fontSize: fontSize10,
                            fontFamily: fontBook,
                            color: gBlackColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const CommonDivider(
            verticalMargin: 0,
            horizontalMargin: 3,
            opacity: 0.2,
          ),
        ],
      ),
    );
  }
}
