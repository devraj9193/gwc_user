import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/widgets/widgets.dart';
import 'package:http/http.dart' as http;
import '../../../model/error_model.dart';
import '../../../model/evaluation_from_models/get_evaluation_model/child_get_evaluation_data_model.dart';
import '../../../model/evaluation_from_models/get_evaluation_model/get_evaluationdata_model.dart';
import '../../../repository/api_service.dart';
import '../../../repository/evaluation_form_repository/evanluation_form_repo.dart';
import '../../../services/evaluation_fome_service/evaluation_form_service.dart';
import '../../../utils/app_config.dart';
import '../../../widgets/constants.dart';
import 'package:gwc_customer_web/widgets/dart_extensions.dart';
import 'package:intl/intl.dart';

class GetEvaluationScreen extends StatefulWidget {
  const GetEvaluationScreen({Key? key}) : super(key: key);

  @override
  State<GetEvaluationScreen> createState() => _GetEvaluationScreenState();
}

class _GetEvaluationScreenState extends State<GetEvaluationScreen> {
  final _pref = AppConfig().preferences;

  Future? _getEvaluationDataFuture;
  String userGender = "";

  @override
  void initState() {
    super.initState();
    _getEvaluationDataFuture = EvaluationFormService(repository: repository)
        .getEvaluationDataService();
    setState(() {
      userGender = _pref?.getString(AppConfig.User_gender) ?? "";
      debugPrint("User Gender : $userGender");
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Tab> tabs = [
      const Tab(text: "Personal"),
      const Tab(text: "Health"),
      const Tab(text: "Diet"),
      const Tab(text: "Food Habits"),
      const Tab(text: "Lifestyle"),
      const Tab(text: "Bowel"),
      const Tab(text: 'Sexual History'),
    ];

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        backgroundColor: profileBackGroundColor,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 3.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildAppBar(() {
                  Navigator.pop(context);
                }),
                SizedBox(height: 2.h),
                Text(
                  "Evaluation",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: kFontBold,
                    color: gBlackColor,
                    fontSize: 16.dp,
                  ),
                ),
                SizedBox(height: 1.h),
                TabBar(
                  labelColor: eUser().userFieldLabelColor,
                  unselectedLabelColor: eUser().userTextFieldColor,
                  // padding:  EdgeInsets.symmetric(horizontal: 3.w),
                  isScrollable: true,
                  indicatorColor: gsecondaryColor,
                  labelStyle: TextStyle(
                      fontFamily: kFontMedium,
                      color: gPrimaryColor,
                      fontSize: 15.dp),
                  unselectedLabelStyle: TextStyle(
                      fontFamily: kFontBook,
                      color: gHintTextColor,
                      fontSize: 12.dp),
                  tabAlignment: TabAlignment.start,
                  tabs: tabs,
                ),
                Expanded(
                  child: FutureBuilder(
                    future: _getEvaluationDataFuture,
                    builder: (_, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: buildCircularIndicator());
                      } else if (snapshot.hasData) {
                        if (snapshot.data.runtimeType ==
                            GetEvaluationDataModel) {
                          GetEvaluationDataModel model =
                              snapshot.data as GetEvaluationDataModel;
                          ChildGetEvaluationDataModel? model1 = model.data;
                          getDetails(model1);

                          List<Widget> tabViews = [
                            SingleChildScrollView(child: buildPersonalDetails(model1)),
                            SingleChildScrollView(child: buildHealthDetails(model1)),
                            SingleChildScrollView(child: buildDietDetails(model1)),
                            SingleChildScrollView(child: buildFoodHabitsDetails(model1)),
                            SingleChildScrollView(child: buildLifeStyleDetails(model1)),
                            SingleChildScrollView(child: buildBowelDetails(model1)),
                            SingleChildScrollView(child: buildSexualHistoryDetails(model1)),
                          ];

                          return TabBarView(children: tabViews);
                        } else {
                          ErrorModel model = snapshot.data as ErrorModel;
                          return Center(child: Text(model.message ?? ''));
                        }
                      } else if (snapshot.hasError) {
                        return Center(child: Text("Error: ${snapshot.error}"));
                      } else {
                        return const Center(child: Text("No data found"));
                      }
                    },
                  ),
                ),
                SizedBox(height: 1.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //   return Scaffold(
  //     backgroundColor: profileBackGroundColor,
  //     body: SafeArea(
  //       child: Padding(
  //         padding: EdgeInsets.symmetric(horizontal: 3.w),
  //         child: Column(
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           children: [
  //             buildAppBar(() {
  //               Navigator.pop(context);
  //             }),
  //             SizedBox(height: 2.h),
  //             Text(
  //               "Evaluation",
  //               textAlign: TextAlign.center,
  //               style: TextStyle(
  //                 fontFamily: kFontBold,
  //                 color: gBlackColor,
  //                 fontSize: 16.dp,
  //               ),
  //             ),
  //             SizedBox(height: 3.h),
  //             FutureBuilder(
  //                 future: _getEvaluationDataFuture,
  //                 builder: (_, snapshot) {
  //                   if (snapshot.hasData) {
  //                     print(snapshot.data);
  //                     print(snapshot.data.runtimeType);
  //                     if (snapshot.data.runtimeType == GetEvaluationDataModel) {
  //                       GetEvaluationDataModel model =
  //                           snapshot.data as GetEvaluationDataModel;
  //                       ChildGetEvaluationDataModel? model1 = model.data;
  //                       getDetails(model1);
  //                       return Expanded(
  //                         child: SingleChildScrollView(
  //                           child: Center(
  //                             child: SizedBox(
  //                               width:
  //                                   MediaQuery.of(context).size.shortestSide >
  //                                           600
  //                                       ? 40.w
  //                                       : double.maxFinite,
  //                               child: Column(
  //                                 children: [
  //                                   expansionTileWidget(
  //                                     "Personal Details",
  //                                     buildPersonalDetails(model1),
  //                                   ),
  //                                   expansionTileWidget(
  //                                     "Health",
  //                                     buildHealthDetails(model1),
  //                                   ),
  //                                   expansionTileWidget(
  //                                     "Diet",
  //                                     buildDietDetails(model1),
  //                                   ),
  //                                   expansionTileWidget(
  //                                     "Food Habits",
  //                                     buildFoodHabitsDetails(model1),
  //                                   ),
  //                                   expansionTileWidget(
  //                                     "Life Style",
  //                                     buildLifeStyleDetails(model1),
  //                                   ),
  //                                   expansionTileWidget(
  //                                     "Bowel Type",
  //                                     buildBowelDetails(model1),
  //                                   ),
  //                                 ],
  //                               ),
  //                             ),
  //                           ),
  //                         ),
  //                       );
  //                     } else {
  //                       ErrorModel model = snapshot.data as ErrorModel;
  //                       print(model.message);
  //                     }
  //                   } else if (snapshot.hasError) {
  //                     print("snapshot.error: ${snapshot.error}");
  //                   }
  //                   return Padding(
  //                     padding: EdgeInsets.symmetric(vertical: 20.h),
  //                     child: buildCircularIndicator(),
  //                   );
  //                 }),
  //           ],
  //         ),
  //         // Column(
  //         //   crossAxisAlignment: CrossAxisAlignment.start,
  //         //   children: [
  //         //     buildAppBar(() {
  //         //       Navigator.pop(context);
  //         //     }),
  //         //     SizedBox(height: 1.5.h),
  //         //     mainView(),
  //         //     Text(
  //         //       "Evaluation",
  //         //       textAlign: TextAlign.center,
  //         //       style: TextStyle(
  //         //         fontFamily: kFontBold,
  //         //         color: gBlackColor,
  //         //         fontSize: 16.dp,
  //         //       ),
  //         //     ),
  //         //     SizedBox(height: 3.h),
  //         //     FutureBuilder(
  //         //         future: _getEvaluationDataFuture,
  //         //         builder: (_, snapshot) {
  //         //           if (snapshot.hasData) {
  //         //             print(snapshot.data);
  //         //             print(snapshot.data.runtimeType);
  //         //             if (snapshot.data.runtimeType == GetEvaluationDataModel) {
  //         //               GetEvaluationDataModel model =
  //         //                   snapshot.data as GetEvaluationDataModel;
  //         //               ChildGetEvaluationDataModel? model1 = model.data;
  //         //               getDetails(model1);
  //         //               return Expanded(
  //         //                 child: SingleChildScrollView(
  //         //                   child: Center(
  //         //                     child: SizedBox( width:
  //         //                     MediaQuery.of(context).size.shortestSide > 600
  //         //                         ? 40.w
  //         //                         : double.maxFinite,
  //         //                       child: Column(
  //         //                         children: [
  //         //                           expansionTileWidget(
  //         //                             "Personal Details",
  //         //                             buildPersonalDetails(model1),
  //         //                           ),
  //         //                           expansionTileWidget(
  //         //                             "Health",
  //         //                             buildHealthDetails(model1),
  //         //                           ),
  //         //                           expansionTileWidget(
  //         //                             "Diet",
  //         //                             buildDietDetails(model1),
  //         //                           ),
  //         //                           expansionTileWidget(
  //         //                             "Food Habits",
  //         //                             buildFoodHabitsDetails(model1),
  //         //                           ),
  //         //                           expansionTileWidget(
  //         //                             "Life Style",
  //         //                             buildLifeStyleDetails(model1),
  //         //                           ),
  //         //                           expansionTileWidget(
  //         //                             "Bowel Type",
  //         //                             buildBowelDetails(model1),
  //         //                           ),
  //         //                         ],
  //         //                       ),
  //         //                     ),
  //         //                   ),
  //         //                 ),
  //         //               );
  //         //             } else {
  //         //               ErrorModel model = snapshot.data as ErrorModel;
  //         //               print(model.message);
  //         //             }
  //         //           } else if (snapshot.hasError) {
  //         //             print("snapshot.error: ${snapshot.error}");
  //         //           }
  //         //           return Padding(padding: EdgeInsets.symmetric(vertical: 20.h),child: buildCircularIndicator(),);
  //         //         }),
  //         //   ],
  //         // ),
  //       ),
  //     ),
  //   );
  // }

  Widget mainView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildAppBar(() {
          Navigator.pop(context);
        }),
        SizedBox(height: 1.5.h),
        mainView(),
        Text(
          "Evaluation",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: kFontBold,
            color: gBlackColor,
            fontSize: 16.dp,
          ),
        ),
        SizedBox(height: 3.h),
        FutureBuilder(
            future: _getEvaluationDataFuture,
            builder: (_, snapshot) {
              if (snapshot.hasData) {
                print(snapshot.data);
                print(snapshot.data.runtimeType);
                if (snapshot.data.runtimeType == GetEvaluationDataModel) {
                  GetEvaluationDataModel model =
                      snapshot.data as GetEvaluationDataModel;
                  ChildGetEvaluationDataModel? model1 = model.data;
                  getDetails(model1);
                  return Expanded(
                    child: SingleChildScrollView(
                      child: Center(
                        child: SizedBox(
                          width: MediaQuery.of(context).size.shortestSide > 600
                              ? 40.w
                              : double.maxFinite,
                          child: Column(
                            children: [
                              expansionTileWidget(
                                "Personal Details",
                                buildPersonalDetails(model1),
                              ),
                              expansionTileWidget(
                                "Health",
                                buildHealthDetails(model1),
                              ),
                              expansionTileWidget(
                                "Diet",
                                buildDietDetails(model1),
                              ),
                              expansionTileWidget(
                                "Food Habits",
                                buildFoodHabitsDetails(model1),
                              ),
                              expansionTileWidget(
                                "Life Style",
                                buildLifeStyleDetails(model1),
                              ),
                              expansionTileWidget(
                                "Bowel Type",
                                buildBowelDetails(model1),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                } else {
                  ErrorModel model = snapshot.data as ErrorModel;
                  print(model.message);
                }
              } else if (snapshot.hasError) {
                print("snapshot.error: ${snapshot.error}");
              }
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 20.h),
                child: buildCircularIndicator(),
              );
            }),
      ],
    );
  }

  expansionTileWidget(String title, Widget child) {
    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: Card(
        child: ExpansionTile(
          expandedAlignment: Alignment.topLeft,
          backgroundColor: gWhiteColor,
          shape: Border.all(color: gGreyColor, width: 1),
          title: Text(
            title,
            style: TextStyle(
              color: gTextColor,
              fontSize: 14.dp,
              fontFamily: kFontMedium,
            ),
          ),
          children: [
            Padding(
              padding: EdgeInsets.only(left: 3.w, bottom: 2.h, right: 3.w),
              child: child,
            )
          ],
        ),
      ),
    );
  }

  buildPersonalDetails(ChildGetEvaluationDataModel? model) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 2.h),
        buildLabelTextField("Full Name:", fontSize: questionFont),
        SizedBox(height: 1.h),
        Row(
          children: [
            buildContainer(model?.patient?.user?.fname ?? ''),
            SizedBox(width: 2.w),
            buildContainer(model?.patient?.user?.lname ?? ''),
          ],
        ),
        SizedBox(height: 2.h),
        buildLabelTextField('Marital Status:', fontSize: questionFont),
        SizedBox(height: 1.h),
        buildListTile(
          model?.patient?.maritalStatus.toString().capitalize() ?? "",
        ),
        SizedBox(height: 1.h),
        buildLabelTextField('Phone Number', fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.patient?.user?.phone ?? ''),
        SizedBox(height: 1.h),
        buildLabelTextField('Email ID', fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.patient?.user?.email ?? ''),
        SizedBox(height: 1.h),
        buildLabelTextField('Age', fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.patient?.user?.age ?? ''),
        SizedBox(height: 1.h),
        buildLabelTextField('Gender', fontSize: questionFont),
        SizedBox(height: 1.h),
        buildListTile(
            model?.patient?.user?.gender.toString().capitalize() ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField('Date Of Birth', fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(DateFormat("dd/MM/yyyy").format(DateTime.parse("${model?.dateOfBirth}"))),
        SizedBox(height: 1.h),
        buildLabelTextField('Time Of Birth', fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.timeOfBirth.toString().capitalize() ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField('Profession', fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.patient?.user?.profession ?? ''),
        SizedBox(height: 1.h),
        buildLabelTextField('Address', fontSize: questionFont),
        SizedBox(height: 1.h),
        Row(
          children: [
            buildContainer("${model?.patient?.user?.address ?? ''},"),
            SizedBox(width: 1.w),
            buildContainer(model?.patient?.address2 ?? ''),
          ],
        ),
        SizedBox(height: 1.h),
        buildLabelTextField('Pin Code', fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.patient?.user?.pincode ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField('City', fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.patient?.city ?? ''),
        SizedBox(height: 1.h),
        buildLabelTextField('State', fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.patient?.state ?? ''),
        SizedBox(height: 1.h),
        buildLabelTextField('Country', fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.patient?.country ?? ''),
      ],
    );
  }

  buildHealthDetails(ChildGetEvaluationDataModel? model) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 2.h),
        buildLabelTextField('Weight In Kgs', fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.weight ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField('Height In Feet & Inches', fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.height ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField(
            'Brief Paragraph About Your Current Complaints Are & What You Are Looking To Heal Here',
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.healthProblem ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField('Please Check All That Apply To You',
            fontSize: questionFont),
        SizedBox(height: 1.h),
        showSelectedHealthBox(),
        buildContainer(model?.listProblemsOther ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField('Please Check All That Apply To You',
            fontSize: questionFont),
        SizedBox(height: 1.h),
        showSelectedHealthBox2(),
        SizedBox(height: 1.h),
        buildLabelTextField('Tongue Coating', fontSize: questionFont),
        SizedBox(height: 1.h),
        buildListTile("${model?.tongueCoating}"),
        buildContainer(model?.tongueCoatingOther ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField(
            "Has Frequency Of Urination Increased Or Decreased In The Recent Past",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildListTile("${model?.anyUrinationIssue}"),
        SizedBox(height: 1.h),
        buildLabelTextField("Urine Color", fontSize: questionFont),
        SizedBox(height: 1.h),
        buildListTile("${model?.urineColor.toString().capitalize()}"),
        buildContainer(model?.urineColorOther ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField("Urine Smell", fontSize: questionFont),
        SizedBox(height: 1.h),
        showSelectedUrinSmellList(),
        SizedBox(height: 1.h),
        buildContainer(model?.urineSmellOther ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField("What Does Your Urine Look Like",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildListTile("${model?.urineLookLike}"),
        SizedBox(height: 1.h),
        buildContainer(model?.urineLookLikeOther ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField("Which one is the closest match to your stool",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        ListView(
          shrinkWrap: true,
          physics: const BouncingScrollPhysics(),
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                height: 35.h,
                child: const Image(
                  image: AssetImage("assets/images/stool_image.png"),
                  fit: BoxFit.contain,
                ),
              ),
            ),
            SizedBox(height: 1.h),
            buildListTile("${model?.closestStoolType}"),
          ],
        ),
        SizedBox(height: 1.h),
        buildLabelTextField("Medical Interventions Done Before",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        showSelectedMedicalInterventionsList(),
        SizedBox(height: 1.h),
        buildContainer(model?.anyMedicalIntervationDoneBeforeOther ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField(
            'Any Medications/Supplements/Inhalers/Contraceptives You Consume At The Moment',
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.anyMedicationConsumeAtMoment ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField(
            'Holistic/Alternative Therapies You Have Been Through & When (Ayurveda, Homeopathy) ',
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.anyTherapiesHaveDoneBefore ?? ""),
        SizedBox(height: 2.h),
      ],
    );
  }

  buildSexualHistoryDetails(ChildGetEvaluationDataModel? model){
    if(userGender == "female") {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 2.h),
          Text(
            "Menstrual and sexual history Questions",
            textAlign: TextAlign.start,
            style: TextStyle(
                fontFamily: kFontBold,
                color: gBlackColor,
                fontSize: fontSize20,),
          ),
          SizedBox(height: 2.h),
          buildLabelTextField("LMP(Last date of menstrual period)",
              fontSize: questionFont),
          SizedBox(height: 1.h),
          buildContainer("${model?.lmp}"),
          SizedBox(height: 1.h),
          buildLabelTextField("Cycle length", fontSize: questionFont),
          SizedBox(height: 1.h),
          buildContainer("${model?.cycleLength}"),
          SizedBox(height: 1.h),
          buildLabelTextField("Cycle duration", fontSize: questionFont),
          SizedBox(height: 1.h),
          buildContainer("${model?.cycleDuration}"),
          SizedBox(height: 1.h),
          buildLabelTextField("Any Clots present:", fontSize: questionFont),
          SizedBox(height: 1.h),
          buildListTile("${model?.anyClotsPresent}"),
          SizedBox(height: 1.h),
          buildLabelTextField("Cramps during periods:", fontSize: questionFont),
          SizedBox(height: 1.h),
          buildListTile("${model?.crampsDuringPeriods}"),
          SizedBox(height: 1.h),
          buildLabelTextField("Vaginal discharge", fontSize: questionFont),
          SizedBox(height: 1.h),
          buildListTile("${model?.vaginalDischarge}"),
          SizedBox(height: 1.h),
          if (model?.vaginalDischarge == "yes")
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildLabelTextField(
                    "what is the colour", fontSize: questionFont),
                SizedBox(height: 1.h),
                buildContainer("${model?.dischargeColour}"),
                SizedBox(height: 1.h),
              ],
            ),
          buildLabelTextField("Regularity", fontSize: questionFont),
          SizedBox(height: 1.h),
          buildListTile("${model?.regularity}"),
          SizedBox(height: 1.h),
          buildLabelTextField("Obstetric history", fontSize: questionFont),
          SizedBox(height: 1.h),
          buildContainer("${model?.obstetricHistory}"),
          SizedBox(height: 3.h),

          //female
          Text(
            "Female Sexual History",
            textAlign: TextAlign.start,
            style: TextStyle(
                fontFamily: kFontBold,
                color: gBlackColor,
                fontSize: fontSize20,),
          ),
          buildFemaleDetails(model),
        ],
      );
    }else{
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 2.h),
          Text(
            "Male Sexual History",
            textAlign: TextAlign.start,
            style: TextStyle(
                fontFamily: kFontBold,
                color: gBlackColor,
                fontSize: fontSize20,
            ),
          ),
          buildMaleDetails(model),
        ],
      );
    }
  }

  buildDietDetails(ChildGetEvaluationDataModel? model) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 2.h),
        buildLabelTextField(
            "To Customize Your Meal Plans & Make It As Simple & Easy For You To Follow As Possible",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        Visibility(
          visible: model?.vegNonVegVegan != null,
          child: buildListTile(
            model?.vegNonVegVegan.toString().trim().toTitleCase() ?? "",
          ),
        ),
        Visibility(
          visible: model?.vegNonVegVeganOther != null,
          child: buildContainer(model?.vegNonVegVeganOther ?? ""),
        ),
        buildLabelTextField(
            "What Do You Usually Have As Your Morning Beverage/Snack",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.earlyMorning ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField("What Do You Usually Have For Breakfast",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.breakfast ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField(
            "What Do You Usually Have For Mid-Day Snack/Beverage",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.midDay ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField("What Do You Usually Have For Lunch",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.lunch ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField(
            "What Do You Usually Have For Evening Snack/Beverage",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.evening ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField("What Do You Usually Have For Dinner",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.dinner ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField("What Do You Usually Have Post Dinner/Beverage",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.postDinner ?? ""),
        // Row(
        //   children: [
        //     Radio(
        //       value: "1-2",
        //       activeColor: kPrimaryColor,
        //       groupValue: model?.noGalssesDay,
        //       onChanged: (value) {},
        //     ),
        //     Text(
        //       '1-2',
        //       style: buildTextStyle(),
        //     ),
        //     SizedBox(width: 3.w),
        //     Radio(
        //       value: "3-4",
        //       activeColor: kPrimaryColor,
        //       groupValue: model?.noGalssesDay,
        //       onChanged: (value) {},
        //     ),
        //     Text(
        //       '3-4',
        //       style: buildTextStyle(),
        //     ),
        //     SizedBox(width: 3.w),
        //     Radio(
        //         value: "6-8",
        //         groupValue: model?.noGalssesDay,
        //         activeColor: kPrimaryColor,
        //         onChanged: (value) {}),
        //     Text(
        //       "6-8",
        //       style: buildTextStyle(),
        //     ),
        //     SizedBox(width: 3.w),
        //     Radio(
        //         value: "9+",
        //         groupValue: model?.noGalssesDay,
        //         activeColor: kPrimaryColor,
        //         onChanged: (value) {}),
        //     Text(
        //       "9+",
        //       style: buildTextStyle(),
        //     ),
        //   ],
        // ),
        SizedBox(height: 2.h),
      ],
    );
  }

  buildFoodHabitsDetails(ChildGetEvaluationDataModel? model) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 2.h),
        buildLabelTextField(
            "Do Certain Food Affect Your Digestion? If So Please Provide Details.",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.mentionIfAnyFoodAffectsYourDigesion ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField(
            "Do You Follow Any Special Diet(Keto,Etc)? If So Please Provide Details",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.anySpecialDiet ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField(
            "Do You Have Any Known Food Allergy? If So Please Provide Details.",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.anyFoodAllergy ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField(
            "Do You Have Any Known Intolerance? If So Please Provide Details.",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.anyIntolerance ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField(
            "Do You Have Any Severe Food Cravings? If So Please Provide Details.",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.anySevereFoodCravings ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField(
            "Do You Dislike Any Food?Please Mention All Of Them",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer(model?.anyDislikeFood ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField("How Many Glasses Of Water Do You Have A Day?",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildListTile("${model?.noGalssesDay}"),
        SizedBox(height: 2.h),
      ],
    );
  }

  buildLifeStyleDetails(ChildGetEvaluationDataModel? model) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 2.h),
        buildLabelTextField("Habits Or Addiction", fontSize: questionFont),
        SizedBox(height: 1.h),
        showSelectedHabitsList(),
        buildContainer(model?.anyHabbitOrAddictionOther ?? ""),
        SizedBox(height: 2.h),
      ],
    );
  }

  buildBowelDetails(ChildGetEvaluationDataModel? model) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 2.h),
        buildLabelTextField("What is your after meal preference?",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildListTile("${model?.afterMealPreference}"),
        buildContainer(model?.afterMealPreferenceOther ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField("Hunger Pattern", fontSize: questionFont),
        SizedBox(height: 1.h),
        buildListTile("${model?.hungerPattern}"),
        buildContainer(model?.hungerPatternOther ?? ""),
        SizedBox(height: 1.h),
        buildLabelTextField("Bowel Pattern", fontSize: questionFont),
        SizedBox(height: 1.h),
        buildListTile("${model?.bowelPattern}"),
        buildContainer(model?.bowelPatternOther ?? ""),
        SizedBox(height: 1.h),
      ],
    );
  }

  buildMaleDetails(ChildGetEvaluationDataModel? model){
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 2.h),
        buildLabelTextField("Are you currently sexually active?",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildListTile("${model?.sexuallyActive}"),
        SizedBox(height: 1.h),
        buildLabelTextField("Sexual drive", fontSize: questionFont),
        SizedBox(height: 1.h),
        buildListTile("${model?.sexualDrive}"),
        SizedBox(height: 1.h),
        buildLabelTextField(
            "Libido erection Quality:- Stable/Excessive/Weak",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer("${model?.libidoErectionQuality}"),
        SizedBox(height: 1.h),
        buildLabelTextField(
            "Premature/Delayed ejaculation:?",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildListTile("${model?.ejaculationIssue}"),
        SizedBox(height: 1.h),
        buildLabelTextField(
            "Pain or Burning post Coitus(Intercourse)?",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer("${model?.painBurningPostCoitus}"),
        SizedBox(height: 1.h),
        buildLabelTextField(
            "Weight gain, sluggishness, or excessive sleep associated with low libido?",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer("${model?.lowLibidoSymptoms}"),
        SizedBox(height: 1.h),
        buildLabelTextField(
            "Abdominal or pelvic heaviness after meals or stress?",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer("${model?.abdominalPelvicHeaviness}"),
        SizedBox(height: 1.h),
      ],
    );
  }
  buildFemaleDetails(ChildGetEvaluationDataModel? model){
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 2.h),
        buildLabelTextField("Are you currently sexually active?",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildListTile("${model?.sexuallyActive}"),
        SizedBox(height: 1.h),
        buildLabelTextField("Sexual drive", fontSize: questionFont),
        SizedBox(height: 1.h),
        buildListTile("${model?.sexualDrive}"),
        SizedBox(height: 1.h),
        buildLabelTextField(
            "Abdominal pain, bloating or gas after coitus(Intercourse)?",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer("${model?.coitusPainBloatingGas}"),
        SizedBox(height: 1.h),
        buildLabelTextField(
            "Any pain before, during or after coitus(Intercourse)?",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer("${model?.coitusPain}"),
        SizedBox(height: 1.h),
        buildLabelTextField(
            "Any burning sensation post coitus(Intercourse)?",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer("${model?.coitusBurningSensation}"),
        SizedBox(height: 1.h),
        buildLabelTextField(
            "Lethargy or dullness after coitus(Intercourse)?",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer("${model?.coitusLethargyDullness}"),
        SizedBox(height: 1.h),
        buildLabelTextField(
            "Lethargy or dullness after coitus(Intercourse)?",
            fontSize: questionFont),
        SizedBox(height: 1.h),
        buildContainer("${model?.coitusFrequentInfections}"),
        SizedBox(height: 1.h),
      ],
    );
  }

  buildLabelTextField(String name,
      {double? fontSize, double textScleFactor = 0.9, Key? key}) {
    return RichText(
      key: key,
      text: TextSpan(
        text: name,
        style: TextStyle(
          fontSize: 14.dp,
          color: gBlackColor,
          height: 1.35,
          fontFamily: kFontBook,
        ),
        children: [
          TextSpan(
            text: ' *',
            style: TextStyle(
              fontSize: 13.dp,
              color: kPrimaryColor,
              fontFamily: "PoppinsSemiBold",
            ),
          ),
        ],
      ),
      textScaler: TextScaler.linear(textScleFactor),
    );
  }

  buildContainer(String title) {
    return Text(
      title,
      textAlign: TextAlign.start,
      style:
          TextStyle(fontFamily: kFontBold, color: gBlackColor, fontSize: 14.dp),
    );
  }

  buildListTile(String title) {
    return ListTile(
      visualDensity: const VisualDensity(vertical: -3), // to compact
      minVerticalPadding: 0,
      minLeadingWidth: 30,
      horizontalTitleGap: 0,
      dense: true,
      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
      leading: const Icon(
        Icons.radio_button_checked,
        color: gsecondaryColor,
      ),
      title: Text(
        title,
        style: TextStyle(
            fontFamily: kFontBold, color: gBlackColor, fontSize: 14.dp),
      ),
    );
  }

  List selectedHealthCheckBox1 = [];
  List selectedHealthCheckBox2 = [];
  List selectedUrinSmellList = [];
  List selectedmedicalInterventionsDoneBeforeList = [];
  List selectedHabitCheckBoxList = [];

  showSelectedHealthBox() {
    print("selectedHealthCheckBox1: $selectedHealthCheckBox1");
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: selectedHealthCheckBox1.length,
      itemBuilder: (context, index) {
        return ListTile(
          visualDensity: const VisualDensity(vertical: -3), // to compact
          minVerticalPadding: 0,
          minLeadingWidth: 30,
          horizontalTitleGap: 0,
          dense: true,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 0, horizontal: 10),

          leading: const SizedBox(
            width: 15,
            child: Icon(
              Icons.check_box_outlined,
              color: gsecondaryColor,
            ),
          ),
          title: Text(
            selectedHealthCheckBox1[index] ?? "",
            style: TextStyle(
                fontFamily: kFontBold, color: gBlackColor, fontSize: 14.dp),
          ),
        );
      },
    );
  }

  showSelectedHealthBox2() {
    print("selectedHealthCheckBox2: $selectedHealthCheckBox2");
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: selectedHealthCheckBox2.length,
      itemBuilder: (context, index) {
        return ListTile(
          visualDensity: const VisualDensity(vertical: -3), // to compact
          minVerticalPadding: 0,
          minLeadingWidth: 30,
          horizontalTitleGap: 0,
          dense: true,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
          leading: const Icon(
            Icons.check_box_outlined,
            color: gsecondaryColor,
          ),
          title: Text(
            selectedHealthCheckBox2[index] ?? "",
            style: TextStyle(
                fontFamily: kFontBold, color: gBlackColor, fontSize: 14.dp),
          ),
        );
      },
    );
  }

  showSelectedUrinSmellList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: selectedUrinSmellList.length,
      itemBuilder: (context, index) {
        return ListTile(
          visualDensity: const VisualDensity(vertical: -3), // to compact
          minVerticalPadding: 0,
          minLeadingWidth: 30,
          horizontalTitleGap: 0,
          dense: true,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
          leading: const Icon(
            Icons.check_box_outlined,
            color: gsecondaryColor,
          ),
          title: Text(
            selectedUrinSmellList[index] ?? "",
            style: TextStyle(
                fontFamily: kFontBold, color: gBlackColor, fontSize: 14.dp),
          ),
        );
      },
    );
  }

  showSelectedMedicalInterventionsList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: selectedmedicalInterventionsDoneBeforeList.length,
      itemBuilder: (context, index) {
        return ListTile(
          visualDensity: const VisualDensity(vertical: -3), // to compact
          minVerticalPadding: 0,
          minLeadingWidth: 30,
          horizontalTitleGap: 0,
          dense: true,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
          leading: const Icon(
            Icons.check_box_outlined,
            color: gsecondaryColor,
          ),
          title: Text(
            selectedmedicalInterventionsDoneBeforeList[index] ?? "",
            style: TextStyle(
                fontFamily: kFontBold, color: gBlackColor, fontSize: 14.dp),
          ),
        );
      },
    );
  }

  showSelectedHabitsList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: selectedHabitCheckBoxList.length,
      itemBuilder: (context, index) {
        return ListTile(
          visualDensity: const VisualDensity(vertical: -3), // to compact
          minVerticalPadding: 0,
          minLeadingWidth: 30,
          horizontalTitleGap: 0,
          dense: true,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
          leading: const Icon(
            Icons.check_box_outlined,
            color: gsecondaryColor,
          ),
          title: Text(
            selectedHabitCheckBoxList[index] ?? "",
            style: TextStyle(
                fontFamily: kFontBold, color: gBlackColor, fontSize: 14.dp),
          ),
        );
      },
    );
  }

  List<String> splitString(String input) {
    List<String> splitStrings = [];

    // Regular expression pattern to match commas outside of parentheses
    RegExp pattern = RegExp(r',(?![^(]*\))');

    // Split the string using the regex pattern
    Iterable<Match> matches = pattern.allMatches(input);
    int start = 0;
    for (Match match in matches) {
      String substring = input.substring(start, match.end).trim();
      splitStrings.add(substring);
      start = match.end;
    }

    // Add the remaining part of the string
    String remaining = input.substring(start).trim();
    splitStrings.add(remaining);

    return splitStrings;
  }

  void getDetails(ChildGetEvaluationDataModel? model) {
    //---- health checkbox1 ----//
    print(model?.listProblems);
    print("health1");
    List lifeStyle = splitString(jsonDecode("${model?.listProblems}")
        .toString()
        .replaceAll('[', '')
        .replaceAll(']', ''));
    print("lifeStyle: $lifeStyle");
    selectedHealthCheckBox1 = lifeStyle;
    print("selectedHealthCheckBox1: $selectedHealthCheckBox1");

    //---- health checkbox2 ----//
    print(model?.listBodyIssues);
    List lifeStyle1 = jsonDecode("${model?.listBodyIssues}")
        .toString()
        .replaceAll('[', '')
        .replaceAll(']', '')
        .split(',');
    print(lifeStyle1);
    selectedHealthCheckBox2 = lifeStyle1;
    print("selectedHealthCheckBox2: $selectedHealthCheckBox2");

    //---- urineSmell ----//
    print(model?.urineSmell);
    List lifeStyle2 = jsonDecode("${model?.urineSmell}")
        .toString()
        .replaceAll('[', '')
        .replaceAll(']', '')
        .split(',');
    print(lifeStyle2);
    selectedUrinSmellList = lifeStyle2;
    print("selectedUrinSmellList: $selectedUrinSmellList");

    //---- anyMedicalIntervationDoneBefore ----//
    print(model?.anyMedicalIntervationDoneBefore);
    List lifeStyle3 = jsonDecode("${model?.anyMedicalIntervationDoneBefore}")
        .toString()
        .replaceAll('[', '')
        .replaceAll(']', '')
        .split(',');
    print(lifeStyle3);
    selectedmedicalInterventionsDoneBeforeList = lifeStyle3;
    print(
        "selectedmedicalInterventionsDoneBeforeList: $selectedmedicalInterventionsDoneBeforeList");

    //---- selectedHabitCheckBoxList ----//
    print(model?.anyHabbitOrAddiction);
    List lifeStyle4 = jsonDecode("${model?.anyHabbitOrAddiction}")
        .toString()
        .replaceAll('[', '')
        .replaceAll(']', '')
        .split(',');
    print(lifeStyle4);
    selectedHabitCheckBoxList = lifeStyle4;
    print("selectedHabitCheckBoxList: $selectedHabitCheckBoxList");
  }

  final EvaluationFormRepository repository = EvaluationFormRepository(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );
}
