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

  // TODO: to be removed
  static Future<bool> createTable() async {
    final pool = _getConnection();

    try {
      final results = await pool.execute("""
          CREATE TABLE Users (Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, name VARCHAR(255), age INT); 
          CREATE TABLE Items (Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, name VARCHAR(255), expiration DATE, inserted DATE, amount INT);
          CREATE TABLE Expired (Id int NOT NULL AUTO_INCREMENT PRIMARY KEY, name VARCHAR(255), expiration DATE, removal DATE, amount INT); 
        """);
    } finally {
      await pool.close();
    }

    return true;
  }

  static Future<bool> insertData(
      {required String table, required Map<String, dynamic> data}) async {
    bool isSuccess = false;
    final pool = _getConnection();

    try {
      // Will transform keys to something like: ' :name, :age, ...'
      final keys = data.keys.map((k) => ":$k").join(",");

      final results =
          await pool.execute("INSERT INTO $table VALUES (NULL, $keys)", data);
      isSuccess = results.affectedRows > BigInt.from(0);
    } finally {
      await pool.close();
    }

    return isSuccess;
  }

  // TODO: Add WHERE condition case
  // Added WHERE condition case - input as WHERE ...
  static Future<String> getData({required String table, required String data, String? where}) async {
    String resultAsStr = "";
    if (where == null){
      where = "";
    }
    final pool = _getConnection();

    try {
      String request = "SELECT $data FROM $table $where";
      print(request);
      final results = await pool.execute(request);

      for (var row in results.rows) {
        resultAsStr += "${row.assoc()},\n";

        // If want get item by column use:
        // row.colByName(columnName)
      }
    } finally {
      await pool.close();
    }

    return resultAsStr;
  }
}
