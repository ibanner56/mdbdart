/// Convenience loaders that read a database file from disk with `dart:io`.
///
/// Not available on the web; use `MdbReader(bytes)` from
/// `package:mdb_reader/mdb_reader.dart` there.
library;

import 'dart:io';

import 'mdb_reader.dart';

export 'mdb_reader.dart';

/// Reads the database file at [path].
///
/// Throws a [FileSystemException] if the file cannot be read and an
/// [MdbException] if it is not a database mdb_reader can read.
Future<MdbReader> openMdbFile(String path) async {
  final bytes = await File(path).readAsBytes();
  return MdbReader(bytes);
}

/// Synchronous version of [openMdbFile].
MdbReader openMdbFileSync(String path) {
  return MdbReader(File(path).readAsBytesSync());
}
