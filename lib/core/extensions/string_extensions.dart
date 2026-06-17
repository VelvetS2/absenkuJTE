import 'dart:convert';
import 'package:crypto/crypto.dart';

extension StringX on String {
  String toSha256() {
    var bytes = utf8.encode(this);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }
}
