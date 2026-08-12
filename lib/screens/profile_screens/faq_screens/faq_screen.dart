import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/app_bar_widgets/common_app_bar_widget.dart';
import 'package:http/http.dart' as http;
import '../../../model/error_model.dart';
import '../../../model/faq_model/faq_list_model.dart';
import '../../../repository/api_service.dart';
import '../../../repository/profile_repository/settings_repo.dart';
import '../../../services/profile_screen_service/settings_service.dart';
import '../../../utils/app_config.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/constants.dart';
import '../../../widgets/loading_indicator.dart';
import '../../../widgets/unfocus_widget.dart';
import '../../../widgets/widgets.dart';
import '../../new_profile_screens/web_screens/faq_hover_grid_item.dart';
import 'faq_answers_screen.dart';
import 'faq_detailed_list_screen.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({Key? key}) : super(key: key);

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final searchController = TextEditingController();
  List<GridTileItems> faqGridList = [
    GridTileItems(0, "Consultation", "assets/images/faq/consultation.png"),
    GridTileItems(1, "Our products", "assets/images/faq/our_products.png"),
    GridTileItems(2, "Program Based", "assets/images/faq/program_based.png"),
    GridTileItems(3, "Meals/Recipe", "assets/images/faq/meals.png"),
    GridTileItems(4, "Food\nPrescriptions", "assets/images/faq/food.png"),
    GridTileItems(5, "Post Program", "assets/images/faq/post_program.png"),
    GridTileItems(
        6, "Medicines/\nSupplements", "assets/images/faq/medicines.png"),
    GridTileItems(
        7, "Challenges and Adherence", "assets/images/faq/challenges.png"),
    GridTileItems(8, "Program\nOutcomes", "assets/images/faq/outcomes_faq.png"),
    GridTileItems(9, "Move", "assets/images/faq/move.png"),
    GridTileItems(10, "Calm", "assets/images/faq/calm.png"),
  ];

  List<FaqList> fullFaq = [];
  List<FaqList> searchedFAQResults = [];

  Future? faqFuture;

  @override
  void initState() {
    super.initState();

    getFaqListData();
  }

  bool showLoading = true;
  getFaqListData() async {
    final res = await SettingsService(repository: repo).getFaqListService();

    if (res.runtimeType is ErrorModel) {
      ErrorModel model = res as ErrorModel;
      AppConfig().showSnackbar(context, AppConfig.oopsMessage, isError: true);
    } else {
      print("else");
      FaqListModel model = res as FaqListModel;
      fullFaq.addAll(model.faqList!);
      print("fullFaq: ${fullFaq}");
      faqGridList.forEach((element) {
        element.faqList = [];
      });
      // faqGridList[0].faqList = [];

      fullFaq.forEach((element) {
        print(element.faqType == FaqTypes.Consultation.name);
        if (element.faqType == FaqTypes.Consultation.name) {
          faqGridList[0].faqList!.add(FaqList.fromJson(element.toJson()));
        } else if (element.faqType == FaqTypes.Our_products.name) {
          faqGridList[1].faqList!.add(FaqList.fromJson(element.toJson()));
        } else if (element.faqType == FaqTypes.Program_Based.name) {
          faqGridList[2].faqList!.add(FaqList.fromJson(element.toJson()));
        } else if (element.faqType == FaqTypes.Meals_Recipe.name) {
          faqGridList[3].faqList!.add(FaqList.fromJson(element.toJson()));
        } else if (element.faqType == FaqTypes.Food_Prescription.name) {
          faqGridList[4].faqList!.add(FaqList.fromJson(element.toJson()));
        } else if (element.faqType == FaqTypes.Post_Program.name) {
          faqGridList[5].faqList!.add(FaqList.fromJson(element.toJson()));
        } else if (element.faqType == FaqTypes.Medicines_Supplements.name) {
          faqGridList[6].faqList!.add(FaqList.fromJson(element.toJson()));
        } else if (element.faqType == FaqTypes.Challenges_and_Adherence.name) {
          faqGridList[7].faqList!.add(FaqList.fromJson(element.toJson()));
        } else if (element.faqType == FaqTypes.Program_Outcomes.name) {
          faqGridList[8].faqList!.add(FaqList.fromJson(element.toJson()));
        } else if (element.faqType == FaqTypes.Yoga.name) {
          faqGridList[9].faqList!.add(FaqList.fromJson(element.toJson()));
        } else if (element.faqType == FaqTypes.Calm.name) {
          faqGridList[10].faqList!.add(FaqList.fromJson(element.toJson()));
        }
      });

      print("faqList: ${faqGridList[1].faqList}");
    }
    setState(() {
      showLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: CommonAppBarWidget(
          showLogo: true,
          onBackTap: () {
            Navigator.pop(context);
          },
        ),
        body: SafeArea(
          child: showLoading
              ? const Expanded(child: Center(child: LoadingIndicator()))
              : Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 3.h, bottom: 2.h),
                      child: Center(
                        child: Text(
                          "How Can We Help You ?",
                          style: TextStyle(
                            fontFamily: fontMedium,
                            color: gBlackColor,
                            fontSize: fontSize18,
                          ),
                        ),
                      ),
                    ),
                    buildSearchWidget(),
                    Expanded(
                      child: GridView.builder(
                        padding: EdgeInsets.symmetric(
                          vertical: responsive.isMobile ? 3.h : 5.h,
                          horizontal: responsive.isMobile ? 3.w : 6.w,
                        ),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: responsive.isDesktop ? 5 : 3,
                          crossAxisSpacing: responsive.isMobile ? 3.w : 2.w,
                          mainAxisSpacing: responsive.isMobile ? 2.h : 2.5.h,

                          childAspectRatio: responsive.isMobile
                              ? 0.85
                              : responsive.isTablet
                                  ? 0.8
                                  : 0.75, // ✅ fixes cut issue
                        ),
                        itemCount: faqGridList.length,
                        itemBuilder: (context, idx) {
                          final item = faqGridList[idx];

                          return HoverGridItem(
                            item: item,
                            onTap: () {
                              goToScreen(
                                FaqDetailedList(
                                  title: item.name,
                                  faqList: item.faqList,
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  showGrids() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Center(
            child: Text(
              "How Can We Help You ?",
              style: TextStyle(
                  fontFamily: kFontBold,
                  color: gBlackColor,
                  fontSize: eUser().mainHeadingFontSize),
            ),
          ),
        ),
        SizedBox(height: 1.h),
        buildSearchWidget(),
        SizedBox(height: 3.h),
        searchController.text.isNotEmpty ? buildSearchList() : buildGrids(),
      ],
    );
  }

  buildSearchWidget() {
    return Card(
      elevation: 5,
      color: gWhiteColor,
      shadowColor: Colors.black.withOpacity(0.3),
      margin: EdgeInsets.symmetric(horizontal: 10.w),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 55,
        child: Row(
          children: [
            /// 🔴 SEARCH ICON SECTION
            Container(
              width: 55,
              height: double.infinity,
              color:
                  Colors.red, // ✅ no need borderRadius (handled by Card clip)
              alignment: Alignment.center,
              child: const Icon(Icons.search, color: Colors.white),
            ),

            /// 🔍 INPUT
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: TextFormField(
                  controller: searchController,
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    fontFamily: "GothamBook",
                    color: gBlackColor,
                    fontSize: 13.sp,
                  ),
                  decoration: InputDecoration(
                    hintText: "Search...",
                    hintStyle: TextStyle(
                      fontFamily: kFontBook,
                      color: gBlackColor.withOpacity(0.5),
                      fontSize: 11.sp,
                    ),
                    border: InputBorder.none,
                    isDense: true, // ✅ better vertical alignment
                  ),
                  onChanged: onSearchTextChanged,
                ),
              ),
            ),

            /// ❓ HELP ICON
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Icon(
                Icons.help_outline,
                color: Colors.grey.shade400,
              ),
            ),
          ],
        ),
      ),
    );
    // return Center(
    //   child: Container(
    //     width: 50.w,
    //     height: 7.h,
    //     decoration: BoxDecoration(
    //       borderRadius: BorderRadius.circular(10),
    //       color: Colors.white,
    //       // border: Border.all(color: gHintTextColor, width: 1.0),
    //       boxShadow: [
    //         BoxShadow(
    //           color: gGreyColor.withOpacity(0.1),
    //           blurRadius: 3,
    //           offset: const Offset(2, 3)
    //         ),
    //       ],
    //       border: Border.all(color: borderColor),
    //     ),
    //     child: Row(
    //       // crossAxisAlignment: CrossAxisAlignment.center,
    //       // mainAxisAlignment: MainAxisAlignment.center,
    //       children: [
    //         Container(
    //           height: 6.h,
    //           padding: EdgeInsets.symmetric(horizontal: 1.w),
    //           decoration: BoxDecoration(
    //             borderRadius: BorderRadius.only(
    //               topLeft: Radius.circular(10),
    //               bottomLeft: Radius.circular(10),
    //             ),
    //             color: gsecondaryColor,
    //           ),
    //           child: Icon(
    //             Icons.search,
    //             color: gWhiteColor,
    //             size: 2.5.h,
    //           ),
    //         ),
    //         Expanded(
    //           child: Padding(
    //             padding: EdgeInsets.only(top: 1.h),
    //             child: TextFormField(
    //               controller: searchController,
    //               textAlign: TextAlign.start,
    //               decoration: InputDecoration(
    //                 // prefixIconConstraints: BoxConstraints.tight(Size.square(30)),
    //                 // prefixIcon: IntrinsicWidth(
    //                 //   child: Container(
    //                 //     decoration: BoxDecoration(
    //                 //       borderRadius: BorderRadius.only(
    //                 //           topLeft: Radius.circular(6),
    //                 //           bottomLeft: Radius.circular(6)
    //                 //       ),
    //                 //       color: gsecondaryColor,
    //                 //     ),
    //                 //     child: Icon(
    //                 //       Icons.search,
    //                 //       color: gWhiteColor,
    //                 //       size: 14.sp,
    //                 //     ),
    //                 //   ),
    //                 // ),
    //                 suffixIcon: GestureDetector(
    //                   onTap: () {
    //                     setState(() {
    //                       searchController.clear();
    //                       searchedFAQResults.clear();
    //                     });
    //                   },
    //                   child: Padding(
    //                     padding: EdgeInsets.only(bottom: 1.h),
    //                     child: Icon(
    //                       Icons.cancel_outlined,
    //                       color: gBlackColor,
    //                       size: 2.5.h,
    //                     ),
    //                   ),
    //                 ),
    //                 contentPadding: EdgeInsets.only(left: 20),
    //                 hintText: "Search...",
    //                 // suffixIcon: searchController.text.isNotEmpty
    //                 //     ? GestureDetector(
    //                 //         child:
    //                 //             Icon(Icons.close_outlined, size: 2.h, color: gBlackColor),
    //                 //         onTap: () {
    //                 //           searchController.clearComposing();
    //                 //           FocusScope.of(context).requestFocus(FocusNode());
    //                 //         },
    //                 //       )
    //                 //     : null,
    //                 hintStyle: TextStyle(
    //                   fontFamily: kFontBook,
    //                   color: gBlackColor,
    //                   fontSize: 11.sp,
    //                 ),
    //                 border: InputBorder.none,
    //               ),
    //               style: TextStyle(
    //                   fontFamily: "GothamBook",
    //                   color: gBlackColor,
    //                   fontSize: 13.sp),
    //               onChanged: (value) {
    //                 onSearchTextChanged(value);
    //               },
    //             ),
    //           ),
    //         )
    //       ],
    //     ),
    //   ),
    // );
  }

  onSearchTextChanged(String text) async {
    searchedFAQResults.clear();

    if (text.isEmpty) {
      setState(() {});
      return;
    }
    // faq?.forEach((userDetail) {
    //   if (userDetail.questions!
    //       .toLowerCase()
    //       .contains(text.trim().toLowerCase())) {
    //     searchFAQResults.add(userDetail);
    //   }
    // });

    if (fullFaq != null || fullFaq.isNotEmpty) {
      for (var details in fullFaq) {
        print(details.question);
        print(text.trim());
        if (details.question!
            .toLowerCase()
            .contains(text.trim().toLowerCase())) {
          if (searchedFAQResults.isNotEmpty) {
            if (!searchedFAQResults.contains(details)) {
              searchedFAQResults.add(details);
            }
          } else {
            searchedFAQResults.add(details);
          }
        }
      }
    }
    setState(() {});
  }

  buildSearchList() {
    return SingleChildScrollView(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 2.w),
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: kLineColor,
              blurRadius: 2,
              offset: const Offset(0.9, 1.5),
            ),
          ],
        ),
        child: Column(
          children: [
            ListView.builder(
              scrollDirection: Axis.vertical,
              padding: EdgeInsets.symmetric(horizontal: 1.w),
              physics: const ScrollPhysics(),
              shrinkWrap: true,
              itemCount: searchedFAQResults.length,
              itemBuilder: ((context, index) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () {
                        goto(searchedFAQResults[index]);
                      },
                      child: Text(
                        searchedFAQResults[index].question ?? "",
                        style: TextStyle(
                            fontFamily: "GothamBook",
                            color: gBlackColor,
                            fontSize: 14.sp),
                      ),
                    ),
                    Container(
                      height: 1,
                      margin: EdgeInsets.symmetric(vertical: 2.h),
                      color: Colors.grey.withOpacity(0.3),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  buildGrids() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 2.w),
      child: GridView.builder(
          scrollDirection: Axis.vertical,
          physics: const ScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            mainAxisSpacing: 30,
            crossAxisSpacing: 15,
            crossAxisCount:
                MediaQuery.of(context).size.shortestSide < 600 ? 3 : 5,
            // mainAxisExtent: 20.h,
            // childAspectRatio: MediaQuery.of(context).size.width /
            //     (MediaQuery.of(context).size.height / 1.4),
          ),
          itemCount: faqGridList.length,
          itemBuilder: (context, index) {
            return gridTile(faqGridList[index]);
          }),
    );
  }

  gridTile(GridTileItems items) {
    return InkWell(
      onTap: () {
        goToScreen(
          FaqDetailedList(
            title: items.name,
            faqList: items.faqList,
          ),
        );
        // switch(items.id){
        //   case 0:
        //     print(items.faqList);
        //     goToScreen(FaqDetailedList(faqList: items.faqList,));
        //     break;
        //   case 1:
        //     items.faqList!.forEach((element) {
        //       print("${element.question}");
        //     });
        //     goToScreen(FaqDetailedList(faqList: items.faqList,));
        //     break;
        //   case 2:
        //     goToScreen(FaqDetailedList(faqList: items.faqList,));
        //     break;
        //   case 3:
        //     goToScreen(FaqDetailedList(faqList: items.faqList,));
        //     break;
        //   case 4:
        //     goToScreen(FaqDetailedList(faqList: items.faqList,));
        //     break;
        //   case 5:
        //     goToScreen(FaqDetailedList(faqList: items.faqList,));
        //     break;
        //   case 5:
        //     goToScreen(FaqDetailedList(faqList: items.faqList,));
        //     break;
        //   case 5:
        //     goToScreen(FaqDetailedList(faqList: items.faqList,));
        //     break;
        // }
      },
      child: Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: gWhiteColor,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: kLineColor,
                blurRadius: 2,
                offset: const Offset(0.9, 1.5),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Flexible(
                child: Center(
                    child: Image.asset(
                  items.assetImage,
                  color: kLineColor,
                  fit: BoxFit.scaleDown,
                )),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    items.name,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: kFontMedium, fontSize: 14.sp),
                  ),
                ),
              )
            ],
          )),
    );
  }

  buildQuestionsOld(FAQ faq, int index) {
    return GestureDetector(
      onTap: () {
        // goto(faq);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            faq.questions,
            style: TextStyle(
              color: gTextColor,
              fontFamily: kFontMedium,
              fontSize: 9.sp,
            ),
          ),
          Container(
            margin: EdgeInsets.symmetric(vertical: 2.h),
            height: 1,
            color: Colors.grey.withOpacity(0.4),
          ),
          SizedBox(height: 1.5.h)
        ],
      ),
    );
  }

  buildExpansionTiles() {
    return FutureBuilder(
        future: faqFuture,
        builder: (_, snapshot) {
          print(snapshot.connectionState);
          if (snapshot.connectionState == ConnectionState.done) {
            print(snapshot.hasError);
            print(snapshot.hasData);
            if (snapshot.hasData) {
              print(snapshot.data.runtimeType);
              if (snapshot.data.runtimeType is ErrorModel) {
                ErrorModel model = snapshot.data as ErrorModel;
                return Center(
                  child: Text(model.message ?? ''),
                );
              } else {
                print("else");
                FaqListModel model = snapshot.data as FaqListModel;
                fullFaq.addAll(model.faqList!);
                return Column(
                  children: [
                    searchController.text.isNotEmpty
                        ? buildSearchList()
                        : SingleChildScrollView(
                            child: Column(
                              children: [
                                generalQueries(model),
                                mealPlanQueries(model),
                                yogaPlanQueries(model),
                                symptomQueries(model),
                              ],
                            ),
                          )
                  ],
                );
                model.faqList?.map((e) {
                  return buildQuestionsNew(e);
                }).toList();
              }
            } else if (snapshot.hasError) {
              return Center(
                child: Text(snapshot.error.toString() ?? ''),
              );
            }
          }
          return buildCircularIndicator();
        });
  }

  generalQueries(FaqListModel que) {
    return ExpansionTile(
      title: Text(
        "General Queries",
        style: TextStyle(
          color: Colors.black87,
          fontSize: 12.sp,
          fontFamily: "GothamMedium",
        ),
      ),
      // leading: Image(
      //   image: AssetImage("assets/images/Group 2747.png"),
      // ),
      children: [
        ListView.builder(
            physics: NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            scrollDirection: Axis.vertical,
            itemCount: que.faqList?.length,
            itemBuilder: (_, index) {
              // print("Type: ${model.faqList![index].faqType}");
              if (que.faqList![index].faqType == "general") {
                return Padding(
                  padding: const EdgeInsets.only(left: 20),
                  child: buildMenuItem(
                    onClicked: () {
                      goto(que.faqList![index]);
                    },
                    text: "${que.faqList![index].question}",
                  ),
                );
              } else {
                return SizedBox();
              }
            }),
      ],
    );
  }

  mealPlanQueries(FaqListModel que) {
    return ExpansionTile(
      title: Text(
        "Meal Plan Queries",
        style: TextStyle(
          color: Colors.black87,
          fontSize: 12.sp,
          fontFamily: kFontMedium,
        ),
      ),
      // leading: Image(
      //   image: AssetImage("assets/images/Group 2747.png"),
      // ),
      children: [
        ListView.builder(
            physics: NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            scrollDirection: Axis.vertical,
            itemCount: que.faqList?.length,
            itemBuilder: (_, index) {
              // print("Type: ${model.faqList![index].faqType}");
              if (que.faqList![index].faqType == "meal") {
                return Padding(
                  padding: const EdgeInsets.only(left: 20),
                  child: buildMenuItem(
                    onClicked: () {
                      goto(que.faqList![index]);
                    },
                    text: "${que.faqList![index].question}",
                  ),
                );
              } else {
                return SizedBox();
              }
            }),
      ],
    );
  }

  yogaPlanQueries(FaqListModel que) {
    return ExpansionTile(
      title: Text(
        "Yoga Plan Queries",
        style: TextStyle(
          color: Colors.black87,
          fontSize: 12.sp,
          fontFamily: "GothamMedium",
        ),
      ),
      // leading: Image(
      //   image: AssetImage("assets/images/Group 2747.png"),
      // ),
      children: [
        ListView.builder(
            physics: NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            scrollDirection: Axis.vertical,
            itemCount: que.faqList?.length,
            itemBuilder: (_, index) {
              // print("Type: ${model.faqList![index].faqType}");
              if (que.faqList![index].faqType == "yoga") {
                return Padding(
                  padding: const EdgeInsets.only(left: 20),
                  child: buildMenuItem(
                    onClicked: () {
                      goto(que.faqList![index]);
                    },
                    text: "${que.faqList![index].question}",
                  ),
                );
              } else {
                return SizedBox();
              }
            }),
      ],
    );
  }

  symptomQueries(FaqListModel que) {
    return ExpansionTile(
      title: Text(
        "Symptom Queries",
        style: TextStyle(
          color: Colors.black87,
          fontSize: 12.sp,
          fontFamily: "GothamMedium",
        ),
      ),
      // leading: Image(
      //   image: AssetImage("assets/images/Group 2747.png"),
      // ),
      children: [
        ListView.builder(
            physics: NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            scrollDirection: Axis.vertical,
            itemCount: que.faqList?.length,
            itemBuilder: (_, index) {
              // print("Type: ${model.faqList![index].faqType}");
              if (que.faqList![index].faqType == "symptom") {
                return Padding(
                  padding: const EdgeInsets.only(left: 20),
                  child: buildMenuItem(
                    onClicked: () {
                      goto(que.faqList![index]);
                    },
                    text: "${que.faqList![index].question}",
                  ),
                );
              } else {
                return SizedBox();
              }
            }),
      ],
    );
  }

  Widget buildMenuItem({
    required String text,
    VoidCallback? onClicked,
  }) {
    const color = kPrimaryColor;
    const hoverColor = Colors.grey;

    return ListTile(
      title: Text(
        text,
        style: TextStyle(
          fontFamily: eUser().userTextFieldFont,
          color: eUser().userTextFieldColor,
          fontSize: eUser().userTextFieldFontSize,
        ),
      ),
      hoverColor: hoverColor,
      onTap: onClicked,
    );
  }

  goto(FaqList faq) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => FaqAnswerScreen(
                  faqList: faq,
                  // question: faq.questions,
                  // icon: faq.path,
                  // answer: faq.answers
                )));
  }

  newDesignUI(BuildContext context) {
    return FutureBuilder(
        future: faqFuture,
        builder: (_, snapshot) {
          print(snapshot.connectionState);
          if (snapshot.connectionState == ConnectionState.done) {
            print(snapshot.hasError);
            print(snapshot.hasData);
            if (snapshot.hasData) {
              print(snapshot.data.runtimeType);
              if (snapshot.data.runtimeType is ErrorModel) {
                ErrorModel model = snapshot.data as ErrorModel;
                return Center(
                  child: Text(model.message ?? ''),
                );
              } else {
                print("else");
                FaqListModel model = snapshot.data as FaqListModel;
                return ListView.builder(
                    shrinkWrap: true,
                    itemCount: model.faqList?.length ?? 0,
                    itemBuilder: (_, index) {
                      return buildQuestionsNew(model.faqList![index]);
                    });
                model.faqList?.map((e) {
                  return buildQuestionsNew(e);
                }).toList();
              }
            } else if (snapshot.hasError) {
              return Center(
                child: Text(snapshot.error.toString() ?? ''),
              );
            }
          } else {
            return buildCircularIndicator();
          }
          return buildCircularIndicator();
        });
  }

  buildQuestionsNew(FaqList faq) {
    return GestureDetector(
      onTap: () {
        goto(faq);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            faq.question ?? '',
            style: TextStyle(
              color: gTextColor,
              fontFamily: kFontMedium,
              fontSize: 9.sp,
            ),
          ),
          Container(
            margin: EdgeInsets.symmetric(vertical: 2.h),
            height: 1,
            color: Colors.grey.withOpacity(0.4),
          ),
          SizedBox(height: 1.5.h)
        ],
      ),
    );
  }

  SettingsRepository repo =
      SettingsRepository(apiClient: ApiClient(httpClient: http.Client()));

  goToScreen(screenName) {
    print(screenName);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => screenName,
        // builder: (context) => isConsultationCompleted ? ConsultationSuccess() : const DoctorCalenderTimeScreen(),
      ),
    );
  }
}

class GridTileItems {
  int id;
  String name;
  String assetImage;
  List<FaqList>? faqList;
  GridTileItems(this.id, this.name, this.assetImage, {this.faqList});
}

class FAQ {
  String? heading;
  String questions;
  String path;
  String answers;

  FAQ(this.questions, this.path, this.answers, this.heading);
}

///food_prescription
///medicines  not added
enum FaqTypes {
  Consultation,
  Our_products,
  Program_Based,
  Meals_Recipe,
  Food_Prescription,
  Post_Program,
  Medicines_Supplements,
  Challenges_and_Adherence,
  Program_Outcomes,
  Yoga,
  Calm
}
