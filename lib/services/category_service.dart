import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:finals_billeave/models/category.dart';

class CategoryService {
  Future<List<Category>> fetchCategories() async {
    final rows = await Supabase.instance.client
        .from('categories')
        .select()
        .order('name');
    return rows.map<Category>((r) => Category.fromJson(r)).toList();
  }
}
