import 'package:flutter/material.dart';
import '../core/supabase_config.dart';

class AuthGuard {
  static Future<bool> esAdmin() async {
    final usuario = supabase.auth.currentUser;
    if (usuario == null) return false;

    try {
      final res = await supabase
          .from('perfiles')
          .select('is_admin')
          .eq('id', usuario.id)
          .single();
      return res['is_admin'] == true;
    } catch (_) {
      return false;
    }
  }
}
