import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Password hashing with PBKDF2-HMAC-SHA256.
/// Never store plain passwords: we store "iterations$salt$hash" instead.
class Passwords {
  static const _iterations = 100000;
  static final _rnd = Random.secure();

  static String hash(String password) {
    final salt = randomBytes(16);
    final dk = _pbkdf2(utf8.encode(password), salt, _iterations);
    return '$_iterations\$${base64Encode(salt)}\$${base64Encode(dk)}';
  }

  static bool verify(String password, String stored) {
    final parts = stored.split(r'$');
    if (parts.length != 3) return false;
    final iterations = int.tryParse(parts[0]);
    if (iterations == null) return false;
    final salt = base64Decode(parts[1]);
    final expected = base64Decode(parts[2]);
    final actual = _pbkdf2(utf8.encode(password), salt, iterations);
    return _constantTimeEquals(actual, expected);
  }

  static Uint8List randomBytes(int n) =>
      Uint8List.fromList(List.generate(n, (_) => _rnd.nextInt(256)));

  /// Random hex string, used for session tokens.
  static String randomToken([int bytes = 32]) =>
      randomBytes(bytes).map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  /// PBKDF2 with a single 32-byte output block (enough for SHA-256).
  static Uint8List _pbkdf2(List<int> password, List<int> salt, int iterations) {
    final hmac = Hmac(sha256, password);
    var u = hmac.convert([...salt, 0, 0, 0, 1]).bytes;
    final out = Uint8List.fromList(u);
    for (var i = 1; i < iterations; i++) {
      u = hmac.convert(u).bytes;
      for (var j = 0; j < out.length; j++) {
        out[j] ^= u[j];
      }
    }
    return out;
  }

  /// Compare without leaking how many bytes matched (timing attacks).
  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
