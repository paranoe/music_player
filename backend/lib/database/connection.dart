import 'package:postgres/postgres.dart';

class DatabaseConnection {
  static final DatabaseConnection _instance = DatabaseConnection._internal();
  factory DatabaseConnection() => _instance;
  DatabaseConnection._internal();

  static Future<Connection> connect() async {
    try {
      final conn = await Connection.open(
        Endpoint(
          host: 'localhost',
          port: 5432,
          database: 'music_player',
          username: 'admin',
          password: 'admin123',
        ),
        settings: const ConnectionSettings(sslMode: SslMode.disable),
      );
      return conn;
    } catch (e) {
      print('Error connecting to database: $e');
      rethrow;
    }
  }
}