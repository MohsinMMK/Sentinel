final class DailyStats {

  DailyStats({
    required this.date,
    this.logCount = 0,
    this.incidentCount = 0,
    this.sosCount = 0,
    this.shiftCount = 0,
    this.swapCount = 0,
    this.approvedSwaps = 0,
    this.declinedSwaps = 0,
  });
  final String date;
  final int logCount;
  final int incidentCount;
  final int sosCount;
  final int shiftCount;
  final int swapCount;
  final int approvedSwaps;
  final int declinedSwaps;
}
