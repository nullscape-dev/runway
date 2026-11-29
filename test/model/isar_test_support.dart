import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:isar_community/isar.dart';

Future<void> initializeIsarForTests() async {
  final packageConfig =
      jsonDecode(await File('.dart_tool/package_config.json').readAsString())
          as Map<String, dynamic>;
  final packages = packageConfig['packages'] as List<dynamic>;
  final package =
      packages.firstWhere(
            (entry) =>
                (entry as Map<String, dynamic>)['name'] ==
                'isar_community_flutter_libs',
          )
          as Map<String, dynamic>;
  final packageRoot = Directory.fromUri(
    Uri.parse(package['rootUri'] as String),
  );
  final libraryPath = switch (Platform.operatingSystem) {
    'windows' => '${packageRoot.path}\\windows\\libisar.dll',
    'linux' => '${packageRoot.path}/linux/libisar.so',
    'macos' => '${packageRoot.path}/macos/libisar.dylib',
    _ => throw UnsupportedError(
      'Isar integration tests are unsupported on ${Platform.operatingSystem}.',
    ),
  };

  await Isar.initializeIsarCore(libraries: {Abi.current(): libraryPath});
}
