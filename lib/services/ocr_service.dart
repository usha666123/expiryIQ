import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OCRResult {
  final DateTime? date;
  final String? name;

  OCRResult({this.date, this.name});
}

class OCRService {
  static Future<OCRResult> scanAdvanced(File file) async {
    final inputImage = InputImage.fromFile(file);
    final recognizer = TextRecognizer();

    try {
      final result = await recognizer.processImage(inputImage);
      final text = result.text;

      DateTime? detectedDate;
      String? detectedName;
      detectedDate = _extractPriorityDate(text);

      final lines = text.split('\n');
      for (final line in lines) {
        final cleanLine = line.trim();
        if (cleanLine.length < 3) {
          continue;
        }
        if (cleanLine.contains(RegExp(r'\d'))) {
          continue;
        }
        if (cleanLine.contains(
          RegExp(r'^(mfg|exp|mrp|batch|best before)', caseSensitive: false),
        )) {
          continue;
        }
        detectedName = cleanLine;
        break;
      }

      return OCRResult(
        date: detectedDate,
        name: detectedName,
      );
    } finally {
      await recognizer.close();
    }
  }

  static DateTime? _extractPriorityDate(String text) {
    final labeledPatterns = [
      RegExp(
        r'(exp|expiry|expires|best before|use by)\D{0,12}(\d{1,4}[-/.]\d{1,2}[-/.]\d{1,4})',
        caseSensitive: false,
      ),
      RegExp(
        r'(\d{1,4}[-/.]\d{1,2}[-/.]\d{1,4})\D{0,12}(exp|expiry|expires|best before|use by)',
        caseSensitive: false,
      ),
    ];

    for (final pattern in labeledPatterns) {
      for (final match in pattern.allMatches(text)) {
        for (var i = 1; i <= match.groupCount; i++) {
          final value = match.group(i);
          if (value == null || !RegExp(r'\d').hasMatch(value)) {
            continue;
          }
          final parsed = _tryParse(value);
          if (parsed != null) {
            return parsed;
          }
        }
      }
    }

    final genericDates = RegExp(r'(\d{1,4}[-/.]\d{1,2}[-/.]\d{1,4})').allMatches(text);
    final parsedDates = <DateTime>[];
    for (final match in genericDates) {
      final raw = match.group(0);
      if (raw == null) {
        continue;
      }

      final parsed = _tryParse(raw);
      if (parsed != null) {
        parsedDates.add(parsed);
      }
    }

    if (parsedDates.isEmpty) {
      return null;
    }

    parsedDates.sort();
    final now = DateTime.now();
    for (final date in parsedDates) {
      if (!date.isBefore(DateTime(now.year, now.month, now.day))) {
        return date;
      }
    }

    return parsedDates.last;
  }

  static DateTime? _tryParse(String input) {
    try {
      final normalized = input.replaceAll('.', '-').replaceAll('/', '-');
      final parts = normalized.split('-');

      if (parts.length != 3) {
        return null;
      }

      if (parts[0].length == 4) {
        return DateTime.parse(normalized);
      }

      final first = int.parse(parts[0]);
      final second = int.parse(parts[1]);
      final third = int.parse(parts[2]);
      final year = third < 100 ? 2000 + third : third;

      if (first > 12) {
        return DateTime(year, second, first);
      }

      if (second > 12) {
        return DateTime(year, first, second);
      }

      return DateTime(year, second, first);
    } catch (_) {
      return null;
    }
  }
}
