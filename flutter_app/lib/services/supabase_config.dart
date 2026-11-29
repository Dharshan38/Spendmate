/// Supabase Configuration for SpendMate
/// 
/// 1. Create a free project at https://supabase.com
/// 2. In Project Settings > API, copy your Project URL and Anon Public Key
/// 3. Replace the placeholder values below:
class SupabaseConfig {
  static const String supabaseUrl = 'YOUR_SUPABASE_URL'; // e.g. 'https://xyzcompany.supabase.co'
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY'; // e.g. 'eyJh...'

  static bool get isConfigured =>
      supabaseUrl != 'YOUR_SUPABASE_URL' &&
      supabaseAnonKey != 'YOUR_SUPABASE_ANON_KEY' &&
      supabaseUrl.startsWith('https://');
}
