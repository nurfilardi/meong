/// Lingkungan aplikasi. Meong tidak memakai server sendiri.
enum AppEnv { dev, prod }

extension AppEnvX on AppEnv {
  bool get isProd => this == AppEnv.prod;
}
