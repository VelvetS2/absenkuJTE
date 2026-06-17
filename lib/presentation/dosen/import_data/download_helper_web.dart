import 'dart:html' as html;
import 'dart:convert';

void downloadWebCsv(String csvContent) {
  final bytes = utf8.encode(csvContent);
  final base64 = base64Encode(bytes);
  final anchor = html.AnchorElement(href: 'data:text/csv;base64,$base64')
    ..setAttribute('download', 'template_import.csv')
    ..click();
}
