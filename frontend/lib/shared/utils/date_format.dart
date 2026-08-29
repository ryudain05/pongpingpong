/// 한국어 날짜/시간 포맷 유틸. intl 패키지 없이 간단히 구현.
abstract final class DateFormatKo {
  static const List<String> _weekdays = ['월', '화', '수', '목', '금', '토', '일'];

  /// 요일 한 글자 (월~일). DateTime.weekday: 월=1 ... 일=7
  static String weekday(DateTime d) => _weekdays[d.weekday - 1];

  /// "오후 3:00" 형식
  static String time(DateTime d) {
    final isAm = d.hour < 12;
    final period = isAm ? '오전' : '오후';
    var h = d.hour % 12;
    if (h == 0) h = 12;
    final m = d.minute.toString().padLeft(2, '0');
    return '$period $h:$m';
  }

  /// "8월 19일 (수) 오후 3:00" 형식
  static String fullDateTime(DateTime d) {
    return '${d.month}월 ${d.day}일 (${weekday(d)}) ${time(d)}';
  }

  /// "8월 21일 (금)" 형식
  static String monthDay(DateTime d) {
    return '${d.month}월 ${d.day}일 (${weekday(d)})';
  }
}
