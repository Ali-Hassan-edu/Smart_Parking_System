import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/features/bookings/domain/entities/booking.dart';
import 'package:smartpark/shared/widgets/status/booking_status_badge.dart';

class BookingMonthCalendar extends StatefulWidget {
  const BookingMonthCalendar({
    required this.bookings,
    required this.onOpen,
    super.key,
  });

  final List<Booking> bookings;
  final ValueChanged<Booking> onOpen;

  @override
  State<BookingMonthCalendar> createState() => _BookingMonthCalendarState();
}

class _BookingMonthCalendarState extends State<BookingMonthCalendar> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _day = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

  @override
  Widget build(BuildContext context) {
    final first = DateTime(_month.year, _month.month);
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final lead = first.weekday - 1;
    final selected = widget.bookings.where((booking) => _sameDay(booking.scheduledStart.toLocal(), _day)).toList();
    final today = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Previous month',
                      onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        DateTimeUtils.formatMonth(_month),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Next month',
                      onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      for (final label in ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'])
                        Expanded(
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.secondaryText),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, mainAxisExtent: 44),
                  itemCount: lead + days,
                  itemBuilder: (context, index) {
                    if (index < lead) {
                      return const SizedBox.shrink();
                    }
                    final date = DateTime(_month.year, _month.month, index - lead + 1);
                    final marked = widget.bookings.any((booking) => _sameDay(booking.scheduledStart.toLocal(), date));
                    final isSelected = _sameDay(date, _day);
                    final isToday = _sameDay(date, today);
                    return InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => setState(() => _day = date),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.accent : Colors.transparent,
                              shape: BoxShape.circle,
                              border: isToday && !isSelected ? Border.all(color: AppColors.accent) : null,
                            ),
                            child: Text(
                              '${date.day}',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? AppColors.onPrimary
                                    : isToday
                                    ? AppColors.accent
                                    : AppColors.onSurface,
                              ),
                            ),
                          ),
                          Container(
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(
                              color: marked ? (isSelected ? AppColors.accent : AppColors.secondary) : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          DateTimeUtils.formatDayHeading(_day),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary),
        ),
        const SizedBox(height: 8),
        if (selected.isEmpty)
          const Text('Nothing scheduled for this day.', style: TextStyle(color: AppColors.secondaryText))
        else
          for (final booking in selected)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: AppColors.border),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  title: Text(DateTimeUtils.formatRange(booking.scheduledStart, booking.scheduledEnd)),
                  subtitle: Text(DateTimeUtils.formatDate(booking.scheduledStart)),
                  trailing: BookingStatusBadge(status: booking.status),
                  onTap: () => widget.onOpen(booking),
                ),
              ),
            ),
      ],
    );
  }

  bool _sameDay(DateTime left, DateTime right) {
    return left.year == right.year && left.month == right.month && left.day == right.day;
  }
}
