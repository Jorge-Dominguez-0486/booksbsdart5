import 'package:supabase_flutter/supabase_flutter.dart';

// Configuración general de Supabase
const String supabaseUrl = 'https://bkibckexagghsnnksunl.supabase.co';
const String supabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJraWJja2V4YWdnaHNubmtzdW5sIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzcwMzg1NzYsImV4cCI6MjA5MjYxNDU3Nn0.1ZhUWAcQZZOUGG1jxAoaZh5Ha4JVq1gXK7HpC-qtCOg'; // Asegúrate de que sea tu clave completa

// Service role key - SOLO PARA OPERACIONES ADMIN
// PRECAUCIÓN: No compartas esta clave con nadie
const String supabaseServiceKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJraWJja2V4YWdnaHNubmtzdW5sIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc3NzAzODU3NiwiZXhwIjoyMDkyNjE0NTc2fQ.ylIu6iwl9b0i-6l9ulRxy_bblJmri0sQZtYqtY-PNOU';

// Cliente estándar para usuarios normales (respeta RLS)
final supabase = Supabase.instance.client;

// Cliente especial para operaciones de admin (se salta RLS)
// Se usa en funciones de borrado de usuarios o cambios de rol críticos
final supabaseAdmin = SupabaseClient(supabaseUrl, supabaseServiceKey);
