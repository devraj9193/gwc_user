import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../model/faq_model/faq_list_model.dart';
import '../../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../../widgets/constants.dart';
import 'faq_answers_screen.dart';

class FaqDetailedList extends StatefulWidget {
  final List<FaqList>? faqList;
  final String title;
  const FaqDetailedList({Key? key, this.faqList, required this.title})
      : super(key: key);

  @override
  State<FaqDetailedList> createState() => _FaqDetailedListState();
}

class _FaqDetailedListState extends State<FaqDetailedList> {
  List<FaqList> questions = [];
  int expandedIndex = 0;

  @override
  void initState() {
    super.initState();
    print("widget.faqList");
    print(widget.faqList);
    if (widget.faqList != null) {
      questions.addAll(widget.faqList!);
    }

    for (var element in questions) {
      print("${element.question}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBarWidget(
        showTitleText: true,
        title: widget.title,
        onBackTap: () => Navigator.pop(context),
      ),
      backgroundColor: gBgColor,
      body: ListView.builder(
        itemCount: questions.length,
        itemBuilder: (context, index) {
          final item = questions[index];
          final isOpen = expandedIndex == index;

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
            child: Card(
              elevation: isOpen ? 4 : 2,
              shadowColor: gBlackColor.withOpacity(0.08),
              margin: EdgeInsets.zero,

              /// 🔥 IMPORTANT (avoid grey tint)
              color: gWhiteColor,
              surfaceTintColor: Colors.transparent,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isOpen ? gsecondaryColor : borderColor,
                  width: isOpen ? 1.5 : 1,
                ),
              ),

              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  setState(() {
                    expandedIndex = isOpen ? -1 : index;
                  });
                },
                hoverColor: Colors.transparent,
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// 🔹 HEADER
                    Padding(
                      padding: EdgeInsets.only(
                          left: 1.w, right: 1.w, top: 3.h, bottom: 2.h),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          /// ICON
                          CircleAvatar(
                            radius: 16,
                            backgroundColor:
                                isOpen ? Colors.red : Colors.grey.shade200,
                            child: Text(
                              "Q",
                              style: TextStyle(
                                color: isOpen ? Colors.white : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          SizedBox(width: 1.w),

                          /// QUESTION
                          Expanded(
                            child: Text(
                              item.question ?? '',
                              style: TextStyle(
                                color: isOpen ? gsecondaryColor : gBlackColor,
                                fontSize: fontSize15,
                                fontFamily: kFontMedium,
                                height: 1.3, // 🔥 better readability
                              ),
                            ),
                          ),

                          SizedBox(width: 2.w),

                          /// ARROW
                          Icon(
                            isOpen
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: Colors.grey,
                          ),
                        ],
                      ),
                    ),

                    /// 🔹 DIVIDER + ANSWER
                    AnimatedCrossFade(
                      duration: const Duration(milliseconds: 250),
                      crossFadeState: isOpen
                          ? CrossFadeState.showFirst
                          : CrossFadeState.showSecond,
                      firstChild: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FaqAnswerScreen(faqList: item),
                        ],
                      ),
                      secondChild: const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}