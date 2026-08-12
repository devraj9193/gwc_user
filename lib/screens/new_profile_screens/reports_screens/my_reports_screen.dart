import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/loading_indicator.dart';
import 'package:provider/provider.dart';


import '../../../controllers/providers/profile_provider.dart';
import '../../../utils/app_config.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/pdf_view.dart';
import 'get_user_reports.dart';

class MyReportsScreen extends StatefulWidget {
  final bool fromDashboard;
  final bool isWeb;

  const MyReportsScreen({
    Key? key,
    this.fromDashboard = false,
    this.isWeb = false,
  }) : super(key: key);

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  int hoveredIndex = -1;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileProvider>().fetchMyReports(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final provider = context.watch<ProfileProvider>();

    return widget.isWeb
        ? mainView(responsive, provider)
        : Scaffold(
            backgroundColor: gBgColor,
            appBar: CommonAppBarWidget(
              showTitleText: true,
              title: "My Reports",
              onBackTap: () => Navigator.pop(context),
            ),
            body: mainView(responsive, provider),
          );
  }

  Widget mainView(ResponsiveHelper responsive, ProfileProvider provider) {
    return provider.isLoading(ProfileLoading.myReports)
        ? const Center(child: LoadingIndicator())
        : SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.isWeb) ...[
                  SizedBox(height: 2.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 3.w),
                    child: Text(
                      "My Reports",
                      style: TextStyle(
                        fontFamily: kFontBold,
                        color: gBlackColor,
                        fontSize: responsive.isDesktop
                            ? 16.dp
                            : responsive.isTablet
                                ? 15.dp
                                : 14.dp,
                      ),
                    ),
                  ),
                ],

                /// GRID
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: provider.myTabs.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: responsive.isDesktop
                          ? 5
                          : 3,
                      crossAxisSpacing: responsive.isDesktop ? 1.w : 2.w,
                      mainAxisSpacing: 2.h,
                      childAspectRatio: responsive.isDesktop
                          ? 0.95
                          : responsive.isTablet
                          ? 0.90
                          : 0.72,
                    ),
                    itemBuilder: (context, index) {
                      return gridTile(
                        responsive,
                        provider,
                        provider.myTabs[index],
                        index,
                      );
                    },
                  ),
                ),
              ],
            ),
          );
  }

  Widget gridTile(
    ResponsiveHelper responsive,
    ProfileProvider provider,
    Map<String, String> items,
    int index,
  ) {
    final bool isHovered = hoveredIndex == index;

    return MouseRegion(
      onEnter: (_) {
        setState(() {
          hoveredIndex = index;
        });
      },
      onExit: (_) {
        setState(() {
          hoveredIndex = -1;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        transform: Matrix4.identity()
          ..translate(0.0, isHovered ? -8.0 : 0.0)
          ..scale(isHovered ? 1.02 : 1.0),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            final text = items['text'];

            final pdfRoutes = {
              "Prescription": provider.prescriptionReport,
              "Medical Report": provider.mrReport,
              "GMG": provider.gmgReport,
              "End Report": provider.endReport,
            };

            if (text == "User Uploaded") {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => GetUserReports(
                    userReport: provider.userReport,
                    showUploadButton: true,
                  ),
                ),
              );
            } else if (text == "Support Documents") {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => GetUserReports(
                    userReport: provider.supportDocs,
                  ),
                ),
              );
            } else if (pdfRoutes.containsKey(text)) {
              final reportList = pdfRoutes[text] ?? [];

              if (reportList.isNotEmpty) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReportsPdfViewScreen(
                      pdfUrl: reportList.first.report ?? '',
                      title: text ?? '',
                      videoType: "${text}_pdf",
                    ),
                  ),
                );
              } else {
                AppConfig().showSnackbar(context, 'No Data', isError: true);
              }
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            decoration: BoxDecoration(
              color: gWhiteColor,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: isHovered
                      ? Colors.black.withOpacity(0.15)
                      : Colors.grey.withOpacity(0.08),
                  blurRadius: isHovered ? 8 : 3,
                  spreadRadius: isHovered ? 1 : 0,
                  offset: Offset(0, isHovered ? 6 : 2),
                ),
              ],
              border: Border.all(
                color: borderColor.withAlpha(80),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                /// IMAGE
                ColorFiltered(
                  colorFilter: isHovered
                      ? const ColorFilter.mode(
                          Colors.transparent,
                          BlendMode.multiply,
                        )
                      : const ColorFilter.matrix(
                          [
                            0.2126,
                            0.7152,
                            0.0722,
                            0,
                            0,
                            0.2126,
                            0.7152,
                            0.0722,
                            0,
                            0,
                            0.2126,
                            0.7152,
                            0.0722,
                            0,
                            0,
                            0,
                            0,
                            0,
                            1,
                            0,
                          ],
                        ),
                  child: Opacity(
                    opacity:
                        isHovered ? 1.0 : 0.5, // 👈 faded look like your image
                    child: Image.asset(
                      items['images'] ?? '',
                      fit: BoxFit.fill,
                      height: 18.h ,
                    ),
                  ),
                ),

                /// TEXT
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 1.w,
                    vertical: 1.5.h,
                  ),
                  child: Center(
                    child: Text(
                      items['text'] ?? '',
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: kFontMedium,
                        fontSize: responsive.isDesktop
                            ? 13.dp
                            : responsive.isTablet
                                ? 12.dp
                                : 11.dp,
                        color: gBlackColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
