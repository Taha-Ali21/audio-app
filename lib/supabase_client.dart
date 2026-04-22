import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseClientManager {
  static final client = Supabase.instance.client;

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: 'https://ujclcuxrvlsppkrrybmw.supabase.co',
      anonKey:
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVqY2xjdXhydmxzcHBrcnJ5Ym13Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzU3NDAzNDAsImV4cCI6MjA5MTMxNjM0MH0.R2sALNcRsc-q584ECuf05miFlYgJqXrN9kG4fk0KE1c',
    );
  }
}
