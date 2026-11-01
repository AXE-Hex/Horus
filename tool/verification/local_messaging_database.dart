/// Only disposable messaging test databases may receive fixture-cleanup SQL.
String get localMessagingDatabaseContainer {
  const name = String.fromEnvironment(
    'HORUS_LOCAL_DATABASE_CONTAINER',
    defaultValue: 'supabase_db_HorusRegression',
  );
  if (!const {
    'supabase_db_HorusRegression',
    'supabase_db_HorusCI',
  }.contains(name)) {
    throw StateError('Fixture cleanup requires an approved isolated database');
  }
  return name;
}
