// Ported from mdb-reader (MIT, Copyright (c) 2020 Andi Pätzold), src/data/complex/attachment.ts at 4e08263; see THIRD_PARTY_NOTICES.md

import 'dart:typed_data';

import '../../bytes.dart';
import '../../errors.dart';
import '../../inflate.dart';

const _rawType = 0;
const _compressedType = 1;

/// Largest decoded attachment mdb_reader inflates, to bound memory on hostile
/// files. Not upstream.
const maxAttachmentSize = 256 * 1024 * 1024;

/// Decodes attachment FileData as stored in Access (OLE wrapper with optional
/// deflate).
///
/// [chargeInflate] is called with the number of bytes inflation may produce,
/// before inflating. Not upstream; see [Database.chargeInflate].
Uint8List decodeAttachmentFileData(
  Uint8List buffer, {
  void Function(int bytes)? chargeInflate,
}) {
  // 0-3: type flag; 0=raw, 1=compressed
  // 4-7: length
  // 8-end: content
  if (buffer.length < 8) {
    throw MdbFormatException('Unknown encoded attachment data format');
  }
  final typeFlag = readInt32LE(buffer, 0);
  final dataLen = readInt32LE(buffer, 4);
  var content = slice(buffer, 8);

  switch (typeFlag) {
    case _compressedType:
      // Upstream inflates everything and then keeps at most dataLen bytes.
      // Stopping at dataLen returns the same bytes for a valid stream, but
      // when a stream holds more than dataLen bytes its tail and checksum are
      // not checked (upstream would reject a corrupt tail).
      if (dataLen > maxAttachmentSize) {
        throw MdbUnsupportedException(
          'Attachment of $dataLen bytes exceeds the limit of '
          '$maxAttachmentSize bytes',
        );
      }
      final maxOutput = dataLen < 0 ? 0 : dataLen;
      chargeInflate?.call(maxOutput);
      content = zlibInflate(content, maxOutput: maxOutput);
    case _rawType:
      // do nothing
      break;
    default:
      throw MdbFormatException(
        'Unknown encoded attachment data type $typeFlag',
      );
  }

  if (content.length < 4) {
    throw MdbFormatException('Invalid attachment content header');
  }
  final headerLen = readInt32LE(content, 0);
  if (headerLen < 4 || headerLen > content.length) {
    throw MdbFormatException('Invalid attachment header length');
  }
  final payloadEnd = dataLen < content.length ? dataLen : content.length;
  if (headerLen >= payloadEnd) {
    throw MdbFormatException('Invalid attachment header length');
  }
  return Uint8List.fromList(slice(content, headerLen, payloadEnd));
}
