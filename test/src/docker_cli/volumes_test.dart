/* Copyright (C) S. Brett Sutton - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Brett Sutton <bsutton@onepub.dev>, Jan 2022
 */

import 'dart:io';

import 'package:dcli/dcli.dart';
import 'package:docker2/docker2.dart';
import 'package:docker2/src/docker_cli/exceptions.dart';
import 'package:path/path.dart';
import 'package:test/test.dart';

void main() {
  test('volumes create/find/delete', () async {
    final volume = Volume.create();
    testVolume(volume);

    await withTempFileAsync((path) async {
      final name = basename(path);
      final t2 = Volume.create(name: name);
      testVolume(t2);
    });
  });

  test('volume labels preserve equals signs and empty values', () {
    final result = Process.runSync('docker', [
      'volume',
      'create',
      '--label',
      'token=a=b=c',
      '--label',
      'empty=',
    ]);
    expect(result.exitCode, 0, reason: result.stderr.toString());
    final name = result.stdout.toString().trim();
    expect(name, isNotEmpty);
    try {
      final volume = Volumes().findByName(name);
      expect(volume, isNotNull);
      final labels = {
        for (final label in volume!.labels) label.key: label.value
      };
      expect(labels['token'], 'a=b=c');
      expect(labels['empty'], '');
    } finally {
      final removed = Process.runSync('docker', ['volume', 'rm', name]);
      expect(removed.exitCode, 0, reason: removed.stderr.toString());
    }
  });

  test('container volumes', () async {
    final volume = Volume.create();
    testVolume(volume);

    await withTempFileAsync((path) async {
      final name = basename(path);
      final t2 = Volume.create(name: name);
      testVolume(t2);
    });
  });

  test('volume - failed delete', () {
    final images = Images().findAllByName('hello-world:latest');
    final Image image;
    if (images.isEmpty) {
      image = Docker().pull('hello-world:latest');
    } else {
      image = images.first;
    }

    final volume = Volume.create();

    final container =
        Container.create(image, volumes: [VolumeMount(volume, '/data')]);

    expect(volume.delete, throwsA(isA<DockerCommandFailed>()));

    container.delete();
    volume.delete();

    expect(Volumes().findByName(volume.name) == null, isTrue);
  });
}

void testVolume(Volume volume) {
  final found = Volumes().findByName(volume.name);
  expect(found != null, isTrue);
  expect(found == volume, isTrue);
  expect(found!.scope == 'local', isTrue);
  expect(found.driver == 'local', isTrue);

  found.delete();
  expect(Volumes().findByName(volume.name) == null, isTrue);
}
