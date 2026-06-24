import 'package:{{project_name.snakeCase()}}/bootstrap.dart';
import 'package:{{project_name.snakeCase()}}/core/config/app_config.dart';

void main() => bootstrap(
      const AppConfig(
        flavor: Flavor.staging,
        apiBaseUrl: String.fromEnvironment(
          'API_BASE_URL',
          defaultValue: 'https://api.stg.{{org_name}}.com',
        ),
      ),
    );
