import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

// Enums for stage type
enum StageType {
  COMMON,
  ACTION,
  VIDEO,
  VIDEO_FEEDBACK,
  BIG,
  DOCTOR,
}

// Model class
class DashboardStagesData {
  final String title;
  final String subTitle;
  final String rightImage;
  final String step;
  final String? btn1Name;
  final String? btn2Name;
  final String? btn3Name;
  final StageType type;
  final Color? bgColor;
  final Color? btn1Color;
  final Color? btn2Color;
  final Color? btn3Color;
  final bool? showCard;

  DashboardStagesData({
    required this.title,
    required this.subTitle,
    required this.rightImage,
    required this.step,
    this.btn1Name,
    this.btn2Name,
    this.btn3Name,
    required this.type,
    this.bgColor,
    this.btn1Color,
    this.btn2Color,
    this.btn3Color,
    this.showCard,
  });

  factory DashboardStagesData.fromJson(Map<String, dynamic> json) {
    return DashboardStagesData(
      title: json['title'] ?? '',
      subTitle: json['subTitle'] ?? '',
      rightImage: json['rightImage'] ?? '',
      step: json['step'] ?? '',
      btn1Name: json['btn1Name'],
      btn2Name: json['btn2Name'],
      btn3Name: json['btn3Name'],
      type: StageType.values.firstWhere(
              (e) => e.toString() == 'StageType.${json['type'] ?? 'COMMON'}',
          orElse: () => StageType.COMMON),
      bgColor: Colors.white, // You can parse from hex if returned
      btn1Color: Colors.blue,
      btn2Color: Colors.grey,
      btn3Color: Colors.black,
      showCard: json['showCard'] ?? true,
    );
  }
}

class StageScreen extends StatefulWidget {
  const StageScreen({Key? key, }) : super(key: key);

  @override
  State<StageScreen> createState() => _StageScreenState();
}

class _StageScreenState extends State<StageScreen> {
  List<DashboardStagesData> stageData = [];
  bool isLoading = true;
  int selected = 0;
  int current = 0;

  @override
  void initState() {
    super.initState();
    getData();
  }

  Future<void> getData() async {
    try {
      setState(() {
        isLoading = true;
      });

      // Mock API delay
      await Future.delayed(const Duration(seconds: 2));

      // TODO: Replace with your actual API call
      stageData = [
        DashboardStagesData(
          title: 'Your Program Starts',
          subTitle: 'Prepare yourself!',
          rightImage: 'assets/images/step1.png',
          step: '1',
          btn1Name: 'Next',
          type: StageType.BIG,
          bgColor: Colors.orange.shade100,
          btn1Color: Colors.orange,
          showCard: true,
        ),
        DashboardStagesData(
          title: 'Watch Intro Video',
          subTitle: 'Understand the journey',
          rightImage: 'assets/images/step2.png',
          step: '2',
          btn1Name: 'Watch',
          type: StageType.VIDEO,
          bgColor: Colors.blue.shade100,
          btn1Color: Colors.blue,
          showCard: true,
        ),
      ];

      current = stageData.indexWhere((e) => e.showCard == true);
      selected = current;
    } catch (e) {
      print("Error fetching data: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Widget buildShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 3,
      itemBuilder: (context, index) => Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          height: 140,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget bigCard(DashboardStagesData data, bool isSelected) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: data.bgColor ?? Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? Colors.deepOrange : Colors.grey.shade300,
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(data.title,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(data.subTitle,
              style: const TextStyle(fontSize: 14, color: Colors.black87)),
          const SizedBox(height: 12),
          if (data.btn1Name != null)
            buildButton(data.btn1Name!, data.btn1Color ?? Colors.blue, () {
              print('Tapped: ${data.btn1Name}');
              // TODO: Add API logic here
            }),
        ],
      ),
    );
  }

  Widget buildButton(String text, Color color, VoidCallback onTap) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        minimumSize: const Size.fromHeight(40),
      ),
      onPressed: onTap,
      child: Text(text),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Stage Flow")),
      body: isLoading
          ? buildShimmer()
          : RefreshIndicator(
        onRefresh: getData,
        child: ListView.builder(
          itemCount: stageData.length,
          itemBuilder: (context, index) {
            final data = stageData[index];
            if (!data.showCard!) return const SizedBox();
            return GestureDetector(
              onTap: () {
                setState(() {
                  selected = index;
                });
              },
              child: bigCard(data, selected == index),
            );
          },
        ),
      ),
    );
  }
}
