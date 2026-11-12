import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../../controllers/providers/profile_provider.dart';
import '../../../../model/profile_model/program_history_model/patient_reports_model.dart';
import '../../../../utils/opacity_to_alpha.dart';
import '../../../../utils/responsive_helper.dart';
import '../../../../widgets/common_divider.dart';
import '../../../../widgets/constants.dart';
import '../../../../widgets/iamge_picker_widget/thumbnail_view.dart';
import '../../../../widgets/loading_indicator.dart';
import '../../../../widgets/pdf_view.dart';
import '../../../../widgets/show_photo_viewer.dart';
import '../widgets/empty_widget.dart';

class PatientReportsTab extends StatefulWidget {
  const PatientReportsTab({Key? key}) : super(key: key);

  @override
  State<PatientReportsTab> createState() => _PatientReportsTabState();
}

class _PatientReportsTabState extends State<PatientReportsTab> {
  int? hoveredCardId;
  int? hoveredImageId;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ProfileProvider>();

      provider.fetchPatientData(context, PatientDataType.medicalReport);
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ScreenSizeHelper(context);

    return Consumer<ProfileProvider>(
      builder: (context, provider, _) {
        final loading = provider.isLoading(ProfileLoading.medicalReport);

        if (loading) {
          return const Center(
            child: LoadingIndicator(),
          );
        }

        final reports = provider.patientReports;

        if (reports.isEmpty) {
          return const EmptyWidget(
            title: "No Reports Available",
            icon: Icons.description_outlined,
          );
        }

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
          child: Center(
            child: Wrap(
              spacing: responsive.isMobile ? 2.w : 1.5.w,
              runSpacing: 2.h,
              children: List.generate(
                reports.length,
                (i) {
                  final item = reports[i];
                  return _buildReportCard(context, item, i, responsive);
                },
              ),
            ),
          ),
        );
      },
    );
  }

  _buildReportCard(BuildContext context, PatientReports item, int i,
      ScreenSizeHelper responsive) {
    final String url = item.reportUrl ?? '';

    final String fileName = item.reportType ?? '';

    bool isImage = url.toLowerCase().contains(".jpg") ||
        url.toLowerCase().contains(".png") ||
        url.toLowerCase().contains(".jpeg");

    final bool isCardHovered = hoveredCardId == i;
    final bool isImageHovered = hoveredImageId == i;

    return MouseRegion(
      onEnter: (_) {
        setState(() {
          hoveredCardId = i;
        });
      },
      onExit: (_) {
        setState(() {
          hoveredCardId = null;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: isCardHovered
            ? (Matrix4.identity()..scale(1.01))
            : Matrix4.identity(),
        width: responsive.isMobile
            ? 43.w
            : responsive.isTablet
                ? 28.w
                : 200,

        /// 🔥 CARD STYLE
        decoration: BoxDecoration(
          color: isCardHovered ? Colors.white : gWhiteColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
            width: isCardHovered ? 1.2 : 1,
          ),
          boxShadow: isCardHovered
              ? [
                  BoxShadow(
                    color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.12)),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                ]
              : [
                  BoxShadow(
                    color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.05)),
                    blurRadius: 2,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            if (isImage) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (ctx) => CustomPhotoViewer(url: url),
                ),
              );
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ReportsPdfViewScreen(
                    pdfUrl: url,
                    title: "My Reports",
                    videoType: "my_reports_pdf",
                  ),
                ),
              );
            }
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// PREVIEW
              MouseRegion(
                onEnter: (_) {
                  setState(() {
                    hoveredImageId = i;
                  });
                },
                onExit: (_) {
                  setState(() {
                    hoveredImageId = null;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  transform: isImageHovered
                      ? (Matrix4.identity()..translate(0, -3))
                      : Matrix4.identity(),
                  curve: Curves.easeInOut,
                  margin: const EdgeInsets.all(10),
                  height: responsive.isDesktop
                      ? 22.h
                      : responsive.isTablet
                          ? 20.h
                          : 18.h,
                  width: double.infinity,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: borderColor,
                      width: isImageHovered ? 1.5 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black
                            .withOpacity(isImageHovered ? 0.12 : 0.05),
                        blurRadius: isImageHovered ? 18 : 6,
                        offset: Offset(
                          0,
                          isImageHovered ? 8 : 2,
                        ),
                      ),
                    ],
                  ),
                  child: isImage
                      ? ThumbnailView(
                          context: context,
                          imageUrl: url,
                          fileName: fileName,
                          height: double.maxFinite,
                          width: double.maxFinite,
                          fit: BoxFit.contain,
                          enablePreview: false,
                        )
                      : ReportsPdfViewScreen(
                          pdfUrl: url,
                          title: fileName,
                          videoType: "my_reports_pdf",
                          isWeb: true,
                        ),
                ),
              ),

              /// DETAILS
              Column(
                children: [
                  const CommonDivider(verticalMargin: 0, opacity: 0.4),
                  Container(
                    decoration: BoxDecoration(
                      color: isImage ? Colors.blue.shade50 : Colors.red.shade50,
                      borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(12),
                          bottomRight: Radius.circular(12)),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: responsive.isMobile ? 1.5.w : 1.w,
                      vertical: 1.5.h,
                    ),
                    child: Row(
                      children: [
                        /// FILE ICON
                        Container(
                          padding: EdgeInsets.all(0.8.h),
                          decoration: BoxDecoration(
                            color: isImage ? Colors.blue : Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            isImage
                                ? Icons.image_outlined
                                : Icons.picture_as_pdf_outlined,
                            color: gWhiteColor,
                            size: 2.5.h,
                          ),
                        ),
                        SizedBox(width: 1.w),

                        /// DETAILS
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                fileName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: fontSize12,
                                  color: gBlackColor,
                                  fontFamily: fontMedium,
                                ),
                              ),
                              SizedBox(height: 0.3.h),
                              Text(
                                DateFormat('dd MMM yyyy').format(
                                    DateTime.parse(item.createdAt ?? '')),
                                style: TextStyle(
                                  fontSize: fontSize10,
                                  color: gGreyColor,
                                  fontFamily: fontMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
