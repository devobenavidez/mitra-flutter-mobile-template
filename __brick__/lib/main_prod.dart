import 'package:{{project_name.snakeCase()}}/bootstrap.dart';
import 'package:{{project_name.snakeCase()}}/core/config/app_config.dart';

void main() => bootstrap(
      const AppConfig(
        flavor: Flavor.prod,
        apiBaseUrl: String.fromEnvironment(
          'API_BASE_URL',
          defaultValue: 'https://api.{{org_name}}.com',
        ),
      ),
    );
