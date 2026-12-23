import 'dart:convert';
import 'dart:io';

void main(List<String> arguments) {
  final releaseMode = arguments.contains('--release');
  final errors = <String>[];
  final manifestFile = File('assets/data/heritage_images.json');
  if (!manifestFile.existsSync()) {
    stderr.writeln('Media rights check failed: manifest is missing.');
    exitCode = 1;
    return;
  }

  final decoded =
      jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
  final images = decoded;
  final registeredPaths = <String>{};
  var prototypeOnly = 0;
  var cleared = 0;

  for (final entry in images.entries) {
    final record = entry.value as Map<String, dynamic>;
    final path = record['assetPath'] as String?;
    final requiredText = <String>[
      'alt',
      'creator',
      'licenseName',
      'modifications',
    ];
    for (final field in requiredText) {
      if ((record[field] as String?)?.trim().isEmpty ?? true) {
        errors.add('${entry.key}: missing $field');
      }
    }
    if (path == null ||
        path.startsWith('http://') ||
        path.startsWith('https://')) {
      errors.add('${entry.key}: assetPath must be a local bundled path');
    } else {
      registeredPaths.add(path.replaceAll('\\', '/'));
      if (!File(path).existsSync()) {
        errors.add('${entry.key}: asset file does not exist: $path');
      }
    }
    switch (record['rightsStatus']) {
      case 'prototype-only':
        prototypeOnly++;
      case 'cleared':
        cleared++;
        if ((record['sourceUrl'] as String?)?.isEmpty ?? true) {
          errors.add('${entry.key}: cleared media requires a source URL');
        }
        if ((record['licenseUrl'] as String?)?.isEmpty ?? true) {
          errors.add('${entry.key}: cleared media requires a license URL');
        }
      default:
        errors.add('${entry.key}: invalid rightsStatus');
    }
  }

  final imageFiles = Directory('assets/images')
      .listSync()
      .whereType<File>()
      .map((file) => file.path.replaceAll('\\', '/'))
      .where((path) => !path.endsWith('/heritage-logo.png'))
      .toSet();
  for (final path in imageFiles.difference(registeredPaths)) {
    errors.add('Unregistered image file: $path');
  }
  for (final path in registeredPaths.difference(imageFiles)) {
    errors.add('Registered path is not present in assets/images: $path');
  }

  final dartFiles = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'));
  final remoteImagePattern = RegExp(r'(Image\.network|NetworkImage)\s*\(');
  for (final file in dartFiles) {
    if (remoteImagePattern.hasMatch(file.readAsStringSync())) {
      errors.add('Remote runtime image API found in ${file.path}');
    }
  }

  if (images.length != 24) {
    errors.add('Expected 24 registered images; found ${images.length}.');
  }
  if (prototypeOnly != 13) {
    errors.add('Expected 13 prototype-only images; found $prototypeOnly.');
  }
  if (cleared != 11) errors.add('Expected 11 cleared images; found $cleared.');
  if (releaseMode && prototypeOnly > 0) {
    errors.add('Release blocked: $prototypeOnly prototype-only images remain.');
  }

  if (errors.isNotEmpty) {
    stderr.writeln(
      'Media rights check failed (${releaseMode ? 'release' : 'prototype'} mode):',
    );
    for (final error in errors) {
      stderr.writeln(' - $error');
    }
    exitCode = 1;
    return;
  }
  stdout.writeln(
    'Media rights check passed: ${images.length} registered assets ($cleared cleared, $prototypeOnly prototype-only).',
  );
}
