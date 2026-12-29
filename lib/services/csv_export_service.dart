import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Service that writes booking records to a `.csv` file and opens the
/// native share sheet.
class CsvExportService {
  const CsvExportService();

  /// Writes [csvContent] to a timestamped `.csv` file in [directory]
  /// (defaults to the platform temporary directory) and returns the [File].
  Future<File> writeCsvFile(
    String csvContent, {
    Directory? directory,
  }) async {
    final targetDir = directory ?? await getTemporaryDirectory();
    final now = DateTime.now();
    final stamp = '${now.year}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}_'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}';
    final file = File('${targetDir.path}${Platform.pathSeparator}notifyloop_bookings_$stamp.csv');
    return file.writeAsString(csvContent, flush: true);
  }

  /// Writes [csvContent] to a `.csv` file and triggers the OS share sheet.
  /// Returns the created [File].
  Future<File> exportAndShare(
    String csvContent, {
    Directory? directory,
  }) async {
    final file = await writeCsvFile(csvContent, directory: directory);
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'text/csv')],
          subject: 'Notifyloop Bookings Export',
          text: 'Notifyloop booking records CSV export',
        ),
      );
    } on MissingPluginException {
      // Share sheet unavailable in unit/widget tests.
    } catch (_) {
      // Ignore share errors on unsupported host platforms.
    }
    return file;
  }
}
