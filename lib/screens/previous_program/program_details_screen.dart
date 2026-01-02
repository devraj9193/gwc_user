import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../widgets/constants.dart';

class DetailScreen extends StatelessWidget {
  final String title;
  final Map<String, String> details;
  final bool isStart;
  final bool isAppointment;
  final bool isImprovements;
  final bool isPpc;
  const DetailScreen({
    Key? key,
    required this.title,
    required this.details,
    this.isStart = false,
    this.isAppointment = false,
    this.isImprovements = false,
    this.isPpc = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final stats = [
      {"count": "24", "label": "Chapter"},
      {"count": "12", "label": "Exam"},
      {"count": "05", "label": "Rewards"},
    ];

    final appointmentDate = [
      {"count": "01", "label": "MR Report"},
      {"count": "08", "label": "Uploaded Files"},
    ];

    final improvementsDate = [
      {"count": "100%", "label": "Prep"},
      {"count": "100%", "label": "Detox"},
      {"count": "100%", "label": "healing"},
      {"count": "100%", "label": "Nourish"},
    ];

    final ppcDate = [
      {"count": "01", "label": "Program Analysis"},
      {"count": "01", "label": "Meal Protocol"},
    ];

    return Scaffold(
      backgroundColor: gWhiteColor,
      appBar: AppBar(
        backgroundColor: gWhiteColor,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: GestureDetector(
          onTap: (){Navigator.pop(context);},
          child: Container(
            padding: const EdgeInsets.all(0),
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: gWhiteColor,
              shape: BoxShape.circle,
              border: Border.all(color: gGreyColor.withOpacity(0.3), width: 1),
            ),
            child: Icon(
              Icons.arrow_back_ios_new_sharp,
              color: gBlackColor,
              size: 2.h,
            ),
          ),
        ),
        centerTitle: true,
        title: Text(
          "Previous Program",
          style: TextStyle(
            color: gBlackColor,
            fontFamily: kFontMedium,
            fontSize: 18.dp,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: const Image(
                  image: NetworkImage(
                      'https://images.pexels.com/photos/4144221/pexels-photo-4144221.jpeg'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              title,
              style: TextStyle(
                color: gBlackColor,
                fontFamily: kFontMedium,
                fontSize: 16.dp,
              ),
            ),
            SizedBox(height: 2.h),
            buildDetails(isStart
                ? stats
                : isAppointment
                    ? appointmentDate
                    : isImprovements
                        ? improvementsDate
                        : isPpc
                            ? ppcDate
                            : []),
            const SizedBox(height: 30),
            Text(
              "About $title",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ...details.entries.map((entry) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.shade200,
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entry.key,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(entry.value,
                        style: const TextStyle(color: Colors.black87)),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  buildDetails(List<Map<String, String>> lst) {
    return lst.isNotEmpty ? Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: lst.map((item) {
        return Container(
          width: 20.w,
          padding:  const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: gGreyColor.withOpacity(0.5),
                blurRadius: 8,
                offset: const Offset(3, 4),
              )
            ],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                item['count']!,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple),
              ),
              const SizedBox(height: 4),
              Text(
                item['label']!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        );
      }).toList(),
    ) : const SizedBox();
  }
}
