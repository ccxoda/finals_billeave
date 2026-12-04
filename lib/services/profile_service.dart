import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileService {
  final _db = Supabase.instance.client;

  Future<String> fetchName() async {
    final row = await _db.from('profiles').select('name').single();
    return row['name'] as String;
  }

  Future<void> updateName(String name) async {
    final updated = await _db
        .from('profiles')
        .update({'name': name})
        .eq('id', _db.auth.currentUser!.id)
        .select('id');

    if (updated.isEmpty) {
      throw Exception('Profile not found.');
    }
  }
}
