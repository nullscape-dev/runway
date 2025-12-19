import 'package:flutter/material.dart';
import 'package:isar/isar.dart';

abstract class Repository<T> {
  final Isar isar;
  Repository(this.isar);

  Future<List<T>> all();
  Future<int> count();
  T build(BuildContext context);
  Future<void> delete(int id);
  Future<T?> get(Id id);
  Future<void> save(T object);
  Stream<List<T>> watch();
}
