import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

/// The bytes the app can still write on the disk of [folder]; null when the system does not say.
///
/// Asked of the C library. To try it by writing would fill a disk that is nearly full, and Android's
/// WorkManager ends an app whose disk is full. Not on iOS: it makes room by itself for what the user
/// has asked for, and this call does not count that.
int? freeSpaceOf(String folder) {
  if (!Platform.isAndroid && !Platform.isMacOS) return null;
  final path = Uint8List.fromList(<int>[...utf8.encode(folder), 0]);
  // Larger than `struct statvfs` of either.
  final answer = Uint8List(256);
  if (_statvfs(path.address, answer.address) != 0) return null;

  // unsigned long f_bsize, f_frsize; fsblkcnt_t f_blocks, f_bfree, f_bavail; and more. A block count
  // is an unsigned int on macOS, and an unsigned long on Android.
  final long = sizeOf<UnsignedLong>();
  final count = Platform.isMacOS ? sizeOf<UnsignedInt>() : long;
  final fields = ByteData.sublistView(answer);
  int read(int offset, int size) =>
      size == 8 ? fields.getUint64(offset, Endian.host) : fields.getUint32(offset, Endian.host);
  return read(long, long) * read(2 * long + 2 * count, count);
}

@Native<Int Function(Pointer<Uint8>, Pointer<Uint8>)>(symbol: 'statvfs', isLeaf: true)
external int _statvfs(Pointer<Uint8> path, Pointer<Uint8> answer);
