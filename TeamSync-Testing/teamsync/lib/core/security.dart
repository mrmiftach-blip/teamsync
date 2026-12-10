import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Hash password dengan SHA-256 + salt aplikasi.
/// Catatan: untuk server produksi gunakan bcrypt/argon2 dengan salt per user.
String hashPassword(String plain) =>
    sha256.convert(utf8.encode('teamsync::$plain')).toString();
