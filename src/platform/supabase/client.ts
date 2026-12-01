import { createClient, type SupabaseClient } from '@supabase/supabase-js';
import type { Database } from '../database.types';

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL?.trim() ?? '';
const publishableKey = import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY?.trim() ?? '';

export const isSupabaseConfigured = Boolean(supabaseUrl && publishableKey);

/**
 * Browser-only Supabase client.
 *
 * The publishable key is intentionally public and all access remains protected
 * by PostgreSQL grants + RLS. Never replace it with a sb_secret_ key.
 */
export const supabaseClient: SupabaseClient<Database> | null = isSupabaseConfigured
  ? createClient<Database>(supabaseUrl, publishableKey, {
      db: {
        schema: 'public',
      },
      auth: {
        autoRefreshToken: true,
        detectSessionInUrl: true,
        flowType: 'pkce',
        persistSession: true,
        storageKey: 'av-studio-auth-v1',
      },
    })
  : null;

export function requireSupabaseClient(): SupabaseClient<Database> {
  if (!supabaseClient) {
    throw new Error(
      'Supabase no está configurado. Define VITE_SUPABASE_URL y VITE_SUPABASE_PUBLISHABLE_KEY.'
    );
  }

  return supabaseClient;
}
