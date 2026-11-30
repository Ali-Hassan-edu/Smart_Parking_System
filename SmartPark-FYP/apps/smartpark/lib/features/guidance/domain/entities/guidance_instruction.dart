class GuidanceInstruction {
  const GuidanceInstruction({
    required this.bookingId,
    required this.slotCode,
    required this.message,
  });

  final String bookingId;
  final String slotCode;
  final String message;
}
