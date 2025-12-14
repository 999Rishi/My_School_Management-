import 'dart:io';
import 'package:path_provider/path_provider.dart';

class CsvUtils {
  // Convert a list of data to CSV format
  static String convertToCsv(List<Map<String, dynamic>> data) {
    if (data.isEmpty) return '';

    // Get headers from the first row
    final headers = data.first.keys.toList();

    // Create header row
    final headerRow = headers.join(',');

    // Create data rows
    final dataRows = data
        .map((row) {
          return headers
              .map((header) {
                final value = row[header]?.toString() ?? '';
                // Escape commas and quotes in values
                if (value.contains(',') || value.contains('"')) {
                  return '"${value.replaceAll('"', '""')}"';
                }
                return value;
              })
              .join(',');
        })
        .join('\n');

    return '$headerRow\n$dataRows';
  }

  // Export data to CSV file
  static Future<String> exportToCsv(
    List<Map<String, dynamic>> data,
    String filename,
  ) async {
    final csvData = convertToCsv(data);
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$filename.csv');
    await file.writeAsString(csvData);
    return file.path;
  }

  // Parse CSV data to list of maps
  static List<Map<String, dynamic>> parseCsv(String csvData) {
    final lines = csvData.split('\n');
    if (lines.isEmpty) return [];

    // Parse headers
    final headers = lines[0].split(',').map((header) => header.trim()).toList();

    // Parse data rows
    final data = <Map<String, dynamic>>[];
    for (int i = 1; i < lines.length; i++) {
      if (lines[i].isNotEmpty) {
        final values = _parseCsvRow(lines[i]);
        final row = <String, dynamic>{};

        for (int j = 0; j < headers.length; j++) {
          row[headers[j]] = j < values.length ? values[j] : '';
        }

        data.add(row);
      }
    }

    return data;
  }

  // Helper method to parse a CSV row, handling quoted values
  static List<String> _parseCsvRow(String row) {
    final values = <String>[];
    bool inQuotes = false;
    StringBuffer currentValue = StringBuffer();

    for (int i = 0; i < row.length; i++) {
      final char = row[i];

      if (char == '"') {
        if (inQuotes && i + 1 < row.length && row[i + 1] == '"') {
          // Double quotes inside quoted value
          currentValue.write('"');
          i++; // Skip next quote
        } else {
          // Toggle quote state
          inQuotes = !inQuotes;
        }
      } else if (char == ',' && !inQuotes) {
        // End of current value
        values.add(currentValue.toString());
        currentValue = StringBuffer();
      } else {
        currentValue.write(char);
      }
    }

    // Add the last value
    values.add(currentValue.toString());

    return values;
  }
}
