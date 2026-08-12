import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:http/http.dart' as http;

import '../../../../model/error_model.dart';
import '../../../../repository/api_service.dart';
import '../../../../repository/consultation_repository/get_report_repository.dart';
import '../../../../services/consultation_service/report_service.dart';
import '../../../../utils/app_config.dart';
import '../../../../widgets/button_widget.dart';
import '../my_reports_screen.dart';

class FileUploadHelper {
  final BuildContext context;
  final bool fromDashboard;

  FileUploadHelper(this.context, {this.fromDashboard = false})
      : repository = ReportRepository(
    apiClient: ApiClient(httpClient: http.Client()),
  );

  final ReportRepository repository;
  List<PlatformFile> medicalRecords = [];
  bool showSubmitProgress = false;
  late StateSetter submitProgressState;

  /// 🔹 Step 1: Pick files
  Future<void> chooseAndUploadFiles() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowMultiple: true,
      allowedExtensions: ['png', 'jpg', 'jpeg', 'pdf'],
    );

    if (result == null) return;

    medicalRecords = result.files;
    showUploadFilesList();
  }

  /// 🔹 Step 2: Show dialog with file list
  void showUploadFilesList() {
    showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (_, setState) {
            submitProgressState = setState;
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.0),
              ),
              child: Container(
                height: 40.h,
                padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 5.w),
                child: Column(
                  children: [
                    // 🔸 Header row
                    Row(
                      children: [
                        Expanded(
                          child: Center(
                            child: Text(
                              'Upload Files',
                              style: TextStyle(
                                fontFamily: "GothamRoundedBold_21016",
                                color: Colors.black,
                                fontSize: 12.sp,
                              ),
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => Navigator.pop(context),
                          child: Icon(Icons.clear, size: 2.5.h),
                        ),
                      ],
                    ),
                    SizedBox(height: 1.h),

                    // 🔸 File list
                    if (medicalRecords.isNotEmpty)
                      Expanded(
                        child: ListView.builder(
                          itemCount: medicalRecords.length,
                          itemBuilder: (context, index) {
                            final file = medicalRecords[index];
                            return ListTile(
                              leading: Icon(Icons.insert_drive_file),
                              title: Text(file.name),
                              subtitle: Text(
                                  "${(file.size / 1024).toStringAsFixed(2)} KB"),
                              trailing: IconButton(
                                icon: Icon(Icons.delete_outline),
                                onPressed: () {
                                  setState(() {
                                    medicalRecords.removeAt(index);
                                  });
                                },
                              ),
                            );
                          },
                        ),
                      ),

                    // 🔸 Submit button
                    Padding(
                      padding:
                      EdgeInsets.symmetric(vertical: 1.h, horizontal: 5.w),
                      child: Center(
                        child: ButtonWidget(
                          text: 'Submit',
                          isLoading: showSubmitProgress,
                          // buttonWidth: 20.w,
                          onPressed: () => submitUserRequestedUploadReport(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// 🔹 Step 3: Submit selected files
  Future<void> submitUserRequestedUploadReport() async {
    submitProgressState(() => showSubmitProgress = true);

    final res = await ReportService(repository: repository)
        .submitUserReportUploadService(medicalRecords);

    submitProgressState(() => showSubmitProgress = false);

    if (res is ErrorModel) {
      AppConfig().showSnackbar(context, res.message ?? '', isError: true);
      return;
    }

    Navigator.pop(context); // close dialog
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MyReportsScreen(fromDashboard: fromDashboard,)),
    );
  }
}
