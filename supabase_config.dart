import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> initSupabase() async {
  await Supabase.initialize(
    url:
        'https://ejaxcxjmvdcllirvcfrf.supabase.co', // Replace with your Supabase URL
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVqYXhjeGptdmRjbGxpcnZjZnJmIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTgxNzUzMDYsImV4cCI6MjA3Mzc1MTMwNn0.9H3HGMZZTH0V8z6Xv2xwhgLySJT2kPhiIpBf7QC9QpQ', // Replace with your anon key
  );
}
