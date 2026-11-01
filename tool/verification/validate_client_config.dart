import 'dart:io';
import 'package:horus/core/config/env_config.dart';

void main() {
  final url = Platform.environment['SUPABASE_URL'] ?? '';
  final key = Platform.environment['SUPABASE_PUBLISHABLE_KEY'] ?? '';
  final uri = Uri.tryParse(url);
  if (uri == null ||
      !uri.hasAuthority ||
      (uri.scheme != 'https' && !EnvConfig.isLocalSupabaseUrl(url)) ||
      !EnvConfig.isClientSafeKey(key)) {
    stderr.writeln(
      'Public Supabase client configuration is missing or unsafe.',
    );
    exitCode = 1;
    return;
  }
  stdout.writeln(
    'Client configuration is valid and contains no privileged key.',
  );
}
