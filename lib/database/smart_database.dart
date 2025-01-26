import "package:mysql_client/mysql_client.dart";

abstract class SmartDatabase {
  // In Flutter: if method or attribute starts with '_' it is private
  static MySQLConnectionPool _getConnection() {
    return MySQLConnectionPool(
      host: "192.168.0.25",
      port: 3306,
      userName: "root",
      password: "root",
      databaseName: "smart_fr_db",
      maxConnections: 1,
    );
  }

  static Future<bool> createTable() async {
    final pool = _getConnection();

    try {
      final results = await pool.execute(
          "CREATE TABLE Users (Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, name VARCHAR(255), age INT); CREATE TABLE Items (Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, name VARCHAR(255), expiration DATE, inserted DATE, amount INT)");
    } finally {
      await pool.close();
    }

    return true;
  }

  static Future<bool> insertData() async {
    bool isSuccess = false;
    final pool = _getConnection();

    try {
      final results = await pool.execute(
        "INSERT INTO Items (name, expiration, inserted, amount) VALUES (:name, :expiration, :inserted, :amount)",
        {"name": "Steak", "expiration": "2025-02-26", "inserted": "2025-01-26", "amount": 20},
      );
      isSuccess = results.affectedRows > BigInt.from(0);
    } finally {
      await pool.close();
    }

    return isSuccess;
  }

  static Future<String> getData() async {
    String resultAsStr = "";
    final pool = _getConnection();

    try {
      final results =
          await pool.execute("SELECT * FROM Users WHERE Name = 'Account1'");

      for (var row in results.rows) {
        resultAsStr += "${row.assoc()}\n";
      }
    } finally {
      await pool.close();
    }

    return resultAsStr;
  }
}
