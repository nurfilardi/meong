import 'package:meong/bootstrap.dart';
import 'package:meong/core/config/env.dart';

Future<void> main() async {
  await bootstrap(env: AppEnv.prod);
}
