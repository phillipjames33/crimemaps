import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show TargetPlatform;

import '../../../core/config/compliance_constants.dart';
import '../data/creator_upload_repository.dart';

/// Supported audio extensions accepted across Android, iOS, Web, and Desktop.
const List<String> kSupportedAudioExtensions = <String>[
  'mp3',
  'wav',
  'm4a',
  'aac',
  'mp4',
];

/// Platform-tuned configuration for `FilePicker.platform.pickFiles`.
class AudioPickerRequestConfig {
  final FileType type;
  final List<String>? allowedExtensions;
  final bool withData;
  final bool withReadStream;

  const AudioPickerRequestConfig({
    required this.type,
    required this.allowedExtensions,
    required this.withData,
    required this.withReadStream,
  });
}

/// Validated audio file ready for preview and Firebase Storage upload.
class ValidatedPickedAudio {
  final String fileName;
  final String normalizedMimeType;
  final int sizeBytes;
  final String? localPath;
  final Uint8List? bytes;

  const ValidatedPickedAudio({
    required this.fileName,
    required this.normalizedMimeType,
    required this.sizeBytes,
    this.localPath,
    this.bytes,
  });
}

/// Thrown when a user-selected audio file fails format, size, or readability validation.
class AudioPickValidationException implements Exception {
  final String message;
  const AudioPickValidationException(this.message);

  @override
  String toString() => 'AudioPickValidationException: $message';
}

/// Resolves the optimal `file_picker` configuration for the active platform.
///
/// On Android and iOS, `FileType.custom` maps `.m4a` through OS MIME tables
/// that frequently miss `audio/x-m4a`, `audio/m4a`, `audio/aac`, and
/// `audio/mp4a-latm`, causing `.m4a` files to appear greyed out. Using
/// `FileType.audio` (with `allowedExtensions: null`, as required by
/// `file_picker`) enables all audio files cleanly, followed by strict
/// client-side extension validation.
AudioPickerRequestConfig resolveAudioPickerConfig({
  required bool isWeb,
  required TargetPlatform platform,
}) {
  final bool isMobileNative = !isWeb &&
      (platform == TargetPlatform.android || platform == TargetPlatform.iOS);

  if (isMobileNative) {
    return const AudioPickerRequestConfig(
      type: FileType.audio,
      allowedExtensions: null,
      withData: false,
      withReadStream: true,
    );
  }

  return AudioPickerRequestConfig(
    type: FileType.custom,
    allowedExtensions: kSupportedAudioExtensions,
    withData: isWeb,
    withReadStream: !isWeb,
  );
}

/// Resolves a reliable filename with extension from a [PlatformFile],
/// handling Android/iOS content providers that omit the extension from `name`.
String resolvePickedAudioFileName(
  PlatformFile file, {
  bool isWeb = false,
}) {
  final String rawName = file.name.trim();
  if (rawName.contains('.') && !rawName.endsWith('.')) {
    return rawName;
  }

  // Note: `PlatformFile.extension` returns `name.split('.').last`, which equals
  // the entire `rawName` when `rawName` has no dot. Only trust `file.extension`
  // when it is genuinely shorter/different from `rawName`.
  final String ext = (file.extension ?? '').trim().replaceFirst(RegExp(r'^\.+'), '');
  if (ext.isNotEmpty && ext.toLowerCase() != rawName.toLowerCase()) {
    final String base = rawName.isEmpty ? 'audio' : rawName.replaceAll(RegExp(r'\.+$'), '');
    return '$base.$ext';
  }

  if (!isWeb) {
    final String? path = file.path;
    if (path != null && path.trim().isNotEmpty) {
      final String pathBase = path.trim().split(RegExp(r'[/\\]')).last;
      if (pathBase.contains('.') && !pathBase.endsWith('.')) {
        return pathBase;
      }
    }
  }

  return rawName.isEmpty ? 'audio' : rawName;
}

Future<Uint8List?> _drainReadStream(PlatformFile file) async {
  final Stream<List<int>>? stream = file.readStream;
  if (stream == null) return null;
  final BytesBuilder builder = BytesBuilder(copy: false);
  await for (final List<int> chunk in stream) {
    builder.add(chunk);
  }
  final Uint8List collected = builder.takeBytes();
  return collected.isEmpty ? null : collected;
}

/// Validates a picked [PlatformFile] for format, size (<= 25 MB), and readable
/// data, normalizing `.m4a` variants cleanly to `audio/mp4`.
Future<ValidatedPickedAudio> validateAndReadPickedAudio(
  PlatformFile file, {
  required bool isWeb,
}) async {
  final String effectiveName = resolvePickedAudioFileName(file, isWeb: isWeb);
  final String? normalizedMime =
      CreatorUploadRepositoryImpl.normalizeAudioMimeType('', effectiveName);

  if (normalizedMime == null) {
    throw AudioPickValidationException(
      'Unsupported audio format "$effectiveName". Pick MP3, WAV, M4A, AAC, or MP4 audio.',
    );
  }

  String? safePath;
  if (!isWeb) {
    final String? candidate = file.path?.trim();
    if (candidate != null &&
        candidate.isNotEmpty &&
        !candidate.startsWith('content://')) {
      safePath = candidate;
    }
  }

  Uint8List? bytes =
      (file.bytes != null && file.bytes!.isNotEmpty) ? file.bytes : null;
  if (bytes == null && (isWeb || safePath == null)) {
    bytes = await _drainReadStream(file);
  }

  final int sizeBytes = bytes?.length ?? file.size;
  if (sizeBytes <= 0) {
    throw const AudioPickValidationException(
      'Selected audio file appears empty or unreadable. Please choose another MP3, WAV, or M4A file.',
    );
  }

  if (sizeBytes > ComplianceConstants.maxAudioUploadBytes) {
    throw const AudioPickValidationException(
      'Audio file exceeds the 25 MB limit.',
    );
  }

  if (bytes == null && safePath == null) {
    throw const AudioPickValidationException(
      'Could not read audio file data from this location. Try saving the file to Device Storage or Downloads and picking it again.',
    );
  }

  return ValidatedPickedAudio(
    fileName: effectiveName,
    normalizedMimeType: normalizedMime,
    sizeBytes: sizeBytes,
    localPath: safePath,
    bytes: bytes,
  );
}
