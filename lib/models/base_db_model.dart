import "package:mysql_client/mysql_client.dart";

abstract class BaseDbModel {
  const BaseDbModel({required this.id});

  final int id;

  // Must be implemented in each child
  factory BaseDbModel.fromDb(ResultSetRow row) => throw UnimplementedError();
  Map<String, dynamic> getDbValues() => throw UnimplementedError();
}
