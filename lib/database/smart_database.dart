import "package:mysql_client/mysql_client.dart";
import "package:smart_fridge/configs/configs.dart";

import "package:smart_fridge/models/base_db_model.dart";
import "package:smart_fridge/models/current_order.dart";
import "package:smart_fridge/models/user.dart";
import "package:smart_fridge/models/fridge_item.dart";
import "package:smart_fridge/models/expired_fridge_item.dart";
import "package:smart_fridge/models/order.dart";

enum DatabaseWhereEnum {
  equals,
  notEquals,
  more,
  moreOrEqual,
  less,
  lessOrEqual;

  String getAction() {
    switch (this) {
      case DatabaseWhereEnum.equals:
        return "=";
      case DatabaseWhereEnum.notEquals:
        return "!=";
      case DatabaseWhereEnum.more:
        return ">";
      case DatabaseWhereEnum.moreOrEqual:
        return ">=";
      case DatabaseWhereEnum.less:
        return "<";
      case DatabaseWhereEnum.lessOrEqual:
        return "<=";
    }
  }
}

class DatabaseWhereCondition {
  const DatabaseWhereCondition({
    required this.param,
    required this.whereAction,
    required this.target,
    this.isTargetAString = false,
  });

  final String param;
  final DatabaseWhereEnum whereAction;
  final String target;
  final bool isTargetAString;

  String getCondition() {
    return "$param ${whereAction.getAction()} ${isTargetAString ? "'$target'" : target}";
  }
}

// TODO: SQL injection protection
abstract class SmartDatabase {
  static final Map<Type, String> _objectTables = {
    User: "Users",
    FridgeItem: "Items",
    ExpiredFridgeItem: "Expired",
    Order: "Orders",
    CurrentOrder: "CurrentOrder"
  };

  static MySQLConnectionPool _getConnection() {
    return MySQLConnectionPool(
      host: Configs.config.databaseIp,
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
          CREATE TABLE Users (Id INT NOT NULL AUTO_INCREMENT PRIMARY KEY, Name VARCHAR(255)); 
          CREATE TABLE Items (Id INT NOT NULL AUTO_INCREMENT PRIMARY KEY, Name VARCHAR(255), Expiration DATE, Inserted DATE, Amount INT);
          CREATE TABLE Expired (Id INT NOT NULL AUTO_INCREMENT PRIMARY KEY, Name VARCHAR(255), Expiration DATE, Removal DATE, Amount INT); 
          CREATE TABLE Orders (Id INT NOT NULL AUTO_INCREMENT PRIMARY KEY, ItemList LONGTEXT, OrderDate DATE); 
          CREATE TABLE CurrentOrder (Id INT NOT NULL AUTO_INCREMENT PRIMARY KEY, Item VARCHAR(225), Amount INT); 
        """);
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
      // Will transform keys to something like: ` :Name, :Age, ... `
      final data = item.getDbValues();
      final keys = data.keys.map((k) => ":$k").join(",");

      final results =
          await pool.execute("INSERT INTO $table VALUES ($keys)", data);

      isSuccess = results.affectedRows > BigInt.from(0);
    } finally {
      await pool.close();
    }

    return isSuccess;
  }

  // This is required because we cannot just do `T.fromDb(row)` :(
  static T _get<T>(ResultSetRow row) {
    if (T == User) return User.fromDb(row) as T;
    if (T == FridgeItem) return FridgeItem.fromDb(row) as T;
    if (T == ExpiredFridgeItem) return ExpiredFridgeItem.fromDb(row) as T;
    if (T == Order) return Order.fromDb(row) as T;
    if (T == CurrentOrder) return CurrentOrder.fromDb(row) as T;

    // Error case
    throw ArgumentError();
  }

  static Future<List<T>> getData<T extends BaseDbModel>(
      {DatabaseWhereCondition? where}) async {
    final table = _objectTables[T]!;

    final List<T> items = [];
    final pool = _getConnection();

    try {
      String request = "SELECT * FROM $table";
      if (where != null) request += " WHERE ${where.getCondition()}";

      final results = await pool.execute(request);
      items.addAll(results.rows.map((r) => _get<T>(r)));
    } finally {
      await pool.close();
    }

    return items;
  }

  // Use simple update for now (update full object)
  static Future<bool> deleteAllTableData<T extends BaseDbModel>() async {
    final table = _objectTables[T]!;

    bool isSuccess = false;
    final pool = _getConnection();

    try {
      // !TODO: Must contain proper WHERE statment as could be used simultaneously in multiple instances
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
      // Will transform keys to something like: ` Name = :Name, Age = :age, ... `
      final data = item.getDbValues();
      final keys = data.keys.map((k) => "$k = :$k").join(",");

      final results = await pool.execute(
          "UPDATE $table SET $keys WHERE Id = ${item.id}", data);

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
      // Will transform keys to something like: ` Name = :Name, Age = :age, ... `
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
