class TimeFormat {
  static String formatTime(String timeStr) {
    if (timeStr.isEmpty) return '';
    try {
      String timeOnly = timeStr;
      if (timeStr.contains('T')) {
        timeOnly = timeStr.split('T')[1];
      } else if (timeStr.contains(' ')) {
        timeOnly = timeStr.split(' ')[1];
      }
      final parts = timeOnly.split(':');
      if (parts.length >= 2) {
        return '${parts[0]}:${parts[1]}';
      }
      return timeStr;
    } catch (_) {
      return timeStr;
    }
  }

  static String formatDate(dynamic dateInput) {
    if (dateInput == null) return '';
    if (dateInput is String && dateInput.isEmpty) return '';
    try {
      DateTime? date;
      if (dateInput is DateTime) {
        date = dateInput;
      } else if (dateInput is String) {
        date = DateTime.tryParse(dateInput);
      }
      if (date != null) {
        final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        final months = [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec',
        ];
        return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]}, ${weekdays[date.weekday - 1]}';
      }
      return dateInput.toString();
    } catch (_) {
      return dateInput.toString();
    }
  }
}
