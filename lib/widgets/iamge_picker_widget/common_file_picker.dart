import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../utils/opacity_to_alpha.dart';
import '../constants.dart';

class CommonFilePicker extends StatefulWidget {
  final String fileType; // pdf | image | all
  final bool allowMultiple;
  final Function(List<PlatformFile>)? onFilesSelected;

  const CommonFilePicker({
    this.fileType = 'all',
    this.allowMultiple = false,
    this.onFilesSelected,
  });

  @override
  State<CommonFilePicker> createState() => _CommonFilePickerState();
}

class _CommonFilePickerState extends State<CommonFilePicker> {
  List<PlatformFile> selectedFiles = [];

  Future<void> pickFiles() async {
    FileType type = FileType.any;
    List<String>? allowedExtensions;

    if (widget.fileType == 'pdf') {
      type = FileType.custom;
      allowedExtensions = ['pdf'];
    } else if (widget.fileType == 'image') {
      type = FileType.image;
    }

    final result = await FilePicker.platform.pickFiles(
      type: type,
      allowedExtensions: allowedExtensions,
      allowMultiple: widget.allowMultiple,
    );

    if (result != null) {
      setState(() {
        selectedFiles = result.files;
      });

      if (widget.onFilesSelected != null) {
        widget.onFilesSelected!(selectedFiles);
      }
    }
  }

  Widget buildFileInfo() {
    if (selectedFiles.isEmpty) {
      return Text(
        "No file chosen",
        style: TextStyle(
          color: gBlackColor,
          fontFamily: fontBook,
          fontSize: fontSize10,
        ),
      );
    }

    if (!widget.allowMultiple) {
      return InkWell(
        onTap: () {

        },
        child: Text(
          selectedFiles.first.name,
          style: TextStyle(
            color: Colors.blue,
            fontFamily: fontMedium,
            fontSize: fontSize11,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      );
    } else {
      return Text(
        "${selectedFiles.length} files selected",
        style: TextStyle(
          color: Colors.blue,
          fontFamily: fontMedium,
          fontSize: fontSize11,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: pickFiles,
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 0.8.h, horizontal: 1.w),
              decoration: BoxDecoration(
                color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.2)),
                border: Border(
                  right: BorderSide(
                    color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
                    width: 1,
                  ),
                ),
              ),
              child: Text(
                "Choose File",
                style: TextStyle(
                  fontFamily: fontBook,
                  color: gBlackColor,
                  fontSize: fontSize12,
                ),
              ),
            ),
          ),
          SizedBox(width: 0.5.w),
          Expanded(child: buildFileInfo()),
        ],
      ),
    );
  }
}
