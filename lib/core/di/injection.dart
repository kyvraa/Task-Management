import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:task_management/core/di/injection.config.dart';

/// Creates fresh repositories for each authenticated identity and space.
@InjectableInit(preferRelativeImports: false)
GetIt injectionInit() => GetIt.asNewInstance()..init();
