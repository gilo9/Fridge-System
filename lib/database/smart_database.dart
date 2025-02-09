import "dart:io";

import "package:mysql_client/mysql_client.dart";
import "package:smart_fridge/database/db_configs.dart";
import "package:smart_fridge/database/db_where_stmt.dart";

import "package:smart_fridge/models/base_db.dart";
import "package:smart_fridge/models/current_order.dart";
import "package:smart_fridge/models/fridge.dart";
import "package:smart_fridge/models/user.dart";
import "package:smart_fridge/models/fridge_item.dart";
import "package:smart_fridge/models/expired_fridge_item.dart";
import "package:smart_fridge/models/order.dart";

// Smart database class
// * If used properly, it has build-in SQL Injection Protection
abstract class SmartDatabase {
  static late final DbConfigs configs;

  static final Map<Type, String> _objectTables = {
    Fridge: "Fridges",
    User: "Users",
    FridgeItem: "Items",
    ExpiredFridgeItem: "Expired",
    Order: "Orders",
    CurrentOrder: "CurrentOrder"
  };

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
            Name VARCHAR(255) NOT NULL
          );

          CREATE TABLE Users (
            Id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
            FridgeId INT NOT NULL,
            Name VARCHAR(255) NOT NULL,
            FOREIGN KEY (FridgeId) REFERENCES Fridges(Id)
          );
          
          CREATE TABLE Items (
            Id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
            FridgeId INT NOT NULL,
            Name VARCHAR(255) NOT NULL,
            ExpiredOn DATE NOT NULL,
            InsertedOn DATE NOT NULL,
            Amount INT NOT NULL,
            IsLitres BOOLEAN NOT NULL,
            FOREIGN KEY (FridgeId) REFERENCES Fridges(Id)
          );
          
          CREATE TABLE Expired (
            Id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
            FridgeId INT NOT NULL,
            Name VARCHAR(255) NOT NULL,
            ExpiredOn DATE NOT NULL,
            Removal DATE NOT NULL,
            Amount INT NOT NULL,
            FOREIGN KEY (FridgeId) REFERENCES Fridges(Id)
          );
          
          CREATE TABLE Orders (
            Id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
            FridgeId INT NOT NULL,
            ItemList LONGTEXT NOT NULL,
            OrderDate DATE NOT NULL,
            FOREIGN KEY (FridgeId) REFERENCES Fridges(Id)
          );
          
          CREATE TABLE CurrentOrder (
            Id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
            FridgeId INT NOT NULL,
            Item VARCHAR(225) NOT NULL,
            Amount INT NOT NULL,
            FOREIGN KEY (FridgeId) REFERENCES Fridges(Id)
          ); 
        """);
    }on SocketException catch(e){
      print(e);
      return false;
    }catch(e){
      print(e);
      return false;
    } finally {
      await pool.close();
    }

    return true;
  }

  static Future<bool> insertData<T extends BaseDbModel>(T item) async {
    final table = _objectTables[T]!;

    bool isSuccess = false;
    final pool = _getConnection();

    try {
      // Will transform keys to something like: `:Name, :Age, ...`
      final data = item.getDbValues();
      final keys = data.keys.map((k) => ":$k").join(",");

      final results =
      await pool.execute("INSERT INTO $table VALUES ($keys)", data);

      isSuccess = results.affectedRows > BigInt.from(0);
    } catch(e){
      print(e);
      isSuccess = false;
      return isSuccess;
    } finally {
      await pool.close();
    }

    return isSuccess;
  }

  // This is required because we cannot just do `T.fromDb(row)` :(
  static T _get<T>(ResultSetRow row) {
    if (T == Fridge) return Fridge.fromDb(row) as T;
    if (T == User) return User.fromDb(row) as T;
    if (T == FridgeItem) return FridgeItem.fromDb(row) as T;
    if (T == ExpiredFridgeItem) return ExpiredFridgeItem.fromDb(row) as T;
    if (T == Order) return Order.fromDb(row) as T;
    if (T == CurrentOrder) return CurrentOrder.fromDb(row) as T;

    // Error case
    throw ArgumentError();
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

      // Ignore condition for the first `where stmt`
      final firstWhereStmtStr =
          "${firstWhereStmt.key} ${firstWhereStmt.value.action
          .getAction()} :${firstWhereStmt.key}";

      // Map remaining statements including their conditions
      final restWhereStmts = where.entries
          .skip(1)
          .map((e) =>
      "${e.value.condition.getCondition()} ${e.key} ${e.value.action
          .getAction()} :${e.key}")
          .join(" ");

      // Complete where part of SQL query
      final wherePart = firstWhereStmtStr +
          (restWhereStmts.isNotEmpty ? " $restWhereStmts" : "");

      final request = "SELECT * FROM $table WHERE $wherePart";
      final results = await pool.execute(request, data);

      items.addAll(results.rows.map((r) => _get<T>(r)));

    }catch(e){
      print(e);
      return items;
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
    } catch(e) {
      print(e);
      isSuccess = false;
      return isSuccess;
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
      final updateSets = data.keys.skipWhile((k) => k == "Id").map((k) => "$k = :$k").join(", ");

      final results = await pool.execute(
          "UPDATE $table SET $updateSets WHERE Id = :Id", data);

      isSuccess = results.affectedRows > BigInt.from(0);
    } catch(e) {
      print(e);
      isSuccess = false;
      return isSuccess;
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
    } catch(e) {
      print(e);
      isSuccess = false;
      return isSuccess;
    } finally {
      await pool.close();
    }

    return isSuccess;
  }
}
