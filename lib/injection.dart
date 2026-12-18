import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:task_management/injection.config.dart';

/// Application dependency container.
final ls = GetIt.instance;

/// Registers services and presentation factories after Firebase starts.
@InjectableInit(preferRelativeImports: false)
Future<void> injectionInit() async {
  ls.init();
}
