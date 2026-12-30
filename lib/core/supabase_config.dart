const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
const authRedirect = 'com.lexivault.app.lexivault://login-callback';
/// 10.0.2.2 is the Android emulator's address for your PC.
const apiUrl = String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:8000');
