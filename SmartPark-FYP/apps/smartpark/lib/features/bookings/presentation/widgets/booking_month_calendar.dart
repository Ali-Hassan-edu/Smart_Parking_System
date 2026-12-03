import 'package:flutter/material.dart';
import 'package:smartpark/core/enums/booking_status.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/features/bookings/domain/entities/booking.dart';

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
    final selected = widget.bookings.where((booking) {
      final local = booking.scheduledStart.toLocal();
      return local.year == _day.year && local.month == _day.month && local.day == _day.day;
    }).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                '${_month.year}-${_month.month.toString().padLeft(2, '0')}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, mainAxisExtent: 42),
          itemCount: lead + days,
          itemBuilder: (context, index) {
            if (index < lead) {
              return const SizedBox.shrink();
            }
            final day = index - lead + 1;
            final date = DateTime(_month.year, _month.month, day);
            final marks = widget.bookings.where((booking) {
              final local = booking.scheduledStart.toLocal();
              return local.year == date.year && local.month == date.month && local.day == date.day;
            });
            final selectedDay = date == _day;
            return InkWell(
              onTap: () => setState(() => _day = date),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$day',
                    style: TextStyle(
                      fontWeight: selectedDay ? FontWeight.w800 : FontWeight.w500,
                      color: selectedDay ? AppColors.secondary : AppColors.onSurface,
                    ),
                  ),
                  if (marks.isNotEmpty)
                    Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.secondary, shape: BoxShape.circle)),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        Text('Reservations on ${_day.year}-${_day.month.toString().padLeft(2, '0')}-${_day.day.toString().padLeft(2, '0')}'),
        if (selected.isEmpty) const Text('No reservations on this day.'),
        for (final booking in selected)
          ListTile(
            title: Text(booking.status.name),
            subtitle: Text('${booking.scheduledStart.toLocal()} – ${booking.scheduledEnd.toLocal()}'),
            trailing: booking.status == BookingStatus.cancelled || booking.status == BookingStatus.expired
                ? Text(booking.status.name)
                : null,
            onTap: () => widget.onOpen(booking),
          ),
      ],
    );
  }
}
