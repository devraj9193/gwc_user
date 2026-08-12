import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/loading_indicator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../controllers/providers/eval_provider.dart';
import '../../../screens/dashboard_screen.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/constants.dart';
import '../widgets/section_card.dart';

class EvalForm3 extends StatefulWidget {
  final VoidCallback? onBackToHabits;
  const EvalForm3({Key? key, this.onBackToHabits}) : super(key: key);

  @override
  State<EvalForm3> createState() => _EvalForm3State();
}

class _EvalForm3State extends State<EvalForm3> {
  final ImagePicker picker = ImagePicker();

  /// 🔥 SELECTED FILES
  List<PlatformFile> selectedFiles = [];

  /// ============================
  /// PICK MULTIPLE FILES
  /// ============================
  Future<void> pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      withData: true,
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx'],
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        selectedFiles.addAll(result.files);
      });
    }
  }

  /// ============================
  /// CAMERA
  /// ============================
  Future<void> pickFromCamera() async {
    final image = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );

    if (image != null) {
      final bytes = await image.readAsBytes();

      setState(() {
        selectedFiles.add(
          PlatformFile(
            name: image.name,
            size: bytes.length,
            bytes: bytes,
            path: image.path,
          ),
        );
      });
    }
  }

  /// ============================
  /// GALLERY MULTIPLE
  /// ============================
  Future<void> pickFromGallery() async {
    final images = await picker.pickMultiImage(
      imageQuality: 80,
    );

    if (images.isNotEmpty) {
      for (var image in images) {
        final bytes = await image.readAsBytes();

        selectedFiles.add(
          PlatformFile(
            name: image.name,
            size: bytes.length,
            bytes: bytes,
            path: image.path,
          ),
        );
      }

      setState(() {});
    }
  }

  /// ============================
  /// PICKER OPTIONS
  /// ============================
  void showPickerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              pickerTile(
                title: "Browse Files",
                icon: Icons.folder_open,
                onTap: () {
                  Navigator.pop(context);
                  pickFiles();
                },
              ),
              pickerTile(
                title: "Camera",
                icon: Icons.camera_alt_outlined,
                onTap: () {
                  Navigator.pop(context);
                  pickFromCamera();
                },
              ),
              pickerTile(
                title: "Gallery",
                icon: Icons.photo_library_outlined,
                onTap: () {
                  Navigator.pop(context);
                  pickFromGallery();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget pickerTile({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: Container(
        height: 48,
        width: 48,
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          icon,
          color: Colors.red,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 13.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// ============================
  /// FILE SIZE
  /// ============================
  String formatBytes(int bytes) {
    double kb = bytes / 1024;
    double mb = kb / 1024;

    if (mb >= 1) {
      return "${mb.toStringAsFixed(1)} MB";
    }

    return "${kb.toStringAsFixed(1)} KB";
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Consumer<EvalProvider>(
      builder: (_, provider, __) {
        return SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 2.h),
              AnimatedSectionCard(
                icon: Icons.description_outlined,
                title: "UPLOAD EXISTING REPORTS",
                delay: 200,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// =================================
                    /// UPLOAD CARD
                    /// =================================
                    GestureDetector(
                      onTap: showPickerOptions,
                      child: DottedBorder(
                        color: const Color(0xffd8e1ef),
                        strokeWidth: 1.5,
                        dashPattern: const [8, 5],
                        borderType: BorderType.RRect,
                        radius: const Radius.circular(24),
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            vertical: 5.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xfffafcff),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Column(
                            children: [
                              Container(
                                height: 54,
                                width: 54,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.04),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.upload_outlined,
                                  color: Colors.red,
                                  size: 26,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                "Drop files or click to browse",
                                style: TextStyle(
                                  fontSize: responsive.isDesktop
                                      ? fontSize14
                                      : fontSize12,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xff111827),
                                ),
                              ),
                              SizedBox(height: 0.7.h),
                              Text(
                                "PDF, JPG, PNG (MAX 10MB)",
                                style: TextStyle(
                                  fontSize: responsive.isDesktop
                                      ? fontSize09
                                      : fontSize08,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1,
                                  color: const Color(0xff94a3b8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    /// =========================
                    /// FILES
                    /// =========================
                    if (selectedFiles.isNotEmpty) ...[
                      SizedBox(height: 3.h),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "SELECTED FILES (${selectedFiles.length})",
                          style: TextStyle(
                            color: const Color(0xff94a3b8),
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                            fontSize: 9.sp,
                          ),
                        ),
                      ),
                      SizedBox(height: 1.5.h),
                      ListView.builder(
                        itemCount: selectedFiles.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          final file = selectedFiles[index];

                          return Container(
                            margin: EdgeInsets.only(
                              bottom: 1.5.h,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xfff8fafc),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xffe2e8f0),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  height: 44,
                                  width: 44,
                                  decoration: BoxDecoration(
                                    color: Colors.red.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.description_outlined,
                                    color: Colors.red,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        file.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: responsive.isDesktop
                                              ? fontSize11
                                              : fontSize10,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(
                                        height: 0.5.h,
                                      ),
                                      Text(
                                        formatBytes(file.size),
                                        style: TextStyle(
                                          color: const Color(0xff94a3b8),
                                          fontSize: responsive.isDesktop
                                              ? fontSize09
                                              : fontSize08,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      selectedFiles.removeAt(index);
                                    });
                                  },
                                  child: Icon(
                                    Icons.close,
                                    color: Colors.grey.shade400,
                                    size: 18,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],

                    SizedBox(height: 4.h),

                    /// =========================
                    /// OR SECTION
                    /// =========================
                    Row(
                      children: [
                        Expanded(
                          child: Divider(
                            color: Colors.grey.shade300,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Text(
                            "OR",
                            style: TextStyle(
                              fontSize: 9.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xffc4cfdd),
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            color: Colors.grey.shade300,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 4.h),

                    /// =========================
                    /// NO REPORT BUTTON
                    /// =========================
                    Container(
                      width: double.infinity,
                      height: 56,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.grey.shade300,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        "I DON'T HAVE REPORTS RIGHT NOW",
                        style: TextStyle(
                          fontSize:
                              responsive.isDesktop ? fontSize11 : fontSize10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                          color: const Color(0xff94a3b8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 2.h),

              /// =================================
              /// BOTTOM SUCCESS CARD
              /// =================================
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.isDesktop ? 3.w : 5.w,
                  vertical: 5.h,
                ),
                margin: EdgeInsets.symmetric(
                  horizontal: responsive.isDesktop ? 2.w : 3.w,
                  vertical: responsive.isDesktop ? 1.h : 2.h,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(34),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xff17181d),
                      Color(0xff111216),
                      Color(0xff2b0f0f),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: borderColor.withOpacity(0.6),
                      blurRadius: 10,
                      offset: const Offset(2, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    /// =========================
                    /// CHECK ICON
                    /// =========================
                    Container(
                      height: 74,
                      width: 74,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.08),
                        ),
                        color: Colors.white.withOpacity(0.03),
                      ),
                      child: Center(
                        child: Container(
                          height: 34,
                          width: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.red,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.check,
                            color: Colors.red,
                            size: 18,
                          ),
                        ),
                      ),
                    )
                        .animate(
                          onPlay: (controller) => controller.repeat(),
                        )
                        .scale(
                          begin: const Offset(0.95, 0.95),
                          end: const Offset(1.05, 1.05),
                          duration: 1200.ms,
                        ),

                    SizedBox(height: 3.h),

                    /// =========================
                    /// TITLE
                    /// =========================
                    Text(
                      "ALL SET!",
                      style: TextStyle(
                        fontSize:
                            responsive.isDesktop ? fontSize25 : fontSize13,
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic,
                        color: Colors.white,
                        letterSpacing: 1,
                      ),
                    ).animate().fadeIn(duration: 500.ms).slideY(
                          begin: 0.4,
                          end: 0,
                          duration: 500.ms,
                        ),

                    SizedBox(height: 1.5.h),

                    /// =========================
                    /// DESCRIPTION
                    /// =========================
                    SizedBox(
                      width: responsive.isDesktop ? 35.w : double.infinity,
                      child: Text(
                        "Your data is ready for analysis. Our clinic experts will review your assessment within 24-48 hours.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          height: 1.7,
                          fontSize:
                              responsive.isDesktop ? fontSize11 : fontSize10,
                          color: const Color(0xff8ea2c6),
                        ),
                      ),
                    ).animate(delay: 200.ms).fadeIn(duration: 600.ms),

                    SizedBox(height: 4.h),

                    /// =========================
                    /// FINISH BUTTON
                    /// =========================
                    GestureDetector(
                      onTap: provider.isLoading(LoadingType.submitEval)
                          ? null
                          : () async {
                              if (!context.mounted) return;

                              Map<String, dynamic> finalMap = {"part": "3"};

                              debugPrint(
                                  "medical Reports : ${selectedFiles.length}");

                              final success =
                                  await provider.submitEvaluationForm(
                                      context, finalMap, selectedFiles);

                              if (success && context.mounted) {
                                NavigationHelper.push(
                                    context, const DashboardScreen(index: 0));
                              }
                            },
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: responsive.isDesktop ? 26.w : double.infinity,
                          height: 62,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xffff1200),
                                Color(0xffff1e00),
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.red.withOpacity(0.45),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: provider.isLoading(LoadingType.submitEval)
                              ? const LoadingIndicator(color: gWhiteColor)
                              : Text(
                                  "FINISH & SUBMIT",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: responsive.isDesktop
                                        ? fontSize13
                                        : fontSize12,
                                    letterSpacing: 2,
                                  ),
                                ),
                        ),
                      ),
                    ).animate(delay: 400.ms).fadeIn(duration: 500.ms).scale(
                          begin: const Offset(0.9, 0.9),
                          end: const Offset(1, 1),
                        ),

                    SizedBox(height: 2.5.h),

                    /// =========================
                    /// BACK TO HABITS
                    /// =========================
                    GestureDetector(
                      onTap: widget.onBackToHabits,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.arrow_back,
                              size: 14,
                              color: Color(0xff7387aa),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "BACK TO HABITS",
                              style: TextStyle(
                                color: const Color(0xff7387aa),
                                fontSize: responsive.isDesktop
                                    ? fontSize10
                                    : fontSize09,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ).animate(delay: 500.ms).fadeIn(duration: 500.ms),
                  ],
                ),
              ).animate().fadeIn(duration: 700.ms).slideY(
                    begin: 0.08,
                    end: 0,
                    duration: 700.ms,
                  ),
            ],
          ),
        );
      },
    );
  }
}
