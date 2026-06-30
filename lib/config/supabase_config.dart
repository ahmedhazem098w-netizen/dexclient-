/// إعدادات Supabase — القيم تُمرر عبر --dart-define عند البناء
/// لا تضع القيم مباشرة هنا في الإنتاج
class SupabaseConfig {
  SupabaseConfig._();

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://yyracjybsfwpzuckymho.supabase.co',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inl5cmFjanlic2Z3cHp1Y2t5bWhvIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjkzNzE3MDEsImV4cCI6MjA4NDk0NzcwMX0.PUA1wmBVtHZM-cLBVLNVFj-k_kqeyZTcha5azjEubNo',
  );
}
