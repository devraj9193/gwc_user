import 'package:flutter/material.dart';

class CropperDialog extends StatefulWidget {
  final Widget cropper;
  final Function initCropper;
  final Function crop;
  final Function rotate;
  final Function scale;

  const CropperDialog({
    Key? key,
    required this.cropper,
    required this.initCropper,
    required this.crop,
    required this.rotate,
    required this.scale,
  }) : super(key: key);

  @override
  _CropperDialogState createState() => _CropperDialogState();
}

class _CropperDialogState extends State<CropperDialog> {
  @override
  void initState() {
    super.initState();
    widget.initCropper(); // Initialize cropper
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Column(
        children: [
          Expanded(child: widget.cropper), // Cropper widget
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () async {
                  final result = await widget.crop();
                  Navigator.of(context).pop(result); // Pass the result back
                },
                child: const Text('Crop'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context), // Cancel
                child: const Text('Cancel'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
