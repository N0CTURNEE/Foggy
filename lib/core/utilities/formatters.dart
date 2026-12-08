import 'package:intl/intl.dart';

                                                        
class Formatters {
  Formatters._();

  static String fileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    final units = ['KB', 'MB', 'GB', 'TB'];
    double size = bytes.toDouble();
    var unitIndex = -1;
    do {
      size /= 1024;
      unitIndex++;
    } while (size >= 1024 && unitIndex < units.length - 1);
    return '${size.toStringAsFixed(1)} ${units[unitIndex]}';
  }

  static String dateTime(DateTime dt) =>
      DateFormat('MMM d, yyyy • HH:mm').format(dt);
}
