import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateFormatter {
  static String formatTanggal(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  static String formatJam(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }
  
  static String formatLengkap(DateTime date) {
    return DateFormat('dd MMMM yyyy, HH:mm').format(date);
  }

  static String normalizeTime24h(String timeStr) {
    if (timeStr.isEmpty) return '00:00';
    try {
      String clean = timeStr.toUpperCase().replaceAll('.', ':').replaceAll(' ', '').trim();
      final isPm = clean.contains('PM');
      final isAm = clean.contains('AM');
      
      clean = clean.replaceAll('AM', '').replaceAll('PM', '').trim();
      final parts = clean.split(':');
      if (parts.isEmpty) return '00:00';
      
      int hour = int.parse(parts[0]);
      int minute = parts.length > 1 ? int.parse(parts[1]) : 0;
      
      if (isAm || isPm) {
        if (isAm) {
          if (hour == 12) {
            hour = 0;
          }
        } else if (isPm) {
          if (hour != 12) {
            hour += 12;
          }
        }
      }
      
      hour = hour % 24;
      return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return timeStr;
    }
  }

  static TimeOfDay parseTimeOfDay(String timeStr) {
    try {
      final normalized = normalizeTime24h(timeStr);
      final parts = normalized.split(':');
      return TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
    } catch (_) {
      return const TimeOfDay(hour: 8, minute: 0);
    }
  }
}
