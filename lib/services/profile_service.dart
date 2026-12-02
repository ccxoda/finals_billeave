import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileService {
  Future<String> fetchName() async {
    final row = await Supabase.instance.client
        .from('profiles')
        .select('name')
        .single();
    return row['name'] as String;
  }
}
