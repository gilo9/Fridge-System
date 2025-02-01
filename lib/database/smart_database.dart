import "package:mysql_client/mysql_client.dart";

import "package:smart_fridge/configs/configs.dart";

import "package:smart_fridge/models/base_db_model.dart";
import "package:smart_fridge/models/current_order.dart";
import "package:smart_fridge/models/user.dart";
import "package:smart_fridge/models/fridge_item.dart";
import "package:smart_fridge/models/expired_fridge_item.dart";
import "package:smart_fridge/models/order.dart";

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
          CREATE TABLE Orders (Id INT NOT NULL AUTO_INCREMENT PRIMARY KEY, itemList LONGTEXT, orderDate DATE); 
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
      // Will transform keys to something like: ` :name, :age, ... `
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

  // TODO: Add WHERE condition case
  // Added WHERE condition case - input as WHERE ...
  static Future<List<T>> getData<T extends BaseDbModel>({String? where}) async {
    final table = _objectTables[T]!;

    final List<T> items = [];
    final pool = _getConnection();
    where ??= "";

    try {
      String request = "SELECT * FROM $table $where";
      // print(request);
      final results = await pool.execute(request);
      items.addAll(results.rows.map((r) => _get<T>(r)));
    } finally {
      await pool.close();
    }

    return items;
  }
}
