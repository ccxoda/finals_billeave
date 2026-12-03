import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:finals_billeave/models/category.dart';

class CategoryService {
  final _db = Supabase.instance.client;

  /// Default categories + this user's own (RLS returns both)
  Future<List<Category>> fetchCategories() async {
    final rows = await _db.from('categories').select().order('name');
    return rows.map<Category>((row) => Category.fromJson(row)).toList();
  }

  /// Creates a custom category for the signed-in user.
  /// user_id is filled in by the database default (auth.uid()).
  Future<Category> addCategory({
    required String name,
    required String icon,
  }) async {
    final row = await _db
        .from('categories')
        .insert({'name': name, 'icon': icon})
        .select()
        .single();
    return Category.fromJson(row);
  }
}
