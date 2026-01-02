import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../../model/chief_qa_model/send_qa_model.dart';
import '../../../model/combined_meal_model/meal_plan_tracker_modl/send_meal_plan_tracker_model.dart';
import '../../../model/error_model.dart';
import '../../../providers/meal_plan_providers.dart';
import '../../../repository/api_service.dart';
import '../../../repository/chief_question_repo/chief_question_repo.dart';
import '../../../utils/app_config.dart';
import '../../../widgets/button_widget.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/widgets.dart';

class ChiefQuestionPage extends StatefulWidget {
  final String? phases;
  final SubmitMealPlanTrackerModel? proceedProgramDayModel;
  final PageController controller;
  const ChiefQuestionPage({
    Key? key,
    this.phases,
    this.proceedProgramDayModel,
    required this.controller,
  }) : super(key: key);

  @override
  State<ChiefQuestionPage> createState() => _ChiefQuestionPageState();
}

class _ChiefQuestionPageState extends State<ChiefQuestionPage> {
  List<String> options = [
    "Below 50%",
    "50%-60%",
    "60%-70%",
    "70%-80%",
    "Above 80%",
  ];

  Map<String, String?> selectedOptions = {};

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final provider = Provider.of<MealPlanProvider>(context, listen: false);
      if (provider.chiefQAList.isEmpty) {
        provider.getQAList();
      }
    });
  }


  @override
  Widget build(BuildContext context) {
    final mealProvider = Provider.of<MealPlanProvider>(context);
    return  mealProvider.isGetChiefQALoading
        ? Center(
      child: buildCircularIndicator(),
    )
        : SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 0.h, horizontal: 3.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Below 50% --- No Improvement, Above 80% --- Resolved',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.dp,
                fontFamily: kFontBook,
                color: gsecondaryColor,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'To what extend did the Gut Issues heal Today?',
              style: TextStyle(
                fontSize: 15.dp,
                fontFamily: kFontBold,
                color: eUser().mainHeadingColor,
              ),
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: mealProvider.chiefQAList.length,
              itemBuilder: (_, index) {
                var title = mealProvider.chiefQAList[index];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 1.h),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14.dp,
                        fontFamily: kFontMedium,
                        color: eUser().mainHeadingColor,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 0.w),
                      child: Wrap(
                        children: options.map((option) {
                          bool isSelected =
                              selectedOptions[title] == option;
                          return GestureDetector(
                            onTap: () {
                              _selectOption(title, option);
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  vertical: 1.2.h, horizontal: 1.5.w),
                              margin: EdgeInsets.only(
                                  left: 1.w,
                                  right: 1.w,
                                  top: 1.h,
                                  bottom: 1.h),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? gsecondaryColor // Selected color
                                    : gWhiteColor, // Default color
                                borderRadius: BorderRadius.circular(5),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 2,
                                    spreadRadius: 0.5,
                                  ),
                                ],
                              ),
                              child: Text(
                                option,
                                style: TextStyle(
                                  fontSize: 13.dp,
                                  fontFamily: kFontBook,
                                  color: isSelected
                                      ? gWhiteColor
                                      : gBlackColor,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                        // alignment: WrapAlignment.center,
                      ),
                    ),
                  ],
                );
              },
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 5.h),
              child: Center(
                child: ButtonWidget(
                  text: 'Submit',
                  onPressed: submitLoading
                      ? () {}
                      : () {
                    print("Data : $data");
                    sendDataToApi(mealProvider);
                  },
                  isLoading: submitLoading,
                  radius: 10,
                  buttonWidth: 20.w,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, dynamic> data = {};

  void _selectOption(String item, String option) {
    setState(() {
      selectedOptions[item] = option;
      data['QA[$item]'] = option; // Add or update in the map
    });
  }

  bool _validateSelections(MealPlanProvider provider) {
    for (String item in provider.chiefQAList) {
      if (selectedOptions[item] == null) {
        return false; // Return false if any item has no selected option
      }
    }
    return true; // All items have selections
  }

  bool submitLoading = false;

  Future<void> sendDataToApi(MealPlanProvider provider) async {
    if (_validateSelections(provider)) {
      setState(() {
        submitLoading = true;
      });

      data['day'] = widget.proceedProgramDayModel?.day ?? '2';
      data['phase'] = widget.phases;

      final res = await repository.submitChiefQuestionAnswerRepo(data);

      print("medicalFeedbackForm:$res");
      print("res.runtimeType: ${res.runtimeType}");

      if (res.runtimeType == SendChiefQaModel) {
        SendChiefQaModel response = res;
        print("response : $response");
        widget.controller
            .nextPage(
            duration: const Duration(milliseconds: 300),
            curve: Curves.linear)
            .then((value) {});
      } else {
        String result = (res as ErrorModel).message ?? '';
        AppConfig().showSnackbar(context, result, isError: true, duration: 4);
      }
      setState(() {
        submitLoading = false;
      });
    } else {
      AppConfig().showSnackbar(context, 'Please select an option for all items',
          isError: true, duration: 4);
    }
  }

  final ChiefQuestionRepo repository = ChiefQuestionRepo(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );
}


// import 'package:flutter/material.dart';
// import 'package:flutter_sizer/flutter_sizer.dart';
// import 'package:provider/provider.dart';
// import '../../../model/chief_qa_model/send_qa_model.dart';
// import '../../../model/combined_meal_model/meal_plan_tracker_modl/send_meal_plan_tracker_model.dart';
// import '../../../model/error_model.dart';
// import '../../../providers/meal_plan_providers.dart';
// import '../../../utils/app_config.dart';
// import '../../../widgets/button_widget.dart';
// import '../../../widgets/constants.dart';
// import '../../../widgets/widgets.dart';

// class ChiefQuestionPage extends StatefulWidget {
//   final String? phases;
//   final SubmitMealPlanTrackerModel? proceedProgramDayModel;
//   final PageController controller;
//
//   const ChiefQuestionPage({
//     Key? key,
//     this.phases,
//     this.proceedProgramDayModel,
//     required this.controller,
//   }) : super(key: key);
//
//   @override
//   State<ChiefQuestionPage> createState() => _ChiefQuestionPageState();
// }
//
// class _ChiefQuestionPageState extends State<ChiefQuestionPage> {
//   Map<String, String?> selectedOptions = {};
//   Map<String, dynamic> data = {};
//
//   final List<String> options = [
//     "Below 50%",
//     "50%-60%",
//     "60%-70%",
//     "70%-80%",
//     "Above 80%",
//   ];
//
//   @override
//   void initState() {
//     super.initState();
//     Future.microtask(() {
//       final provider = Provider.of<MealPlanProvider>(context, listen: false);
//       if (provider.chiefQAList.isEmpty) {
//         provider.getQAList();
//       }
//     });
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     final mealProvider = Provider.of<MealPlanProvider>(context);
//
//     return mealProvider.isGetChiefQALoading
//         ? Center(child: buildCircularIndicator())
//         : SingleChildScrollView(
//             padding: EdgeInsets.symmetric(horizontal: 3.w),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 SizedBox(height: 2.h),
//                 Text(
//                   'Below 50% --- No Improvement, Above 80% --- Resolved',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     fontSize: 14.dp,
//                     fontFamily: kFontBook,
//                     color: gsecondaryColor,
//                   ),
//                 ),
//                 SizedBox(height: 2.h),
//                 Text(
//                   'To what extent did the Gut Issues heal Today?',
//                   style: TextStyle(
//                     fontSize: 15.dp,
//                     fontFamily: kFontBold,
//                     color: eUser().mainHeadingColor,
//                   ),
//                 ),
//                 ListView.builder(
//                   shrinkWrap: true,
//                   physics: const NeverScrollableScrollPhysics(),
//                   itemCount: mealProvider.chiefQAList.length,
//                   itemBuilder: (_, index) {
//                     final title = mealProvider.chiefQAList[index];
//                     return Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         SizedBox(height: 1.5.h),
//                         Text(
//                           title,
//                           style: TextStyle(
//                             fontSize: 14.dp,
//                             fontFamily: kFontMedium,
//                             color: eUser().mainHeadingColor,
//                           ),
//                         ),
//                         Wrap(
//                           children: options.map((option) {
//                             final isSelected = selectedOptions[title] == option;
//                             return GestureDetector(
//                               onTap: () => _selectOption(title, option),
//                               child: Container(
//                                 padding: EdgeInsets.symmetric(
//                                     vertical: 1.2.h, horizontal: 1.5.w),
//                                 margin: EdgeInsets.all(0.8.h),
//                                 decoration: BoxDecoration(
//                                   color: isSelected
//                                       ? gsecondaryColor
//                                       : gWhiteColor,
//                                   borderRadius: BorderRadius.circular(5),
//                                   boxShadow: const [
//                                     BoxShadow(
//                                       color: Colors.black12,
//                                       blurRadius: 2,
//                                       spreadRadius: 0.5,
//                                     ),
//                                   ],
//                                 ),
//                                 child: Text(
//                                   option,
//                                   style: TextStyle(
//                                     fontSize: 13.dp,
//                                     fontFamily: kFontBook,
//                                     color:
//                                         isSelected ? gWhiteColor : gBlackColor,
//                                   ),
//                                 ),
//                               ),
//                             );
//                           }).toList(),
//                         ),
//                       ],
//                     );
//                   },
//                 ),
//                 Padding(
//                   padding: EdgeInsets.symmetric(vertical: 5.h),
//                   child: Center(
//                     child: ButtonWidget(
//                       text: 'Submit',
//                       onPressed: mealProvider.isSubmitChiefQALoading
//                           ? () {}
//                           : () => sendDataToApi(mealProvider),
//                       isLoading: mealProvider.isSubmitChiefQALoading,
//                       radius: 10,
//                       buttonWidth: 20.w,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           );
//   }
//
//   void _selectOption(String item, String option) {
//     final trimmedItem = item.trim();
//     setState(() {
//       selectedOptions[trimmedItem] = option;
//       // data['QA[$trimmedItem]'] = option;
//     });
//   }
//
//   bool _validateSelections(List<String> list) {
//     return list.every((item) => selectedOptions[item.trim()] != null);
//   }
//
//   Future<void> sendDataToApi(MealPlanProvider provider) async {
//     final filteredList =
//         provider.chiefQAList.where((q) => q.trim().isNotEmpty).toList();
//
//     if (_validateSelections(filteredList)) {
//
//       // Create form-data style map
//       final Map<String, String> formData = {
//         "day": widget.proceedProgramDayModel?.day ?? "1",
//         "phase": widget.phases ?? "1",
//       };
//
//       // Add QA[...] format entries
//       selectedOptions.forEach((key, value) {
//         if (value != null) {
//           formData["QA[$key]"] = value;
//         }
//       });
//
//       // data['day'] = widget.proceedProgramDayModel?.day ?? "1";
//       // data['phase'] = widget.phases;
//
//       final res = await provider.submitChiefQA(formData);
//
//       if (res is SendChiefQaModel) {
//         if (mounted) {
//           await widget.controller.nextPage(
//             duration: const Duration(milliseconds: 300),
//             curve: Curves.linear,
//           );
//         }
//       } else {
//         AppConfig().showSnackbar(
//           context,
//           (res as ErrorModel).message ?? 'Submission failed',
//           isError: true,
//           duration: 4,
//         );
//       }
//     } else {
//       AppConfig().showSnackbar(
//         context,
//         'Please select an option for all items',
//         isError: true,
//         duration: 4,
//       );
//     }
//   }
// }

// class ChiefQuestionPage extends StatefulWidget {
//   final String? phases;
//   final SubmitMealPlanTrackerModel? proceedProgramDayModel;
//   final PageController controller;
//   const ChiefQuestionPage({
//     Key? key,
//     this.phases,
//     this.proceedProgramDayModel,
//     required this.controller,
//   }) : super(key: key);
//
//   @override
//   State<ChiefQuestionPage> createState() => _ChiefQuestionPageState();
// }
//
// class _ChiefQuestionPageState extends State<ChiefQuestionPage> {
//   @override
//   void initState() {
//     super.initState();
//
//     Future.microtask(() {
//       Provider.of<MealPlanProvider>(context, listen: false).getQAList();
//     });
//   }
//
//   List<String> options = [
//     "Below 50%",
//     "50%-60%",
//     "60%-70%",
//     "70%-80%",
//     "Above 80%",
//   ];
//
//   Map<String, String?> selectedOptions = {};
//
//   @override
//   Widget build(BuildContext context) {
//
//     final mealProvider = Provider.of<MealPlanProvider>(context);
//
//     final filteredChiefQAList =
//         mealProvider.chiefQAList.where((q) => q.trim().isNotEmpty).toList();
//
//     return (mealProvider.isGetChiefQALoading)
//         ? Center(
//             child: buildCircularIndicator(),
//           )
//         : SingleChildScrollView(
//             child: Padding(
//               padding: EdgeInsets.symmetric(vertical: 0.h, horizontal: 3.w),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Below 50% --- No Improvement, Above 80% --- Resolved',
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       fontSize: 14.dp,
//                       fontFamily: kFontBook,
//                       color: gsecondaryColor,
//                     ),
//                   ),
//                   SizedBox(height: 1.h),
//                   Text(
//                     'To what extend did the Gut Issues heal Today?',
//                     style: TextStyle(
//                       fontSize: 15.dp,
//                       fontFamily: kFontBold,
//                       color: eUser().mainHeadingColor,
//                     ),
//                   ),
//                   ListView.builder(
//                     shrinkWrap: true,
//                     physics: const NeverScrollableScrollPhysics(),
//                     itemCount: filteredChiefQAList.length,
//                     itemBuilder: (_, index) {
//                       var title = filteredChiefQAList[index];
//                       return Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           SizedBox(height: 1.h),
//                           Text(
//                             title,
//                             style: TextStyle(
//                               fontSize: 14.dp,
//                               fontFamily: kFontMedium,
//                               color: eUser().mainHeadingColor,
//                             ),
//                           ),
//                           SizedBox(height: 1.h),
//                           Padding(
//                             padding: EdgeInsets.symmetric(horizontal: 0.w),
//                             child: Wrap(
//                               children: options.map((option) {
//                                 bool isSelected =
//                                     selectedOptions[title] == option;
//                                 return GestureDetector(
//                                   onTap: () {
//                                     _selectOption(title, option);
//                                   },
//                                   child: Container(
//                                     padding: EdgeInsets.symmetric(
//                                         vertical: 1.2.h, horizontal: 1.5.w),
//                                     margin: EdgeInsets.only(
//                                         left: 1.w,
//                                         right: 1.w,
//                                         top: 1.h,
//                                         bottom: 1.h),
//                                     decoration: BoxDecoration(
//                                       color: isSelected
//                                           ? gsecondaryColor
//                                           : gWhiteColor,
//                                       borderRadius: BorderRadius.circular(5),
//                                       boxShadow: const [
//                                         BoxShadow(
//                                           color: Colors.black12,
//                                           blurRadius: 2,
//                                           spreadRadius: 0.5,
//                                         ),
//                                       ],
//                                     ),
//                                     child: Text(
//                                       option,
//                                       style: TextStyle(
//                                         fontSize: 13.dp,
//                                         fontFamily: kFontBook,
//                                         color: isSelected
//                                             ? gWhiteColor
//                                             : gBlackColor,
//                                       ),
//                                     ),
//                                   ),
//                                 );
//                               }).toList(),
//                             ),
//                           ),
//                         ],
//                       );
//                     },
//                   ),
//                   // ListView.builder(
//                   //   shrinkWrap: true,
//                   //   physics: const NeverScrollableScrollPhysics(),
//                   //   itemCount: chiefQAList.length,
//                   //   itemBuilder: (_, index) {
//                   //     var title = chiefQAList[index];
//                   //     return Column(
//                   //       crossAxisAlignment: CrossAxisAlignment.start,
//                   //       children: [
//                   //         SizedBox(height: 1.h),
//                   //         Text(
//                   //           title,
//                   //           style: TextStyle(
//                   //             fontSize: 14.dp,
//                   //             fontFamily: kFontMedium,
//                   //             color: eUser().mainHeadingColor,
//                   //           ),
//                   //         ),
//                   //         SizedBox(height: 1.h),
//                   //         Padding(
//                   //           padding: EdgeInsets.symmetric(horizontal: 0.w),
//                   //           child: Wrap(
//                   //             children: options.map((option) {
//                   //               bool isSelected =
//                   //                   selectedOptions[title] == option;
//                   //               return GestureDetector(
//                   //                 onTap: () {
//                   //                   _selectOption(title, option);
//                   //                 },
//                   //                 child: Container(
//                   //                   padding: EdgeInsets.symmetric(
//                   //                       vertical: 1.2.h, horizontal: 1.5.w),
//                   //                   margin: EdgeInsets.only(
//                   //                       left: 1.w,
//                   //                       right: 1.w,
//                   //                       top: 1.h,
//                   //                       bottom: 1.h),
//                   //                   decoration: BoxDecoration(
//                   //                     color: isSelected
//                   //                         ? gsecondaryColor // Selected color
//                   //                         : gWhiteColor, // Default color
//                   //                     borderRadius: BorderRadius.circular(5),
//                   //                     boxShadow: const [
//                   //                       BoxShadow(
//                   //                         color: Colors.black12,
//                   //                         blurRadius: 2,
//                   //                         spreadRadius: 0.5,
//                   //                       ),
//                   //                     ],
//                   //                   ),
//                   //                   child: Text(
//                   //                     option,
//                   //                     style: TextStyle(
//                   //                       fontSize: 13.dp,
//                   //                       fontFamily: kFontBook,
//                   //                       color: isSelected
//                   //                           ? gWhiteColor
//                   //                           : gBlackColor,
//                   //                     ),
//                   //                   ),
//                   //                 ),
//                   //               );
//                   //             }).toList(),
//                   //             // alignment: WrapAlignment.center,
//                   //           ),
//                   //         ),
//                   //       ],
//                   //     );
//                   //   },
//                   // ),
//                   Padding(
//                     padding: EdgeInsets.symmetric(vertical: 5.h),
//                     child: Center(
//                       child: ButtonWidget(
//                         text: 'Submit',
//                         onPressed: submitLoading
//                             ? () {}
//                             : () {
//                                 print("Data : $data");
//                                 sendDataToApi(mealProvider);
//                               },
//                         isLoading: submitLoading,
//                         radius: 10,
//                         buttonWidth: 20.w,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           );
//   }
//
//   Map<String, dynamic> data = {};
//
//   void _selectOption(String item, String option) {
//     setState(() {
//       selectedOptions[item] = option;
//       data['QA[$item]'] = option; // Add or update in the map
//     });
//   }
//
//   bool _validateSelections(MealPlanProvider provider) {
//     for (String item in provider.chiefQAList) {
//       if (selectedOptions[item] == null) {
//         return false; // Return false if any item has no selected option
//       }
//     }
//     return true; // All items have selections
//   }
//
//   bool submitLoading = false;
//
//   Future<void> sendDataToApi(MealPlanProvider provider) async {
//     if (_validateSelections(provider)) {
//       setState(() {
//         submitLoading = true;
//       });
//
//       // data['day'] = widget.proceedProgramDayModel?.day;
//       data['day'] = "1";
//       data['phase'] = widget.phases;
//
//       final res = await repository.submitChiefQuestionAnswerRepo(data);
//
//       print("medicalFeedbackForm:$res");
//       print("res.runtimeType: ${res.runtimeType}");
//
//       if (res.runtimeType == SendChiefQaModel) {
//         SendChiefQaModel response = res;
//         print("response : $response");
//         widget.controller
//             .nextPage(
//                 duration: const Duration(milliseconds: 300),
//                 curve: Curves.linear)
//             .then((value) {});
//       } else {
//         String result = (res as ErrorModel).message ?? '';
//         AppConfig().showSnackbar(context, result, isError: true, duration: 4);
//       }
//       setState(() {
//         submitLoading = false;
//       });
//     } else {
//       AppConfig().showSnackbar(context, 'Please select an option for all items',
//           isError: true, duration: 4);
//     }
//   }
//
//   final ChiefQuestionRepo repository = ChiefQuestionRepo(
//     apiClient: ApiClient(
//       httpClient: http.Client(),
//     ),
//   );
// }
