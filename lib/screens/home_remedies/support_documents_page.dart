import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../model/dashboard_model/report_upload_model/child_report_list_model.dart';
import '../../widgets/constants.dart';
import '../../widgets/pdf_view.dart';
import '../../widgets/show_photo_viewer.dart';

class SupportDocumentsPage extends StatefulWidget {
  final List<ChildReportListModel> supportDocs;
  const SupportDocumentsPage({Key? key, required this.supportDocs})
      : super(key: key);

  @override
  State<SupportDocumentsPage> createState() => _SupportDocumentsPageState();
}

class _SupportDocumentsPageState extends State<SupportDocumentsPage> {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      scrollDirection: Axis.vertical,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: EdgeInsets.only(top: 2.h),
      itemCount: widget.supportDocs.length,
      itemBuilder: ((context, index) {
        ChildReportListModel ind = widget.supportDocs[index];
        return ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: ind.report.toString().split("/").last.split(',').length,
            itemBuilder: (_, i) {
              List<String> reportNameList =
                  ind.report.toString().split("/").last.split(',');
              return GestureDetector(
                onTap: () async {
                  var origin = Uri.parse(ind.report.toString()).origin;
                  var path = Uri.parse(ind.report.toString()).path;
                  var dir = path.substring(0, path.lastIndexOf('/')) + "/";
                  print("dir: $dir");
                  print("origin: ${Uri.parse(ind.report.toString()).origin}");
                  print("path: ${Uri.parse(ind.report.toString()).path}");

                  final url = origin + dir + reportNameList[i];
                  if (url.isNotEmpty) {
                    print("URL : $url");
                    if (url.toLowerCase().contains(".jpg") ||
                        url.toLowerCase().contains(".png") ||
                        url.toLowerCase().contains(".jpeg")) {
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

                      // if (await canLaunchUrl(Uri.parse(url ?? ''))) {
                      //   launch(url ?? '');
                      // } else {
                      //   throw "Could not launch $url";
                      // }
                      print("URL : $url");
                    }
                  }
                },
                child: Container(
                  margin: EdgeInsets.symmetric(vertical: 1.h, horizontal: 1.w),
                  padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 1.w),
                  decoration: BoxDecoration(
                    color: gWhiteColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: borderColor),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.03),
                        blurRadius: 2,
                        offset: const Offset(2, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Image(
                        height: 4.h,
                        image: const AssetImage("assets/images/Group 2722.png"),
                      ),
                      SizedBox(width: 1.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              reportNameList[i],
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.start,
                              maxLines: 2,
                              style: TextStyle(
                                height: 1.2,
                                fontFamily: kFontMedium,
                                color: gBlackColor,
                                fontSize: fontSize11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Icon(
                        Icons.arrow_forward_ios_outlined,
                        color: gsecondaryColor,
                        size: 2.h,
                      ),
                    ],
                  ),
                ),
              );
            });
      }),
    );
  }
}
