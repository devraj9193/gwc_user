import 'dart:io';
import 'package:chewie/chewie.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/evaluation_provider.dart';
import '../../../utils/app_config.dart';
import '../../../widgets/button_widget.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/video/normal_video.dart';
import '../../../widgets/widgets.dart';
import '../../dashboard_screen.dart';

class Form6Page extends StatefulWidget {
  final PageController controller;

  const Form6Page({Key? key, required this.controller}) : super(key: key);

  @override
  State<Form6Page> createState() => _Form6PageState();
}

class _Form6PageState extends State<Form6Page> {
  final dynamic padding = EdgeInsets.symmetric(vertical: 1.h, horizontal: 5.w);
  List<PlatformFile> medicalRecords = [];
  final List<File> _finalFiles = [];
  final List<String> _fileNames = [];

  VideoPlayerController? videoPlayerController;
  ChewieController? _chewieController;

  bool showUploadProgress = false;
  String selectedUploadRadio = "";

  @override
  void initState() {
    super.initState();
    // Fetch video URL and initialize video player after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<AuthProvider>(context, listen: false);
      await provider.fetchAboutProgramDetails(context);
      if (mounted && provider.evalVideoUrl.isNotEmpty) {
        await addUrlToVideoPlayerChewie(provider.evalVideoUrl);
      } else {
        AppConfig().showSnackbar(
          context,
          "No evaluation video available.",
          isError: true,
        );
      }
    });
  }

  @override
  void dispose() {
    disposePlayer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<EvaluationProvider>(builder: (context, provider, _) {
      if (provider.showMedicalReport.isNotEmpty) {
        return showFiles(provider.showMedicalReport);
      } else {
        return _buildUploadUI();
      }
    });
  }

  Widget _buildUploadUI() {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Upload your reports here",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: eUser().mainHeadingFont,
                    color: eUser().mainHeadingColor,
                    fontSize: eUser().mainHeadingFontSize,
                  ),
                ),
                SizedBox(height: 1.h),
                buildVideoPlayer(),
                SizedBox(height: 2.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2.w),
                  child: Text(
                    "Your prior medical reports help us analyse the root cause & contributing factor. Do upload all possible reports",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      height: 1.5,
                      fontFamily: kFontBold,
                      color: gTextColor,
                      fontSize: 13.dp,
                    ),
                  ),
                ),
                Center(child: _buildChooseFileButton()),
                SizedBox(height: 0.5.h),
                if (medicalRecords.isNotEmpty) _buildFileList(),
                _buildActionButtons(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChooseFileButton() {
    return IntrinsicWidth(
      child: GestureDetector(
        onTap: pickFromFile,
        child: Container(
          margin: EdgeInsets.symmetric(vertical: 3.h),
          padding: EdgeInsets.symmetric(vertical: 1.5.h, horizontal: 5.w),
          decoration: BoxDecoration(
            color: gMainColor,
            borderRadius: BorderRadius.circular(5),
            boxShadow: [
              BoxShadow(color: Colors.grey.withOpacity(0.5), blurRadius: 20, offset: const Offset(2, 10))
            ],
          ),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image(image: const AssetImage("assets/images/Group 3323.png"), height: 2.5.h),
                Text(
                  "   Choose file",
                  style: TextStyle(fontFamily: "GothamMedium", color: Colors.black, fontSize: 10.dp),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFileList() {
    return StatefulBuilder(builder: (_, setState) {
      return ListView.builder(
        itemCount: medicalRecords.length,
        shrinkWrap: true,
        physics: const ClampingScrollPhysics(),
        itemBuilder: (context, index) {
          final file = medicalRecords[index];
          return _buildRecordList(file, index, setState);
        },
      );
    });
  }

  Widget _buildRecordList(PlatformFile file, int index, StateSetter setState) {
    return ListTile(
      shape: const Border(bottom: BorderSide()),
      title: Text(
        file.name,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontFamily: kFontBold, fontSize: 11.dp),
      ),
      trailing: GestureDetector(
        onTap: () {
          setState(() {
            medicalRecords.removeAt(index);
          });
        },
        child: const Icon(Icons.delete_outline_outlined, color: gMainColor),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: padding,
      child: medicalRecords.isNotEmpty
          ? Center(
        child: ButtonWidget(
          onPressed: () {
            showUploadReportPopup();
            _chewieController?.videoPlayerController.pause();
          },
          text: 'Done',
          isLoading: showUploadProgress,
          // buttonWidth: 18.w,
        ),
      )
          : Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Text(
              "Don't have any reports?",
              style: TextStyle(fontFamily: kFontBook, color: gHintTextColor, fontSize: 13.dp),
            ),
          ),
          SizedBox(height: 2.h),
          MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaleFactor: 0.8),
            child: Center(
              child: ButtonWidget(
                onPressed: () {
                  videoPlayerController?.pause();
                  _chewieController?.pause();
                  Map<String, String> finalMap = {"part": "3"};
                  // callApi(finalMap, null, setState);
                },
                text: 'Skip',
                isLoading: showUploadProgress,
                // buttonWidth: 18.w,
              ),
            ),
          ),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget showFiles(List<dynamic> showMedicalReport) {
    final widgetList = showMedicalReport.map<Widget>((e) => buildUploadedRecordList(e.toString())).toList();

    return SizedBox(
      width: double.maxFinite,
      child: Column(
        children: [
          ListView(shrinkWrap: true, children: widgetList),
          IntrinsicWidth(
            child: GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (ctx) => const DashboardScreen(index: 0)));
              },
              child: Container(
                width: 40.w,
                height: 5.h,
                margin: EdgeInsets.symmetric(vertical: 1.h),
                padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 10.w),
                decoration: BoxDecoration(
                  color: eUser().buttonColor,
                  borderRadius: BorderRadius.circular(eUser().buttonBorderRadius),
                ),
                child: showUploadProgress
                    ? buildThreeBounceIndicator()
                    : Center(
                  child: Text(
                    'Go To Home',
                    style: TextStyle(
                      fontFamily: eUser().buttonTextFont,
                      color: eUser().buttonTextColor,
                      fontSize: eUser().buttonTextSize,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildUploadedRecordList(String filename) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.5.h),
      child: OutlinedButton(
        onPressed: () {},
        style: ButtonStyle(
          overlayColor: getColor(Colors.white, const Color(0xffCBFE86)),
          backgroundColor: getColor(Colors.white, const Color(0xffCBFE86)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                filename.split("/").last,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontFamily: "PoppinsBold", fontSize: 11.dp),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: gMainColor),
          ],
        ),
      ),
    );
  }

  Future<void> addUrlToVideoPlayerChewie(String url) async {
    videoPlayerController = VideoPlayerController.network(url);
    await videoPlayerController!.initialize();
    _chewieController = ChewieController(
      videoPlayerController: videoPlayerController!,
      aspectRatio: 16 / 9,
      autoInitialize: true,
      autoPlay: true,
      showOptions: false,
      hideControlsTimer: const Duration(seconds: 3),
      showControls: false,
    );
    if (!await WakelockPlus.enabled) {
      WakelockPlus.enable();
    }
    setState(() {});
  }

  Widget buildVideoPlayer() {
    if (_chewieController == null) return const SizedBox.shrink();

    return AspectRatio(
      aspectRatio: MediaQuery.of(context).size.shortestSide < 600 ? 16 / 9 : 3 / 1,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: gPrimaryColor, width: 1),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: Center(
            child: OverlayVideo(controller: _chewieController!),
          ),
        ),
      ),
    );
  }

  showUploadReportPopup() {
    return showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (_, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
              child: showReportUploadStatus(setState),
            );
          },
        );
      },
    );
  }

  Widget showReportUploadStatus(StateSetter setState) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 5.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildRadioList("Uploaded all report.", setState),
          _buildRadioList("Not all reports uploaded.", setState),
          SizedBox(height: 2.h),
          MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaleFactor: 0.75),
            child: Center(
              child: ButtonWidget(
                onPressed: () {
                  videoPlayerController?.pause();
                  _chewieController?.pause();

                  Map<String, String> finalMap = {"part": "3"};

                  debugPrint("medical Reports : $medicalRecords");
                  // callApi(finalMap, medicalRecords.map((e) => e.bytes).toList(), setState);
                },
                text: 'SUBMIT',
                isLoading: showUploadProgress,
                // buttonWidth: 20.w,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadioList(String name, StateSetter setState) {
    return GestureDetector(
      onTap: () {
        setState(() => selectedUploadRadio = name);
      },
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 2.h),
        child: Row(
          children: [
            SizedBox(
              width: 10,
              child: Radio<String>(
                value: name,
                groupValue: selectedUploadRadio,
                activeColor: kPrimaryColor,
                onChanged: (value) {
                  setState(() => selectedUploadRadio = value ?? "");
                },
              ),
            ),
            SizedBox(width: 1.w),
            Expanded(
              child: Text(
                name,
                style: buildTextStyle(
                  color: name == selectedUploadRadio ? kTextColor : gHintTextColor,
                  fontFamily: name == selectedUploadRadio ? kFontMedium : kFontBook,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> disposePlayer() async {
    if (videoPlayerController != null) videoPlayerController!.dispose();
    if (_chewieController != null) _chewieController!.dispose();
    if (await WakelockPlus.enabled) {
      await WakelockPlus.disable();
    }
  }

  void pickFromFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowMultiple: true,
      allowedExtensions: ['png', 'jpg', 'jpeg', 'pdf'],
    );

    if (result == null) return;

    // On web, path is empty/null so do not attempt File(path)
    // Use PlatformFile objects directly (including bytes data if needed)

    // Filtering duplicates by name
    for (final file in result.files) {
      if (!medicalRecords.any((f) => f.name == file.name)) {
        medicalRecords.add(file);
      } else {
        AppConfig().showSnackbar(context, "File Already Exists", isError: true);
      }
    }

    setState(() {});
  }
}
