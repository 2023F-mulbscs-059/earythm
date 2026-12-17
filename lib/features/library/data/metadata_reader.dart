import 'dart:io';
import 'dart:typed_data';

/// Tags read from an audio file.
class AudioTags {
  const AudioTags({
    this.title,
    this.artist,
    this.album,
    this.durationMs,
    this.artwork,
    this.artworkMime,
  });

  final String? title;
  final String? artist;
  final String? album;
  final int? durationMs;

  /// Embedded picture bytes (ID3 APIC / FLAC PICTURE), if any.
  final Uint8List? artwork;
  final String? artworkMime;
}

/// Pure-Dart tag reader: ID3v2 (mp3), FLAC + Vorbis comments, WAV duration.
///
/// Deliberately dependency-free and best-effort: anything unreadable falls
/// back to the file name so a scan never fails on one odd file.
abstract final class MetadataReader {
  static AudioTags read(String path) {
    try {
      final file = File(path);
      final raf = file.openSync();
      try {
        final header = raf.readSync(12);
        final ext = path.split('.').last.toLowerCase();
        if (_startsWith(header, 'ID3')) return _readId3(raf, header);
        if (_startsWith(header, 'fLaC')) return _readFlac(raf);
        if (_startsWith(header, 'RIFF')) return _readWav(raf);
        if (ext == 'm4a' || ext == 'aac' || ext == 'mp4') {
          return const AudioTags(); // duration resolved on first play
        }
      } finally {
        raf.closeSync();
      }
    } on FileSystemException {
      // Unreadable file: caller falls back to the file name.
    }
    return const AudioTags();
  }

  static bool _startsWith(Uint8List bytes, String ascii) {
    if (bytes.length < ascii.length) return false;
    for (var i = 0; i < ascii.length; i++) {
      if (bytes[i] != ascii.codeUnitAt(i)) return false;
    }
    return true;
  }

  // -------------------------------------------------------------------------
  // ID3v2
  // -------------------------------------------------------------------------
  static AudioTags _readId3(RandomAccessFile raf, Uint8List header) {
    final major = header[3];
    final size =
        (header[6] << 21) | (header[7] << 14) | (header[8] << 7) | header[9];
    raf.setPositionSync(10);
    final body = raf.readSync(size);
    if (body.length < size) return const AudioTags();

    String? title;
    String? artist;
    String? album;
    Uint8List? artwork;
    String? artMime;

    var offset = 0;
    while (offset + 10 <= body.length) {
      final frameId = String.fromCharCodes(body.sublist(offset, offset + 4));
      if (frameId.trim().isEmpty) break;
      final frameSize = major == 4
          ? ((body[offset + 4] << 21) |
              (body[offset + 5] << 14) |
              (body[offset + 6] << 7) |
              body[offset + 7])
          : ((body[offset + 4] << 24) |
              (body[offset + 5] << 16) |
              (body[offset + 6] << 8) |
              body[offset + 7]);
      final start = offset + 10;
      final end = start + frameSize;
      if (frameSize <= 0 || end > body.length) break;
      final payload = body.sublist(start, end);

      switch (frameId) {
        case 'TIT2':
          title = _decodeText(payload);
        case 'TPE1':
          artist = _decodeText(payload);
        case 'TALB':
          album = _decodeText(payload);
        case 'APIC':
          final parsed = _parseApic(payload);
          if (parsed != null) {
            artwork = parsed.$2;
            artMime = parsed.$1;
          }
      }
      offset = end;
    }
    return AudioTags(
      title: title,
      artist: artist,
      album: album,
      artwork: artwork,
      artworkMime: artMime,
    );
  }

  static String? _decodeText(Uint8List payload) {
    if (payload.isEmpty) return null;
    final encoding = payload[0];
    final bytes = payload.sublist(1);
    final String text;
    switch (encoding) {
      case 1: // UTF-16 with BOM
      case 2: // UTF-16 BE
        final data = ByteData.sublistView(bytes);
        if (encoding == 1 && bytes.length >= 2) {
          final le = bytes[0] == 0xFF && bytes[1] == 0xFE;
          final chars = <int>[];
          for (var i = 2; i + 1 < bytes.length; i += 2) {
            chars.add(le
                ? data.getUint16(i, Endian.little)
                : data.getUint16(i, Endian.big));
          }
          text = String.fromCharCodes(chars);
        } else {
          final chars = <int>[];
          for (var i = 0; i + 1 < bytes.length; i += 2) {
            chars.add(data.getUint16(i, Endian.big));
          }
          text = String.fromCharCodes(chars);
        }
      case 3: // UTF-8
        text = String.fromCharCodes(bytes);
      default: // ISO-8859-1
        text = String.fromCharCodes(bytes);
    }
    final clean = text.replaceAll('\u0000', '').trim();
    return clean.isEmpty ? null : clean;
  }

  static (String, Uint8List)? _parseApic(Uint8List payload) {
    if (payload.length < 4) return null;
    final encoding = payload[0];
    var i = 1;
    final mimeEnd = payload.indexOf(0, i);
    if (mimeEnd < 0) return null;
    final mime = String.fromCharCodes(payload.sublist(i, mimeEnd));
    i = mimeEnd + 1;
    i += 1; // picture type
    // Description, terminated by a null of the text encoding width.
    if (encoding == 1 || encoding == 2) {
      while (
          i + 1 < payload.length && !(payload[i] == 0 && payload[i + 1] == 0)) {
        i += 2;
      }
      i += 2;
    } else {
      final descEnd = payload.indexOf(0, i);
      if (descEnd < 0) return null;
      i = descEnd + 1;
    }
    if (i >= payload.length) return null;
    return (mime, Uint8List.sublistView(payload, i));
  }

  // -------------------------------------------------------------------------
  // FLAC
  // -------------------------------------------------------------------------
  static AudioTags _readFlac(RandomAccessFile raf) {
    String? artist;
    String? title;
    String? album;
    int? durationMs;
    Uint8List? artwork;
    String? artMime;

    var isLast = false;
    while (!isLast) {
      final head = raf.readSync(4);
      if (head.length < 4) break;
      isLast = (head[0] & 0x80) != 0;
      final type = head[0] & 0x7F;
      final length = (head[1] << 16) | (head[2] << 8) | head[3];
      final block = raf.readSync(length);
      if (block.length < length) break;

      if (type == 0 && block.length >= 18) {
        // STREAMINFO: sample rate 20 bits, total samples 36 bits.
        final rate = (block[10] << 12) | (block[11] << 4) | (block[12] >> 4);
        final totalSamples = ((block[13] & 0x0F) << 32) |
            (block[14] << 24) |
            (block[15] << 16) |
            (block[16] << 8) |
            block[17];
        if (rate > 0 && totalSamples > 0) {
          durationMs = (totalSamples * 1000 / rate).round();
        }
      } else if (type == 4) {
        // VORBIS_COMMENT: little-endian lengths.
        final data = ByteData.sublistView(block);
        var i = 0;
        final vendorLen = data.getUint32(i, Endian.little);
        i += 4 + vendorLen;
        if (i + 4 <= block.length) {
          final count = data.getUint32(i, Endian.little);
          i += 4;
          for (var c = 0; c < count && i + 4 <= block.length; c++) {
            final len = data.getUint32(i, Endian.little);
            i += 4;
            final comment = String.fromCharCodes(block.sublist(i, i + len));
            i += len;
            final eq = comment.indexOf('=');
            if (eq <= 0) continue;
            final key = comment.substring(0, eq).toUpperCase();
            final value = comment.substring(eq + 1).trim();
            if (value.isEmpty) continue;
            switch (key) {
              case 'TITLE':
                title = value;
              case 'ARTIST':
                artist = value;
              case 'ALBUM':
                album = value;
            }
          }
        }
      } else if (type == 6 && block.length > 32) {
        // PICTURE: type, mime, description, width..., data.
        final data = ByteData.sublistView(block);
        var i = 4;
        final mimeLen = data.getUint32(i, Endian.big);
        i += 4;
        artMime = String.fromCharCodes(block.sublist(i, i + mimeLen));
        i += mimeLen;
        final descLen = data.getUint32(i, Endian.big);
        i += 4 + descLen + 16; // desc + width/height/depth/colors
        if (i + 4 <= block.length) {
          final dataLen = data.getUint32(i, Endian.big);
          i += 4;
          if (i + dataLen <= block.length) {
            artwork = Uint8List.sublistView(block, i, i + dataLen);
          }
        }
      }
    }
    return AudioTags(
      title: title,
      artist: artist,
      album: album,
      durationMs: durationMs,
      artwork: artwork,
      artworkMime: artMime,
    );
  }

  // -------------------------------------------------------------------------
  // WAV
  // -------------------------------------------------------------------------
  static AudioTags _readWav(RandomAccessFile raf) {
    raf.setPositionSync(12);
    int? byteRate;
    int? dataSize;
    while (true) {
      final head = raf.readSync(8);
      if (head.length < 8) break;
      final id = String.fromCharCodes(head.sublist(0, 4));
      final size = ByteData.sublistView(head).getUint32(4, Endian.little);
      if (id == 'fmt ') {
        final fmt = raf.readSync(size);
        if (fmt.length >= 12) {
          byteRate = ByteData.sublistView(fmt).getUint32(8, Endian.little);
        }
      } else if (id == 'data') {
        dataSize = size;
        break;
      } else {
        raf.setPositionSync(raf.positionSync() + size);
      }
    }
    if (byteRate != null && byteRate > 0 && dataSize != null) {
      return AudioTags(durationMs: (dataSize * 1000 / byteRate).round());
    }
    return const AudioTags();
  }
}
