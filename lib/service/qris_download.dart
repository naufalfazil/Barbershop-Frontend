import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:universal_html/html.dart' as html;
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';

class QrisDownload {
  static Future<void> download(String imageUrl) async {
    final response = await http.get(Uri.parse(imageUrl));

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil gambar QRIS.');
    }

    final imageBytes = response.bodyBytes;

    if (kIsWeb) {
      final blob = html.Blob(
        [imageBytes],
        'image/jpeg',
      );

      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download', 'qris-cukurin.jpg')
        ..click();

      html.Url.revokeObjectUrl(url);
    } else {
      final result = await ImageGallerySaverPlus.saveImage(
        imageBytes,
        quality: 100,
        name: 'qris-cukurin',
      );

      if (result == null || result['isSuccess'] != true) {
        throw Exception('Gagal menyimpan QRIS ke galeri.');
      }
    }
  }
}