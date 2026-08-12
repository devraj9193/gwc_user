import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_customer_web/utils/app_config.dart';
import 'package:gwc_customer_web/utils/opacity_to_alpha.dart';
import 'package:gwc_customer_web/utils/responsive_helper.dart';
import 'package:gwc_customer_web/widgets/loading_indicator.dart';
import 'package:provider/provider.dart';

import '../../controllers/providers/explanation_call_provider.dart';
import '../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../widgets/button_widget.dart';
import '../../widgets/constants.dart';

class ExpCallScreen extends StatefulWidget {
  const ExpCallScreen({
    Key? key,
  }) : super(key: key);

  @override
  State<ExpCallScreen> createState() => _ExpCallScreenState();
}

class _ExpCallScreenState extends State<ExpCallScreen> {
  String selectedApiDate = "";
  String selectedFromTime = "";
  String selectedToTime = "";

  @override
  void initState() {
    super.initState();

    final today = DateTime.now();

    selectedDate = today.day;
    currentMonth = DateTime(today.year, today.month);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider =
          Provider.of<ExplanationCallProvider>(context, listen: false);

      String formattedDate =
          "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";

      await provider.fetchBookedCallSlots(context);
      await provider.fetchCallSlots(context, formattedDate);

      selectedApiDate = formattedDate;
    });
  }

  final List<String> days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];

  int selectedDate = 4;
  String selectedTime = '9:00 AM';

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final provider = context.watch<ExplanationCallProvider>();

    return Scaffold(
      backgroundColor: gBgColor,
      appBar: CommonAppBarWidget(
        showLogo: true,
        onBackTap: () => Navigator.pop(context),
      ),
      body: provider.isLoading(ExplanationCallLoading.bookedSlots) ? Center(child: LoadingIndicator()) : Padding(
        padding: const EdgeInsets.all(16),
        child: responsive.isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 4, child: leftSection()),
                  const SizedBox(width: 20),
                  Expanded(flex: 8, child: rightSection()),
                ],
              )
            : SingleChildScrollView(
                child: Column(
                  children: [
                    leftSection(),
                    const SizedBox(height: 20),
                    rightSection(),
                  ],
                ),
              ),
      ),
    );
  }

  /// 🔹 LEFT SECTION
  Widget leftSection() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Schedule Your\nExplanation Call",
            style: TextStyle(
              fontSize: fontSize20,
              fontFamily: fontBold,
              color: gBlackColor,
            ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            "Select a time that works best for you.",
            style: TextStyle(
              color: gGreyColor,
              fontSize: fontSize12,
              fontFamily: fontMedium,
            ),
          ),
          SizedBox(height: 1.h),
          Card(
            color: gWhiteColor,
            elevation: 1,
            shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.8)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
                width: 1,
              ),
            ),
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.access_time, color: Colors.red),
                  SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Duration", style: TextStyle(color: Colors.grey)),
                      Text("20-minute call",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  )
                ],
              ),
            ),
          ),
          SizedBox(height: 1.h),
          scheduledSection(),
          SizedBox(height: 1.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              "https://images.unsplash.com/photo-1497366216548-37526070297c",
              height: 250,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }

  /// 🔹 RIGHT SECTION
  Widget rightSection() {
    return Card(
      color: gWhiteColor,
      elevation: 1,
      shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.8)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(child: calendarSection()),
                  const SizedBox(width: 20),
                  Expanded(child: timeSection()),
                ],
              ),
            ),
          ),
          footer(),
        ],
      ),
    );
  }

  DateTime currentMonth = DateTime.now();

  List<String> monthNames = [
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December"
  ];

  /// 🔹 CALENDAR
  Widget calendarSection() {
    final provider = context.watch<ExplanationCallProvider>();

    DateTime now = currentMonth;
    DateTime today = DateTime.now();

    int daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);
    DateTime firstDay = DateTime(now.year, now.month, 1);
    int startWeekday = firstDay.weekday;

    List<int> daysList = List.generate(daysInMonth, (i) => i + 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// 🔹 HEADER
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "${monthNames[now.month - 1]} ${now.year}",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left, size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    setState(() {
                      currentMonth = DateTime(now.year, now.month - 1);
                    });
                  },
                ),
                const SizedBox(width: 6),
                IconButton(
                  icon: const Icon(Icons.chevron_right, size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    setState(() {
                      currentMonth = DateTime(now.year, now.month + 1);
                    });
                  },
                ),
              ],
            )
          ],
        ),

        const SizedBox(height: 6),

        /// 🔹 DAYS HEADER
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 7,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 2,
          ),
          itemBuilder: (_, index) {
            return Center(
              child: Text(
                days[index],
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.grey,
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 4),

        /// 🔹 DATES GRID
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: daysList.length + (startWeekday - 1),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            childAspectRatio: 1.2,
          ),
          itemBuilder: (_, index) {
            if (index < startWeekday - 1) {
              return const SizedBox();
            }

            int day = daysList[index - (startWeekday - 1)];

            DateTime cellDate = DateTime(now.year, now.month, day);

            bool isPast = cellDate.isBefore(
              DateTime(today.year, today.month, today.day),
            );

            bool isSelected = selectedDate == day &&
                now.month == today.month &&
                now.year == today.year;

            return GestureDetector(
              onTap: isPast
                  ? null
                  : () async {
                      setState(() {
                        selectedDate = day;
                      });

                      String formattedDate =
                          "${now.year}-${now.month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}";

                      selectedApiDate = formattedDate; // ✅ IMPORTANT

                      final provider = Provider.of<ExplanationCallProvider>(
                          context,
                          listen: false);

                      await provider.fetchCallSlots(context, formattedDate);
                    },
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? Colors.red : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: provider.isLoading(ExplanationCallLoading.slots) &&
                        isSelected
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        "$day",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isPast
                              ? Colors.grey
                              : isSelected
                                  ? Colors.white
                                  : Colors.black,
                        ),
                      ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget scheduledSection() {
    final provider = context.watch<ExplanationCallProvider>();
    final bookedSlots = provider.bookedSlots;

    if (bookedSlots.isEmpty) {
      return const SizedBox();
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.red.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// 🔥 HEADER
          const Row(
            children: [
              Icon(Icons.event_available, color: Colors.red, size: 18),
              SizedBox(width: 6),
              Text(
                "Scheduled Calls",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.red,
                ),
              ),
            ],
          ),

          SizedBox(height: 2.h),

          /// 🔥 LIST
          ListView.separated(
            itemCount: bookedSlots.length,
            shrinkWrap: true,
            separatorBuilder: (_, __) => Divider(height: 1.5.h),
            itemBuilder: (context, index) {
              final slot = bookedSlots[index];

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// 🔥 LEFT TIMELINE DOT
                  Column(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                      if (index != bookedSlots.length - 1)
                        Container(
                          width: 1,
                          height: 40,
                          color: Colors.red.withOpacity(0.3),
                        ),
                    ],
                  ),

                  const SizedBox(width: 10),

                  /// 🔥 CONTENT
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// DATE + STATUS
                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              slot.date ?? "",
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            /// STATUS CHIP
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.green.withOpacity(0.1),
                                borderRadius:
                                BorderRadius.circular(20),
                              ),
                              child: Text(
                                slot.status ?? "Booked",
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.green,
                                ),
                              ),
                            )
                          ],
                        ),

                        const SizedBox(height: 4),

                        /// TIME
                        Row(
                          children: [
                            const Icon(Icons.access_time,
                                size: 13, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              "${slot.fromTime} - ${slot.toTime}",
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
  /// 🔹 TIME SLOTS
  Widget timeSection() {
    final provider = context.watch<ExplanationCallProvider>();
    final slots = provider.explanationCall?.slots ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Available Times • ${provider.explanationCall?.date ?? ''}",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 2.h),
        if (provider.isLoading(ExplanationCallLoading.slots))
          Padding(
              padding: EdgeInsets.symmetric(vertical: 20.h),
              child: const LoadingIndicator())
        else if (slots.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 20.h),
            child: const Center(child: Text("No slots available")),
          )
        else
          Expanded(
            child: SingleChildScrollView(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  double itemWidth = (constraints.maxWidth - 10) / 2;

                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: slots.map((slot) {
                      String label = slot.label ?? "";
                      bool isSelected = selectedTime == label;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedTime = label;
                            selectedFromTime = slot.slotStart ?? "";
                            selectedToTime = slot.slotEnd ?? "";
                          });
                        },
                        child: SizedBox(
                          width: itemWidth,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              vertical: 1.5.h,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.red
                                  : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: fontSize12,
                                    color:
                                        isSelected ? gWhiteColor : gBlackColor,
                                    fontFamily:
                                        isSelected ? fontMedium : fontBook,
                                  ),
                                ),
                                if (isSelected) ...[
                                  SizedBox(width: 0.5.w),
                                  Icon(Icons.check,
                                      color: gWhiteColor, size: 1.5.h),
                                ]
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  /// 🔹 FOOTER
  Widget footer() {
    final provider = context.watch<ExplanationCallProvider>();

    bool hasBooking = provider.bookedSlots.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.06)),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            children: [
              Icon(Icons.language, size: 16, color: Colors.grey),
              SizedBox(width: 5),
              Text("Timezone: UTC+1", style: TextStyle(color: Colors.grey)),
            ],
          ),
          ButtonWidget(
            onPressed: () async {
              if (selectedApiDate.isEmpty || selectedFromTime.isEmpty) {
                AppConfig().showSnackbar(context, "Please select slot");
                return;
              }

              Map<String, dynamic> payload = {
                "date": selectedApiDate,
                "from_time": selectedFromTime,
                "to_time": selectedToTime,
              };

              await provider.bookCallSlot(
                context,
                payload: payload,
              );
            },

            /// 🔥 CHANGE BUTTON TEXT
            text: hasBooking ? "Reschedule" : "Confirm Booking",

            isLoading: provider.isLoading(ExplanationCallLoading.bookSlots),
          ),
        ],
      ),
    );
  }
}
