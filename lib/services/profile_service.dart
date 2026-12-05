import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileService {
  final _db = Supabase.instance.client;
  static final ValueNotifier<String> nameNotifier = ValueNotifier<String>('');

  Future<String> fetchName() async {
    final row = await _db.from('profiles').select('name').single();
    nameNotifier.value = row['name'];
    return row['name'] as String;
  }

  Future<void> updateName(String newName) async {
    final updated = await _db
        .from('profiles')
        .update({'name': newName})
        .eq('id', _db.auth.currentUser!.id)
        .select('id');

    if (updated.isEmpty) {
      throw Exception('Profile not found.');
    }

    nameNotifier.value = newName;
  }
}
