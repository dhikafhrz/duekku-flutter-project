import 'package:hive/hive.dart';
// import 'dart:convert';

// part 'transaction.g.dart'; // optional if you later generate; not required for manual adapter

@HiveType(typeId: 0)
class TransactionModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  double amount;

  @HiveField(2)
  bool isIncome;

  @HiveField(3)
  DateTime date;

  @HiveField(4)
  String note;

  TransactionModel({
    required this.id,
    required this.amount,
    required this.isIncome,
    required this.date,
    this.note = '',
  });
}

class TransactionModelAdapter extends TypeAdapter<TransactionModel> {
  @override
  final int typeId = 0;

  @override
  TransactionModel read(BinaryReader reader) {
    final id = reader.readString();
    final amount = reader.readDouble();
    final isIncome = reader.readBool();
    final date = DateTime.fromMillisecondsSinceEpoch(reader.readInt());
    final note = reader.readString();
    return TransactionModel(id: id, amount: amount, isIncome: isIncome, date: date, note: note);
  }

  @override
  void write(BinaryWriter writer, TransactionModel obj) {
    writer.writeString(obj.id);
    writer.writeDouble(obj.amount);
    writer.writeBool(obj.isIncome);
    writer.writeInt(obj.date.millisecondsSinceEpoch);
    writer.writeString(obj.note);
  }
}
