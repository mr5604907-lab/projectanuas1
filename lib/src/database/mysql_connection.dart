import 'package:mysql1/mysql1.dart';
import 'package:projectanuas1/config/database_config.dart';

class DatabaseHandle {
  DatabaseHandle(this.connection);

  final MySqlConnection connection;

  Future<void> close() async {
    await connection.close();
  }
}

Future<DatabaseHandle> openDatabase() async {
  final settings = ConnectionSettings(
    host: DatabaseConfig.host,
    port: DatabaseConfig.port,
    user: DatabaseConfig.user,
    password: DatabaseConfig.password.isEmpty ? null : DatabaseConfig.password,
    db: DatabaseConfig.dbName,
  );

  final connection = await MySqlConnection.connect(settings);
  return DatabaseHandle(connection);
}