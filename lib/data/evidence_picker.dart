import 'dart:typed_data';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef EvidencePicker = Future<List<XFile>> Function(String kind);
final evidencePickerProvider = Provider<EvidencePicker>(
  (ref) =>
      (kind) => openFiles(
        acceptedTypeGroups: [
          kind == 'image'
              ? const XTypeGroup(
                  label: 'images',
                  extensions: ['jpg', 'jpeg', 'png', 'webp'],
                )
              : kind == 'video'
              ? const XTypeGroup(
                  label: 'videos',
                  extensions: ['mp4', 'webm'],
                  mimeTypes: ['video/mp4', 'video/webm'],
                )
              : const XTypeGroup(
                  label: 'audio',
                  extensions: ['mp3', 'm4a', 'wav', 'ogg'],
                ),
        ],
      ),
);

class FieldAttachment {
  FieldAttachment.file(XFile file, {required this.audio, this.video = false})
    : name = file.name,
      file = file,
      assetPath = null,
      bytes = audio || video ? null : file.readAsBytes();
  const FieldAttachment.fixture(
    this.name, {
    required this.audio,
    this.video = false,
    this.assetPath,
  }) : bytes = null,
       file = null;
  final String name;
  final bool audio;
  final bool video;
  final String? assetPath;
  final Future<Uint8List>? bytes;
  final XFile? file;
  bool get isFixture =>
      bytes == null && (assetPath != null || name == 'Voice Note');
}

const initialFieldAttachments = [
  FieldAttachment.fixture(
    'IMG_0921.jpg',
    audio: false,
    assetPath: 'assets/images/jaintapur-megaliths.jpg',
  ),
  FieldAttachment.fixture('Voice Note', audio: true),
];
