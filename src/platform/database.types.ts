export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export type Database = {
  // Allows to automatically instantiate createClient with right options
  // instead of createClient<Database, { PostgrestVersion: 'XX' }>(URL, KEY)
  __InternalSupabase: {
    PostgrestVersion: "17.1"
  }
  public: {
    Tables: {
      client_internal_notes: {
        Row: {
          author_profile_id: string
          client_id: string
          created_at: string
          id: string
          note_text: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          author_profile_id: string
          client_id: string
          created_at?: string
          id?: string
          note_text: string
          updated_at?: string
        }
        Update: {
          author_profile_id?: string
          client_id?: string
          created_at?: string
          id?: string
          note_text?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "client_internal_notes_author_profile_id_fkey"
            columns: ["author_profile_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "client_internal_notes_client_id_fkey"
            columns: ["client_id"]
            isOneToOne: false
            referencedRelation: "clients"
            referencedColumns: ["id"]
          },
        ]
      }
      client_memberships: {
        Row: {
          accepted_at: string | null
          client_id: string
          created_at: string
          id: string
          invited_at: string
          is_active: boolean
          member_role: string
          profile_id: string
          revoked_at: string | null
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          accepted_at?: string | null
          client_id: string
          created_at?: string
          id?: string
          invited_at?: string
          is_active?: boolean
          member_role?: string
          profile_id: string
          revoked_at?: string | null
          updated_at?: string
        }
        Update: {
          accepted_at?: string | null
          client_id?: string
          created_at?: string
          id?: string
          invited_at?: string
          is_active?: boolean
          member_role?: string
          profile_id?: string
          revoked_at?: string | null
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "client_memberships_client_id_fkey"
            columns: ["client_id"]
            isOneToOne: false
            referencedRelation: "clients"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "client_memberships_profile_id_fkey"
            columns: ["profile_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      clients: {
        Row: {
          business_name: string
          city: string
          contact_name: string
          converted_from_lead_id: string | null
          created_at: string
          email: string
          id: string
          sector: string
          status: string
          updated_at: string
          whatsapp: string
        }
        ComputedFields: never
        Insert: {
          business_name: string
          city?: string
          contact_name: string
          converted_from_lead_id?: string | null
          created_at?: string
          email: string
          id?: string
          sector: string
          status?: string
          updated_at?: string
          whatsapp?: string
        }
        Update: {
          business_name?: string
          city?: string
          contact_name?: string
          converted_from_lead_id?: string | null
          created_at?: string
          email?: string
          id?: string
          sector?: string
          status?: string
          updated_at?: string
          whatsapp?: string
        }
        Relationships: [
          {
            foreignKeyName: "fk_clients_converted_from_lead"
            columns: ["converted_from_lead_id"]
            isOneToOne: true
            referencedRelation: "leads"
            referencedColumns: ["id"]
          },
        ]
      }
      leads: {
        Row: {
          budget: string
          business: string
          contact_channel: string
          contact_value: string
          converted_at: string | null
          converted_client_id: string | null
          description: string
          desired_timeline: string
          id: string
          internal_notes: string
          name: string
          page_type: string
          received_at: string
          sector: string
          source_demo_slug: string | null
          status: string
        }
        ComputedFields: never
        Insert: {
          budget?: string
          business: string
          contact_channel: string
          contact_value: string
          converted_at?: string | null
          converted_client_id?: string | null
          description: string
          desired_timeline?: string
          id?: string
          internal_notes?: string
          name: string
          page_type: string
          received_at?: string
          sector: string
          source_demo_slug?: string | null
          status?: string
        }
        Update: {
          budget?: string
          business?: string
          contact_channel?: string
          contact_value?: string
          converted_at?: string | null
          converted_client_id?: string | null
          description?: string
          desired_timeline?: string
          id?: string
          internal_notes?: string
          name?: string
          page_type?: string
          received_at?: string
          sector?: string
          source_demo_slug?: string | null
          status?: string
        }
        Relationships: [
          {
            foreignKeyName: "fk_leads_converted_client"
            columns: ["converted_client_id"]
            isOneToOne: true
            referencedRelation: "clients"
            referencedColumns: ["id"]
          },
        ]
      }
      payments: {
        Row: {
          amount_usd: number
          client_id: string
          concept: string
          created_at: string
          id: string
          kind: string
          method: string
          project_id: string
          proposal_id: string | null
          receipt_file_name: string | null
          receipt_storage_path: string | null
          recorded_at: string
          reference_code: string
          status: string
          updated_at: string
          verification_note: string
          verified_at: string | null
          verified_by_profile_id: string | null
        }
        ComputedFields: never
        Insert: {
          amount_usd: number
          client_id: string
          concept: string
          created_at?: string
          id?: string
          kind: string
          method?: string
          project_id: string
          proposal_id?: string | null
          receipt_file_name?: string | null
          receipt_storage_path?: string | null
          recorded_at?: string
          reference_code?: string
          status?: string
          updated_at?: string
          verification_note?: string
          verified_at?: string | null
          verified_by_profile_id?: string | null
        }
        Update: {
          amount_usd?: number
          client_id?: string
          concept?: string
          created_at?: string
          id?: string
          kind?: string
          method?: string
          project_id?: string
          proposal_id?: string | null
          receipt_file_name?: string | null
          receipt_storage_path?: string | null
          recorded_at?: string
          reference_code?: string
          status?: string
          updated_at?: string
          verification_note?: string
          verified_at?: string | null
          verified_by_profile_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "fk_payments_project_client"
            columns: ["project_id", "client_id"]
            isOneToOne: false
            referencedRelation: "projects"
            referencedColumns: ["id", "client_id"]
          },
          {
            foreignKeyName: "fk_payments_proposal_client"
            columns: ["proposal_id", "client_id"]
            isOneToOne: false
            referencedRelation: "proposals"
            referencedColumns: ["id", "client_id"]
          },
          {
            foreignKeyName: "payments_client_id_fkey"
            columns: ["client_id"]
            isOneToOne: false
            referencedRelation: "clients"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "payments_verified_by_profile_id_fkey"
            columns: ["verified_by_profile_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      profiles: {
        Row: {
          created_at: string
          email: string
          full_name: string
          id: string
          is_active: boolean
          phone: string | null
          role: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          email: string
          full_name?: string
          id: string
          is_active?: boolean
          phone?: string | null
          role?: string
          updated_at?: string
        }
        Update: {
          created_at?: string
          email?: string
          full_name?: string
          id?: string
          is_active?: boolean
          phone?: string | null
          role?: string
          updated_at?: string
        }
        Relationships: []
      }
      project_files: {
        Row: {
          category: string
          client_id: string
          created_at: string
          file_name: string
          id: string
          mime_type: string
          project_id: string
          size_bytes: number
          storage_path: string
          uploaded_by_profile_id: string | null
          visibility: string
        }
        ComputedFields: never
        Insert: {
          category: string
          client_id: string
          created_at?: string
          file_name: string
          id?: string
          mime_type: string
          project_id: string
          size_bytes: number
          storage_path: string
          uploaded_by_profile_id?: string | null
          visibility?: string
        }
        Update: {
          category?: string
          client_id?: string
          created_at?: string
          file_name?: string
          id?: string
          mime_type?: string
          project_id?: string
          size_bytes?: number
          storage_path?: string
          uploaded_by_profile_id?: string | null
          visibility?: string
        }
        Relationships: [
          {
            foreignKeyName: "fk_project_files_project_client"
            columns: ["project_id", "client_id"]
            isOneToOne: false
            referencedRelation: "projects"
            referencedColumns: ["id", "client_id"]
          },
          {
            foreignKeyName: "project_files_uploaded_by_profile_id_fkey"
            columns: ["uploaded_by_profile_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      project_stages: {
        Row: {
          client_id: string
          completed_at: string | null
          created_at: string
          description: string
          id: string
          is_completed: boolean
          position: number
          project_id: string
          target_date: string | null
          title: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          client_id: string
          completed_at?: string | null
          created_at?: string
          description?: string
          id?: string
          is_completed?: boolean
          position: number
          project_id: string
          target_date?: string | null
          title: string
          updated_at?: string
        }
        Update: {
          client_id?: string
          completed_at?: string | null
          created_at?: string
          description?: string
          id?: string
          is_completed?: boolean
          position?: number
          project_id?: string
          target_date?: string | null
          title?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "fk_project_stages_project_client"
            columns: ["project_id", "client_id"]
            isOneToOne: false
            referencedRelation: "projects"
            referencedColumns: ["id", "client_id"]
          },
        ]
      }
      project_updates: {
        Row: {
          author_profile_id: string | null
          client_id: string
          created_at: string
          id: string
          message: string
          project_id: string
          published_at: string
          stage_label: string
          title: string
        }
        ComputedFields: never
        Insert: {
          author_profile_id?: string | null
          client_id: string
          created_at?: string
          id?: string
          message: string
          project_id: string
          published_at?: string
          stage_label?: string
          title: string
        }
        Update: {
          author_profile_id?: string | null
          client_id?: string
          created_at?: string
          id?: string
          message?: string
          project_id?: string
          published_at?: string
          stage_label?: string
          title?: string
        }
        Relationships: [
          {
            foreignKeyName: "fk_project_updates_project_client"
            columns: ["project_id", "client_id"]
            isOneToOne: false
            referencedRelation: "projects"
            referencedColumns: ["id", "client_id"]
          },
          {
            foreignKeyName: "project_updates_author_profile_id_fkey"
            columns: ["author_profile_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      projects: {
        Row: {
          client_id: string
          code: string
          created_at: string
          estimated_launch_date: string | null
          id: string
          name: string
          preview_url: string | null
          proposal_id: string | null
          sector: string
          start_date: string
          status: string
          summary: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          client_id: string
          code: string
          created_at?: string
          estimated_launch_date?: string | null
          id?: string
          name: string
          preview_url?: string | null
          proposal_id?: string | null
          sector: string
          start_date?: string
          status?: string
          summary?: string
          updated_at?: string
        }
        Update: {
          client_id?: string
          code?: string
          created_at?: string
          estimated_launch_date?: string | null
          id?: string
          name?: string
          preview_url?: string | null
          proposal_id?: string | null
          sector?: string
          start_date?: string
          status?: string
          summary?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "fk_projects_proposal_client"
            columns: ["proposal_id", "client_id"]
            isOneToOne: false
            referencedRelation: "proposals"
            referencedColumns: ["id", "client_id"]
          },
          {
            foreignKeyName: "projects_client_id_fkey"
            columns: ["client_id"]
            isOneToOne: false
            referencedRelation: "clients"
            referencedColumns: ["id"]
          },
        ]
      }
      proposal_items: {
        Row: {
          amount_usd: number
          created_at: string
          detail: string
          id: string
          position: number
          proposal_id: string
          title: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          amount_usd: number
          created_at?: string
          detail?: string
          id?: string
          position?: number
          proposal_id: string
          title: string
          updated_at?: string
        }
        Update: {
          amount_usd?: number
          created_at?: string
          detail?: string
          id?: string
          position?: number
          proposal_id?: string
          title?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "proposal_items_proposal_id_fkey"
            columns: ["proposal_id"]
            isOneToOne: false
            referencedRelation: "proposals"
            referencedColumns: ["id"]
          },
        ]
      }
      proposals: {
        Row: {
          client_id: string
          code: string
          conditions: string
          created_at: string
          deposit_percent: number
          estimated_weeks: string
          id: string
          issued_at: string
          lead_id: string | null
          proposal_group_id: string
          responded_at: string | null
          response_note: string
          sector: string
          status: string
          supersedes_proposal_id: string | null
          title: string
          updated_at: string
          valid_until: string | null
          version_number: number
        }
        ComputedFields: never
        Insert: {
          client_id: string
          code: string
          conditions?: string
          created_at?: string
          deposit_percent?: number
          estimated_weeks?: string
          id?: string
          issued_at?: string
          lead_id?: string | null
          proposal_group_id?: string
          responded_at?: string | null
          response_note?: string
          sector: string
          status?: string
          supersedes_proposal_id?: string | null
          title: string
          updated_at?: string
          valid_until?: string | null
          version_number?: number
        }
        Update: {
          client_id?: string
          code?: string
          conditions?: string
          created_at?: string
          deposit_percent?: number
          estimated_weeks?: string
          id?: string
          issued_at?: string
          lead_id?: string | null
          proposal_group_id?: string
          responded_at?: string | null
          response_note?: string
          sector?: string
          status?: string
          supersedes_proposal_id?: string | null
          title?: string
          updated_at?: string
          valid_until?: string | null
          version_number?: number
        }
        Relationships: [
          {
            foreignKeyName: "fk_proposals_lead_client"
            columns: ["lead_id", "client_id"]
            isOneToOne: false
            referencedRelation: "leads"
            referencedColumns: ["id", "converted_client_id"]
          },
          {
            foreignKeyName: "fk_proposals_supersedes"
            columns: [
              "supersedes_proposal_id",
              "client_id",
              "proposal_group_id",
            ]
            isOneToOne: false
            referencedRelation: "proposals"
            referencedColumns: ["id", "client_id", "proposal_group_id"]
          },
          {
            foreignKeyName: "proposals_client_id_fkey"
            columns: ["client_id"]
            isOneToOne: false
            referencedRelation: "clients"
            referencedColumns: ["id"]
          },
        ]
      }
    }
    Views: {
      [_ in never]: never
    }
    Functions: {
      check_and_record_lead_rate_limit: {
        Args: {
          p_ip_hash: string
          p_max_requests: number
          p_window_seconds: number
        }
        Returns: boolean
      }
      convert_lead_to_client: {
        Args: {
          p_business_name: string
          p_city: string
          p_contact_name: string
          p_email: string
          p_lead_id: string
          p_sector: string
          p_whatsapp: string
        }
        Returns: string
      }
      respond_to_proposal: {
        Args: { p_decision: string; p_message: string; p_proposal_id: string }
        Returns: undefined
      }
    }
    Enums: {
      [_ in never]: never
    }
    CompositeTypes: {
      [_ in never]: never
    }
  }
}

type DatabaseWithoutInternals = Omit<Database, "__InternalSupabase">

type DefaultSchema = DatabaseWithoutInternals[Extract<keyof Database, "public">]

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])[TableName] extends {
      Row: infer R
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema["Tables"] &
        DefaultSchema["Views"])
    ? (DefaultSchema["Tables"] &
        DefaultSchema["Views"])[DefaultSchemaTableNameOrOptions] extends {
        Row: infer R
      }
      ? R
      : never
    : never

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Insert: infer I
    }
    ? I
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Insert: infer I
      }
      ? I
      : never
    : never

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Update: infer U
    }
    ? U
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Update: infer U
      }
      ? U
      : never
    : never

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    | keyof DefaultSchema["Enums"]
    | { schema: keyof DatabaseWithoutInternals },
  EnumName extends (DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"]
    : never) = never,
> = DefaultSchemaEnumNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema["Enums"]
    ? DefaultSchema["Enums"][DefaultSchemaEnumNameOrOptions]
    : never

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    | keyof DefaultSchema["CompositeTypes"]
    | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends (PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"]
    : never) = never,
> = PublicCompositeTypeNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema["CompositeTypes"]
    ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
    : never

export const Constants = {
  public: {
    Enums: {},
  },
} as const
