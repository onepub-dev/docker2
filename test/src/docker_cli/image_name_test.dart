/* Copyright (C) S. Brett Sutton - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Brett Sutton <bsutton@onepub.dev>, Jan 2022
 */

import 'package:docker2/docker2.dart';
import 'package:test/test.dart';

void main() {
  test('image name ...', () {
    var imageName = ImageName.fromName('ubuntu');
    expect(imageName.registry, isNull);
    expect(imageName.repository, isNull);
    expect(imageName.name, equals('ubuntu'));
    expect(imageName.tag, isNull);
    expect(imageName.fullname, 'ubuntu');

    imageName = ImageName.fromName('canonical/ubuntu');
    expect(imageName.registry, isNull);
    expect(imageName.repository, equals('canonical'));
    expect(imageName.name, equals('ubuntu'));
    expect(imageName.tag, isNull);
    expect(imageName.fullname, 'canonical/ubuntu');

    imageName = ImageName.fromName('docker.io/canonical/ubuntu');
    expect(imageName.name, equals('ubuntu'));
    expect(imageName.repository, equals('canonical'));
    expect(imageName.registry, equals('docker.io'));
    expect(imageName.tag, isNull);
    expect(imageName.fullname, 'docker.io/canonical/ubuntu');

    imageName = ImageName.fromName('docker.io/canonical/ubuntu:latest');
    expect(imageName.name, equals('ubuntu'));
    expect(imageName.repository, equals('canonical'));
    expect(imageName.registry, equals('docker.io'));
    expect(imageName.tag, equals('latest'));
    expect(imageName.fullname, 'docker.io/canonical/ubuntu:latest');

    imageName = ImageName.fromName('docker.io/canonical/ubuntu:22.04');
    expect(imageName.name, equals('ubuntu'));
    expect(imageName.repository, equals('canonical'));
    expect(imageName.registry, equals('docker.io'));
    expect(imageName.tag, equals('22.04'));
    expect(imageName.fullname, 'docker.io/canonical/ubuntu:22.04');

    imageName = ImageName.fromName('docker.io/ubuntu:22.04');
    expect(imageName.name, equals('ubuntu'));
    expect(imageName.repository, isNull);
    expect(imageName.registry, equals('docker.io'));
    expect(imageName.tag, equals('22.04'));
    expect(imageName.fullname, 'docker.io/ubuntu:22.04');

    imageName = ImageName.fromName('docker.io/ubuntu');
    expect(imageName.name, equals('ubuntu'));
    expect(imageName.repository, isNull);
    expect(imageName.registry, equals('docker.io'));
    expect(imageName.tag, isNull);
    expect(imageName.fullname, 'docker.io/ubuntu');
  });

  test('registry with a port and nested repository paths', () {
    for (final (fullname, registry, repository, tag) in [
      ('localhost:5000/app', 'localhost:5000', null, null),
      ('localhost:5000/app:1.2', 'localhost:5000', null, '1.2'),
      ('localhost/app', 'localhost', null, null),
      ('gcr.io/project/repo/app:1', 'gcr.io', 'project/repo', '1'),
      ('project/repo/app:1', null, 'project/repo', '1'),
      ('[::1]:5000/project/app:1', '[::1]:5000', 'project', '1'),
    ]) {
      final imageName = ImageName.fromName(fullname);
      expect(imageName.registry, registry, reason: fullname);
      expect(imageName.repository, repository, reason: fullname);
      expect(imageName.name, 'app', reason: fullname);
      expect(imageName.tag, tag, reason: fullname);
      expect(imageName.fullname, fullname);
    }
  });
  test('compare names without ignoring registry or implied latest tag', () {
    final name = ImageName.fromName('localhost:5000/project/app');
    expect(
        name.isSameFullname(
            Image.fromName('localhost:5000/project/app:latest')),
        isTrue);
    expect(
        name.isSameFullname(
            Image.fromName('localhost:5001/project/app:latest')),
        isFalse);
    expect(name.isSameFullname(Image.fromName('localhost:5000/project/app:1')),
        isFalse);
  });
}
