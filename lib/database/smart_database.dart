import "package:mysql_client/mysql_client.dart";
import "package:smart_fridge/database/db_configs.dart";
import "package:smart_fridge/database/db_where_stmt.dart";

import "package:smart_fridge/models/base_db_model.dart";
import "package:smart_fridge/models/fridge.dart";
import "package:smart_fridge/models/fridge_access_code.dart";
import "package:smart_fridge/models/user.dart";
import "package:smart_fridge/models/fridge_item.dart";
import "package:smart_fridge/models/fridge_alert.dart";
import "package:smart_fridge/models/order.dart";

// Smart database class
// * If used properly, it has build-in SQL Injection Protection
abstract class SmartDatabase {
  static late final DbConfigs configs;

  static final Map<Type, String> _objectTables = {
    Fridge: "Fridges",
    User: "Users",
    FridgeItem: "FridgeItems",
    FridgeAlert: "FridgeAlerts",
    FridgeAccessCode: "FridgeAccessCodes",
    Order: "Orders",
  };

  // This is required because we cannot just do `T.fromDb(row)` :(
  static T _get<T>(ResultSetRow row) {
    if (T == Fridge) return Fridge.fromDb(row) as T;
    if (T == User) return User.fromDb(row) as T;
    if (T == FridgeItem) return FridgeItem.fromDb(row) as T;
    if (T == FridgeAlert) return FridgeAlert.fromDb(row) as T;
    if (T == FridgeAccessCode) return FridgeAccessCode.fromDb(row) as T;
    if (T == Order) return Order.fromDb(row) as T;

    // Error case
    throw ArgumentError();
  }

  static MySQLConnectionPool _getConnection() {
    return MySQLConnectionPool(
      host: configs.databaseIp,
      port: 3306,
      userName: "root",
      password: "root",
      databaseName: "smart_fr_db",
      maxConnections: 1,
      timeoutMs: 1000, // Timeout 1s per command
    );
  }

  // TODO: to be removed
  static Future<bool> createTable() async {
    final pool = _getConnection();

    try {
      final results = await pool.execute("""
          CREATE TABLE Fridges (
            Id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
            Name VARCHAR(255) NOT NULL,
            Address VARCHAR(512) NOT NULL
          );

          CREATE TABLE Users (
            Id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
            FridgeId INT NULL,
            Email VARCHAR(255) NOT NULL UNIQUE,
            PasswordHash VARCHAR(255) NOT NULL,
            Role ENUM('Head Chef', 'Chef', 'Driver') NOT NULL,
            FOREIGN KEY (FridgeId) REFERENCES Fridges(Id) ON DELETE CASCADE
          );
          
          CREATE TABLE FridgeItems (
            Id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
            FridgeId INT NOT NULL,
            Name VARCHAR(255) NOT NULL,
            ExpiredOn DATE NOT NULL,
            InsertedOn DATE NOT NULL,
            Amount INT NOT NULL,
            AlertAmount INT NOT NULL,
            AmountType ENUM('Kg', 'Litres', 'Units') NOT NULL,
            FOREIGN KEY (FridgeId) REFERENCES Fridges(Id) ON DELETE CASCADE
          );

          CREATE TABLE FridgeAlerts (
            Id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
            FridgeId INT NOT NULL,
            FridgeItemId INT NOT NULL,
            Status ENUM('Active', 'Delivering', 'Fulfilled') NOT NULL,
            FOREIGN KEY (FridgeId) REFERENCES Fridges(Id) ON DELETE CASCADE,
            FOREIGN KEY (FridgeItemId) REFERENCES FridgeItems(Id) ON DELETE CASCADE
          );
          
          CREATE TABLE Orders (
            Id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
            FridgeId INT NOT NULL,
            ItemList TEXT NOT NULL,
            OrderDate DATE NOT NULL,
            DeliveredDate DATE NULL,
            DriverId INT NULL,
            Status ENUM('Created', 'Assigned', 'Delivered') NOT NULL,
            FOREIGN KEY (FridgeId) REFERENCES Fridges(Id) ON DELETE CASCADE,
            FOREIGN KEY (DriverId) REFERENCES Users(Id) ON DELETE CASCADE
          );

          CREATE TABLE FridgeAccessCodes (
            Id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
            FridgeId INT NOT NULL,
            AccessCode CHAR(4) NOT NULL,
            ValidUntil DATETIME NOT NULL,
            DriverId INT NULL,
            FOREIGN KEY (FridgeId) REFERENCES Fridges(Id) ON DELETE CASCADE,
            FOREIGN KEY (DriverId) REFERENCES Users(Id) ON DELETE CASCADE
          );
        """);
    } finally {
      await pool.close();
    }

    return true;
  }

  static Future<int?> insertData<T extends BaseDbModel>(T item) async {
    final table = _objectTables[T]!;
    final pool = _getConnection();

    int? newItemId;
    try {
      // Will transform keys to something like: `:Name, :Age, ...`
      final data = item.getDbValues();
      final keys = data.keys.map((k) => ":$k").join(",");

      final result =
          await pool.execute("INSERT INTO $table VALUES ($keys)", data);

      newItemId = result.lastInsertID.toInt();
    } finally {
      await pool.close();
    }

    return newItemId;
  }

  static String _getWhereSingleStmt(MapEntry<String, DbWhereStmt> stmt,
      {bool isFirst = false}) {
    final target = stmt.value.action != DatabaseWhereActionEnum.inListInt
        ? ":${stmt.key}"
        : "(${(stmt.value.target as List<int>).join(", ")})";

    // Ignore condition for the first `where stmt`
    final condition = isFirst ? "" : "${stmt.value.condition.getCondition()} ";
    return "$condition${stmt.key} ${stmt.value.action.getAction()} $target";
  }

  static Future<List<T>> getData<T extends BaseDbModel>(
      Map<String, DbWhereStmt> where) async {
    final table = _objectTables[T]!;

    final List<T> items = [];
    final pool = _getConnection();

    try {
      final data = where.map((key, value) => MapEntry(key, value.target));

      final firstWhereStmt = where.entries.firstOrNull;
      if (firstWhereStmt == null) {
        throw Exception("Where condition MUST be provided");
      }

      // Map where statements
      final firstWhereStmtStr =
          _getWhereSingleStmt(firstWhereStmt, isFirst: true);
      final restWhereStmts =
          where.entries.skip(1).map(_getWhereSingleStmt).join(" ");

      // Complete where part of SQL query
      final wherePart = firstWhereStmtStr +
          (restWhereStmts.isNotEmpty ? " $restWhereStmts" : "");

      final request = "SELECT * FROM $table WHERE $wherePart";
      final results = await pool.execute(request, data);

      items.addAll(results.rows.map((r) => _get<T>(r)));
    } finally {
      await pool.close();
    }

    return items;
  }

  static Future<bool> deleteAllTableData<T extends BaseDbModel>() async {
    final table = _objectTables[T]!;

    bool isSuccess = false;
    final pool = _getConnection();

    try {
      // TODO!: Must contain proper WHERE statment as could be used simultaneously in multiple instances
      final results = await pool.execute("DELETE FROM $table");

      isSuccess = results.affectedRows > BigInt.from(0);
    } finally {
      await pool.close();
    }

    return isSuccess;
  }

  // Use simple update for now (update full object)
  static Future<bool> updateData<T extends BaseDbModel>(T item) async {
    final table = _objectTables[T]!;

    bool isSuccess = false;
    final pool = _getConnection();

    try {
      // Will transform keys to something like: `Name = :Name, Age = :Age, ...`
      final data = item.getDbValues();

      // Does not include `Id` in `updateSets`
      final updateSets = data.keys
          .skipWhile((k) => k == "Id")
          .map((k) => "$k = :$k")
          .join(", ");

      final results = await pool.execute(
          "UPDATE $table SET $updateSets WHERE Id = :Id", data);

      isSuccess = results.affectedRows > BigInt.from(0);
    } finally {
      await pool.close();
    }

    return isSuccess;
  }

  // Update single attribute only
  static Future<bool> updateSingleAttr<T extends BaseDbModel>(
      int id, dynamic value, String attr) async {
    final table = _objectTables[T]!;

    bool isSuccess = false;
    final pool = _getConnection();

    try {
      final data = {attr: value};
      final results = await pool.execute(
          "UPDATE $table SET $attr = :$attr WHERE Id = $id", data);

      isSuccess = results.affectedRows > BigInt.from(0);
    } finally {
      await pool.close();
    }

    return isSuccess;
  }
}
