import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../controllers/models/orientation_call_slots_model/orientation_call_appointment_details_model.dart';
import '../../controllers/models/orientation_call_slots_model/orientation_call_slots_model.dart';
import '../../controllers/providers/orientation_call_provider.dart';
import '../../utils/app_config.dart';
import '../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../widgets/button_widgets/button_widget.dart';
import '../../widgets/constants.dart';
import '../../widgets/loading_indicator.dart';

class OrientationCallScreen extends StatefulWidget {
  const OrientationCallScreen({
    Key? key
  }) : super(key: key);

  @override
  State<OrientationCallScreen> createState() => _OrientationCallScreenState();
}

class _OrientationCallScreenState extends State<OrientationCallScreen> {
  static const Color primaryColor = Color(0xFF299C69);

  OrientationSlots? selectedSlot;

  DateTime selectedDate = DateUtils.dateOnly(DateTime.now());

  late final List<DateTime> calendarDates = List.generate(30,
      (index) => DateUtils.dateOnly(DateTime.now()).add(Duration(days: index)));

  @override
  void initState() {
    super.initState();

    selectedDate = DateUtils.dateOnly(DateTime.now());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final date = DateFormat('yyyy-MM-dd').format(selectedDate);

      final provider = context.read<OrientationCallProvider>();

      // Initially hit both APIs
      provider.fetchSlots(context, date);
      provider.fetchAppointmentDetails(context);
    });
  }

  // ============================================================
  // LOAD BOTH APIS
  // ============================================================

  Future<void> _loadDateData(DateTime date) async {
    final provider = context.read<OrientationCallProvider>();

    final formattedDate = DateFormat('yyyy-MM-dd').format(date);

    // Clear selected slot while changing date
    setState(() {
      selectedSlot = null;
    });

    // Hit both APIs
    await Future.wait([provider.fetchSlots(context, formattedDate)]);

    if (!mounted) return;

    // Appointment returned for this date
    final appointment = provider.appointmentDetails;

    if (appointment != null) {
      _selectExistingAppointmentSlot(appointment, provider.slots);
    }
  }

  // ============================================================
  // FIND EXISTING APPOINTMENT SLOT
  // ============================================================

  void _selectExistingAppointmentSlot(
      Appointment appointment, List<OrientationSlots> slots) {
    if (appointment.fromTime == null || appointment.toTime == null) {
      return;
    }

    OrientationSlots? matchedSlot;

    for (final slot in slots) {
      final start = slot.startTime?.trim();

      final end = slot.endTime?.trim();

      if (start == appointment.fromTime && end == appointment.toTime) {
        matchedSlot = slot;
        break;
      }
    }

    if (matchedSlot != null && mounted) {
      setState(() {
        selectedSlot = matchedSlot;
      });
    }
  }

  // ============================================================
  // DATE SELECT
  // ============================================================

  void _onDateSelected(DateTime date) {
    if (DateUtils.isSameDay(selectedDate, date)) return;

    setState(() {
      selectedDate = date;
      selectedSlot = null;
    });

    final formattedDate = DateFormat('yyyy-MM-dd').format(date);

    // Only slots API on date change
    context.read<OrientationCallProvider>().fetchSlots(context, formattedDate);
  }

  // ============================================================
  // REFRESH
  // ============================================================

  Future<void> _refreshCurrentDate() async {
    await _loadDateData(selectedDate);
  }

  // ============================================================
  // BOOK / RESCHEDULE
  // ============================================================

  Future<void> _submitAppointment() async {
    final provider = context.read<OrientationCallProvider>();

    if (selectedSlot == null) {
      AppConfig()
          .showSnackbar(context, 'Please select a time slot', isError: true);

      return;
    }

    final slot = selectedSlot!;

    final date = DateFormat('yyyy-MM-dd').format(selectedDate);

    final fromTime = slot.startTime ?? '';

    final toTime = slot.endTime ?? '';

    // Existing appointment
    final appointment = provider.appointmentDetails;

    // ==========================================================
    // RESCHEDULE
    // ==========================================================

    if (appointment != null && appointment.bookingId != null) {
      final bookingId = appointment.bookingId!;

      final payload = <String, dynamic>{
        'booking_id': bookingId,
        'date': date,
        'from_time': fromTime,
        'to_time': toTime,
        'is_video_call': 'Yes',
      };

      debugPrint('RESCHEDULE FINAL PAYLOAD: $payload');

      final success = await provider.rescheduleApi(
          context: context, rescheduleDetails: payload);

      if (!mounted) return;

      if (success) {
        await _refreshCurrentDate();
      }

      return;
    }

    // ==========================================================
    // BOOK
    // ==========================================================

    final payload = <String, dynamic>{
      'date': date,
      'from_time': fromTime,
      'to_time': toTime,
      'is_video_call': 'Yes',
    };

    debugPrint('BOOK FINAL PAYLOAD: $payload');

    final success =
        await provider.bookApi(context: context, bookDetails: payload);

    if (!mounted) return;

    if (success) {
      await _refreshCurrentDate();
    }
  }

  // ============================================================
  // DATE FORMAT
  // ============================================================

  String _formatDate(String? date) {
    if (date == null || date.isEmpty || date == 'null') {
      return 'Date unavailable';
    }

    try {
      final parsed = DateTime.parse(date);

      return DateFormat('EEEE, dd MMMM yyyy').format(parsed);
    } catch (_) {
      return date;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OrientationCallProvider>(
      builder: (context, provider, _) {
        final appointment = provider.appointmentDetails;

        final buttonText =
            appointment?.bookingId != null ? 'Reschedule' : 'Book';

        final isButtonLoading =
            provider.isLoading(OrientationCallLoading.book) ||
                provider.isLoading(OrientationCallLoading.reschedule);

        final appointmentLoading =
            provider.isLoading(OrientationCallLoading.appointmentDetails);

        return Scaffold(
          backgroundColor: gBgColor,
          appBar: CommonAppBarWidget(
              showLogo: true, onBackTap: () => Navigator.pop(context)),
          body: SafeArea(
            child: appointmentLoading
                ? const LoadingIndicator()
                : Column(
                    children: [
                      Expanded(child: _content(provider)),
                      Center(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 2.h),
                          child: ButtonWidget(
                            onPressed:
                                isButtonLoading ? null : _submitAppointment,
                            text: buttonText,
                            isLoading: isButtonLoading,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  // ============================================================
  // CONTENT
  // ============================================================

  Widget _content(OrientationCallProvider provider) {
    final slots = provider.slots;

    final slotsLoading = provider.isLoading(OrientationCallLoading.slots);

    return RefreshIndicator(
      color: gsecondaryColor,
      onRefresh: _refreshCurrentDate,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1050),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHorizontalCalendar(),
                SizedBox(height: 2.5.h),
                _buildAppointmentInfo(provider),
                SizedBox(height: 2.h),
                Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 3.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFFE8EEE9)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.025),
                          blurRadius: 18,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildSlotHeader(provider.slotsData),
                        SizedBox(height: 1.8.h),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child: slotsLoading
                              ? const Padding(
                            key: ValueKey('slots-loading'),
                            padding: EdgeInsets.symmetric(vertical: 42),
                            child: Center(child: LoadingIndicator()),
                          )
                              : slots.isEmpty
                              ? _emptySlots()
                              : _buildSlotGrid(slots),
                        ),
                      ],
                    ),),
                SizedBox(height: 2.5.h),
                if (selectedSlot != null) _buildSelectedSlotCard(selectedSlot!),
                SizedBox(height: 3.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // APPOINTMENT INFO
  // ============================================================

  Widget _buildAppointmentInfo(OrientationCallProvider provider) {
    final appointment = provider.appointmentDetails;

    if (appointment == null) {
      return const SizedBox.shrink();
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF6EF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: primaryColor.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
                color: primaryColor, shape: BoxShape.circle),
            child: const Icon(
              Icons.event_available_rounded,
              color: Colors.white,
              size: 23,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Appointment booked',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1D3025),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  appointment.timeDisplay ??
                      '${appointment.fromTime ?? ''} - ${appointment.toTime ?? ''}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.edit_calendar_rounded, color: primaryColor),
        ],
      ),
    );
  }

  // ============================================================
  // CALENDAR
  // ============================================================

  Widget _buildHorizontalCalendar() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 3.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE8EEE9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF6EF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  color: primaryColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Select a date',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1D3025),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat(
                        'MMMM yyyy',
                      ).format(selectedDate),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF6EF),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: primaryColor,
                      size: 15,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      DateUtils.isSameDay(selectedDate, DateTime.now())
                          ? 'Today'
                          : DateFormat('dd MMM').format(selectedDate),
                      style: const TextStyle(
                        color: Color(0xFF208957),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 2.2.h),
          SizedBox(
            height: 112,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: calendarDates.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final date = calendarDates[index];

                final isSelected = DateUtils.isSameDay(selectedDate, date);

                final isToday = DateUtils.isSameDay(date, DateTime.now());

                return _buildDateCard(
                    date: date, isSelected: isSelected, isToday: isToday);
              },
            ),
          ),
          SizedBox(height: 1.5.h),
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                    color: primaryColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 7),
              const Expanded(
                child: Text(
                  'Swipe to explore dates and choose your preferred day.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.black54,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DATE CARD
  // ============================================================

  Widget _buildDateCard(
      {required DateTime date,
      required bool isSelected,
      required bool isToday}) {
    return TweenAnimationBuilder<double>(
      key: ValueKey('${DateFormat('yyyy-MM-dd').format(date)}_$isSelected'),
      tween: Tween<double>(begin: 0.94, end: 1),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        width: 68,
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: isSelected
                ? primaryColor
                : isToday
                    ? const Color(0xFF8BC9A8)
                    : const Color(0xFFE7ECE8),
            width: isSelected || isToday ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: 0.22),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ]
              : [],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(17),
            onTap: () => _onDateSelected(date),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('EEE').format(date).toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 0.7,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? Colors.white.withValues(alpha: 0.85)
                          : Colors.black45,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    DateFormat('dd').format(date),
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      color:
                          isSelected ? Colors.white : const Color(0xFF26382D),
                    ),
                  ),
                  const SizedBox(height: 6),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: isSelected ? 17 : 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white
                          : isToday
                              ? primaryColor
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SLOT HEADER
  // ============================================================

  Widget _buildSlotHeader(SlotsData? data) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Choose your time slot',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 0.8.h),
              Text(
                _formatDate(data?.date),
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.access_time_rounded,
            color: primaryColor,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // SLOT GRID
  // ============================================================

  Widget _buildSlotGrid(List<OrientationSlots> slots) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final crossAxisCount = width >= 850
            ? 4
            : width >= 550
                ? 3
                : 2;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: slots.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: width >= 550 ? 2.6 : 2.2,
          ),
          itemBuilder: (context, index) {
            final slot = slots[index];

            return _buildSlotCard(slot, index);
          },
        );
      },
    );
  }

  // ============================================================
  // SLOT CARD
  // ============================================================

  Widget _buildSlotCard(OrientationSlots slot, int index) {
    final isSelected = selectedSlot == slot;

    final isBooked = slot.isSlotBooked;

    final isPast = slot.isSlotPast;

    final isDisabled = !slot.isSelectable;

    final Color borderColor = isSelected
        ? primaryColor
        : isDisabled
            ? Colors.grey.shade200
            : Colors.grey.shade300;

    final Color cardColor = isSelected
        ? primaryColor.withValues(alpha: 0.08)
        : isDisabled
            ? const Color(0xFFF0F1F2)
            : Colors.white;

    final String statusText = isBooked
        ? 'Booked'
        : isPast
            ? 'Past'
            : isSelected
                ? 'Selected'
                : 'Available';

    return TweenAnimationBuilder<double>(
      key: ValueKey(
          '${DateFormat('yyyy-MM-dd').format(selectedDate)}_${slot.startTime ?? index}'),
      tween: Tween(begin: 0.92, end: 1),
      duration: Duration(milliseconds: 250 + (index % 5) * 60),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(scale: value, child: child);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: isSelected ? 2 : 1),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: 0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: isDisabled
                ? null
                : () {
                    setState(() {
                      selectedSlot = slot;
                    });
                  },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  Icon(
                    isBooked
                        ? Icons.lock_clock_rounded
                        : isPast
                            ? Icons.history_rounded
                            : isSelected
                                ? Icons.check_circle_rounded
                                : Icons.access_time_rounded,
                    color: isDisabled ? Colors.grey : primaryColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          slot.display ??
                              '${slot.startTime ?? ''} - ${slot.endTime ?? ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isDisabled
                                ? Colors.grey.shade500
                                : Colors.black87,
                            decoration: isDisabled
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          statusText,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: isDisabled ? Colors.grey : primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SELECTED SLOT
  // ============================================================

  Widget _buildSelectedSlotCard(OrientationSlots slot) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeOutCubic,
      child: Container(
        key: ValueKey('${slot.startTime}_${slot.endTime}'),
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: primaryColor.withValues(alpha: 0.4)),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: primaryColor),
                const SizedBox(width: 10),
                Text(
                  context.read<OrientationCallProvider>().appointmentDetails !=
                          null
                      ? 'New time slot'
                      : 'Selected time slot',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            SizedBox(height: 1.8.h),
            Text(
              slot.display ?? '${slot.startTime ?? ''} - ${slot.endTime ?? ''}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: primaryColor,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              context.read<OrientationCallProvider>().appointmentDetails != null
                  ? 'Choose another time if you want to reschedule your appointment.'
                  : 'Your selected time is ready for confirmation.',
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // EMPTY
  // ============================================================

  Widget _emptySlots() {
    return Container(
      key: const ValueKey('slots-empty'),
      width: double.infinity,
      padding: EdgeInsets.all(6.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.event_busy_rounded,
            color: Colors.grey,
            size: 42,
          ),
          SizedBox(height: 14),
          Text(
            'No slots available',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
          ),
          SizedBox(height: 8),
          Text(
            'There are currently no orientation call slots available for this date.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black54,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
