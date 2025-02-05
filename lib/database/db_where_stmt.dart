class DbWhereStmt {
  const DbWhereStmt({required this.condition, required this.action, required this.target});
  final DatabaseWhereConditionEnum condition; // Ignored in the first statement
  final DatabaseWhereActionEnum action;
  final dynamic target;
}

enum DatabaseWhereConditionEnum {
  and,
  or;

  String getCondition() {
    switch (this) {
      case DatabaseWhereConditionEnum.and:
        return "AND";
      case DatabaseWhereConditionEnum.or:
        return "OR";
    }
  }
}


enum DatabaseWhereActionEnum {
  equals,
  notEquals,
  more,
  moreOrEqual,
  less,
  lessOrEqual;

  String getAction() {
    switch (this) {
      case DatabaseWhereActionEnum.equals:
        return "=";
      case DatabaseWhereActionEnum.notEquals:
        return "!=";
      case DatabaseWhereActionEnum.more:
        return ">";
      case DatabaseWhereActionEnum.moreOrEqual:
        return ">=";
      case DatabaseWhereActionEnum.less:
        return "<";
      case DatabaseWhereActionEnum.lessOrEqual:
        return "<=";
    }
  }
}
