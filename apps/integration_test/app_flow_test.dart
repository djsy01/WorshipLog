import 'package:integration_test/integration_test.dart';
import 'package:worship_log/core/api_client.dart';
import 'package:worship_log/core/constants.dart';

import 'content_flow.dart';
import 'home_flow.dart';
import 'settings_flow.dart';
import 'song_flow.dart';
import 'team_flow.dart';

void main() {
  final url = Uri.parse(const String.fromEnvironment('API_URL'));
  if (url.scheme != 'http' ||
      !const {'localhost', '127.0.0.1'}.contains(url.host) ||
      url.path != '/api' ||
      url.userInfo.isNotEmpty ||
      url.hasQuery ||
      url.hasFragment ||
      url.toString() != kApiUrl) {
    throw StateError('Pass a loopback API_URL with --dart-define.');
  }
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  dio.options.followRedirects = false;
  settingsFlows();
  homeFlows();
  contentFlows();
  songFlows();
  teamFlows();
}
