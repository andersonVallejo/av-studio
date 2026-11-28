import type {
  Category,
  Client,
  ClientMembership,
  Lead,
  NotificationLog,
  Payment,
  PersistenceOperationSpec,
  Profile,
  Project,
  ProjectFile,
  ProjectUpdate,
  Proposal,
  Showcase,
  StudioEnvironmentMode,
  StudioWorkspaceDataset,
} from './types';

/**
 * Abstract repository contract decoupling all AV·STUDIO UI views from data storage.
 * - `demo-in-memory`: Exclusivo de desarrollo local (`import.meta.env.DEV === true`).
 * - `production-pending`: Entorno público de producción sin datos ficticios mientras
 *   Supabase Auth, PostgreSQL + RLS y Storage privado no estén conectados.
 * - `supabase`: Fase posterior al conectar el cliente oficial de Supabase.
 */
export interface StudioDataRepository {
  readonly mode: StudioEnvironmentMode;
  readonly isDemoMode: boolean;
  readonly pendingPersistenceOperations: readonly PersistenceOperationSpec[];
  loadWorkspaceDataset(): Promise<StudioWorkspaceDataset>;
  listProfiles(): Promise<Profile[]>;
  listClients(): Promise<Client[]>;
  listClientMemberships(): Promise<ClientMembership[]>;
  listLeads(): Promise<Lead[]>;
  listProposals(): Promise<Proposal[]>;
  listProjects(): Promise<Project[]>;
  listProjectUpdates(projectId: string): Promise<ProjectUpdate[]>;
  listProjectFiles(projectId: string): Promise<ProjectFile[]>;
  listPayments(): Promise<Payment[]>;
  listCategories(): Promise<Category[]>;
  listShowcases(): Promise<Showcase[]>;
  listNotificationLogs(): Promise<NotificationLog[]>;
}

/**
 * Inventario explícito de operaciones administrativas y de portal que hoy
 * operan únicamente en memoria (solo en desarrollo local) y requieren backend
 * real (Supabase Auth + PostgreSQL + RLS + Storage) antes de habilitarse en producción.
 */
export const PENDING_PERSISTENCE_OPERATIONS: readonly PersistenceOperationSpec[] = [
  {
    module: 'leads',
    operation: 'Recepción persistente y cambio de estado de solicitudes',
    table: 'leads',
    status: 'pending-supabase-rls',
    notes: 'Requiere Edge Function / RPC validado y lectura exclusiva del rol admin.',
  },
  {
    module: 'clientes',
    operation: 'Alta de clientes, conversión desde lead e invitación de membresías',
    table: 'clients, client_memberships, profiles',
    status: 'pending-supabase-rls',
    notes: 'Requiere Supabase Auth y políticas RLS basadas en membresía.',
  },
  {
    module: 'propuestas',
    operation: 'Guardado, versionado y respuesta de propuestas comerciales',
    table: 'proposals',
    status: 'pending-supabase-rls',
    notes: 'En desarrollo local solo crea borradores temporales en memoria.',
  },
  {
    module: 'proyectos',
    operation: 'Actualización de etapas, estado general y bitácora de avances',
    table: 'projects, project_updates',
    status: 'pending-supabase-rls',
    notes: 'Requiere persistencia PostgreSQL para sincronizarse entre admin y portal.',
  },
  {
    module: 'proyectos',
    operation: 'Carga, control de visibilidad y descarga firmada de entregables',
    table: 'project_files (Supabase Storage)',
    status: 'pending-supabase-rls',
    notes: 'Requiere buckets privados y URLs firmadas temporales.',
  },
  {
    module: 'pagos',
    operation: 'Registro de anticipos/saldos y verificación manual de comprobantes',
    table: 'payments',
    status: 'pending-supabase-rls',
    notes: 'En desarrollo local solo actualiza estado temporal en memoria.',
  },
  {
    module: 'catalogo',
    operation: 'Edición y destacado dinámico de categorías y demostraciones',
    table: 'categories, showcases',
    status: 'pending-supabase-rls',
    notes: 'Actualmente el catálogo público vive como módulo estático en el repositorio.',
  },
  {
    module: 'portal',
    operation: 'Acceso autenticado por cliente al proyecto y archivos asignados',
    table: 'profiles, client_memberships, projects',
    status: 'pending-supabase-rls',
    notes: 'El selector demo y el parámetro ?demoClient= están deshabilitados en producción.',
  },
];

export interface SupabaseTablePlan {
  table: keyof {
    profiles: true;
    clients: true;
    client_memberships: true;
    leads: true;
    proposals: true;
    projects: true;
    project_updates: true;
    project_files: true;
    payments: true;
    categories: true;
    showcases: true;
    notification_logs: true;
  };
  purpose: string;
  rlsPolicyPlan: string;
  currentStatus: string;
}

export const SUPABASE_MIGRATION_BLUEPRINT: SupabaseTablePlan[] = [
  {
    table: 'profiles',
    purpose: 'Perfiles vinculados a Supabase Auth (rol admin para Anderson Vallejo o client invitado).',
    rlsPolicyPlan: 'Cada usuario autenticado lee únicamente su propio perfil; admin lee y gestiona todos.',
    currentStatus: 'Contrato TypeScript preparado · Sin autenticación activa',
  },
  {
    table: 'clients',
    purpose: 'Ficha comercial y contacto de negocios clientes, con trazabilidad opcional converted_from_lead_id.',
    rlsPolicyPlan: 'Solo admin escribe; usuarios autenticados leen únicamente clientes donde poseen membresía activa.',
    currentStatus: 'Solo datos ficticios en desarrollo local · Vacío en producción',
  },
  {
    table: 'client_memberships',
    purpose: 'Relación N:M entre usuarios autenticados (profiles) y cuentas cliente (owner / collaborator).',
    rlsPolicyPlan: 'Admin gestiona invitaciones y membresías; el usuario solo lee sus propias membresías.',
    currentStatus: 'Contrato preparado para RLS multiusuario · Sin Auth activo',
  },
  {
    table: 'leads',
    purpose: 'Bandeja persistente de solicitudes enviadas desde el formulario público y enlace converted_client_id.',
    rlsPolicyPlan: 'Inserción pública validada vía Edge Function/RPC; lectura y actualización solo admin.',
    currentStatus: 'Solo datos ficticios en desarrollo local · Vacío en producción',
  },
  {
    table: 'proposals',
    purpose: 'Presupuestos versionados (proposal_group_id, version_number), entregables por ítem y condiciones.',
    rlsPolicyPlan: 'Admin gestiona versiones; cliente solo consulta propuestas asociadas a su membresía.',
    currentStatus: 'Constructor local en memoria · Sin guardado en servidor',
  },
  {
    table: 'projects',
    purpose: 'Múltiples proyectos por cliente con etapas, fechas objetivo, estado general y vista previa.',
    rlsPolicyPlan: 'Admin actualiza etapas; cliente solo consulta proyectos donde tiene membresía vigente.',
    currentStatus: 'Vista de progreso local · Sin persistencia',
  },
  {
    table: 'project_updates',
    purpose: 'Bitácora cronológica de avances compartidos con el cliente.',
    rlsPolicyPlan: 'Admin publica; cliente lee solo actualizaciones de sus proyectos.',
    currentStatus: 'Solo datos ficticios en desarrollo local · Vacío en producción',
  },
  {
    table: 'project_files',
    purpose: 'Metadatos, visibilidad (client / admin_only), autor (uploaded_by_profile_id) y rutas de Storage.',
    rlsPolicyPlan: 'URLs firmadas temporales de Storage validando membresía y visibilidad.',
    currentStatus: 'Solo listado visual en local · Sin carga ni descarga real',
  },
  {
    table: 'payments',
    purpose: 'Múltiples pagos por proyecto (anticipos, saldos, adicionales) con verificación manual.',
    rlsPolicyPlan: 'Admin verifica manualmente; cliente visualiza sus pagos sin editar estado.',
    currentStatus: 'Flujo visual en memoria en local · Sin pasarela ni subida real',
  },
  {
    table: 'categories',
    purpose: 'Catálogo maestro de los 16 sectores de negocio de AV·STUDIO.',
    rlsPolicyPlan: 'Lectura pública; edición reservada al rol admin.',
    currentStatus: 'Sincronizado con las 16 categorías reales del sitio público',
  },
  {
    table: 'showcases',
    purpose: 'Demostraciones interactivas asociadas a cada categoría.',
    rlsPolicyPlan: 'Lectura pública de demos publicadas; gestión reservada al rol admin.',
    currentStatus: 'Enlazado a las 16 demos reales (./demos/*)',
  },
  {
    table: 'notification_logs',
    purpose: 'Registro auditable de avisos por correo/Edge Functions (solicitud, propuesta, avance, pago).',
    rlsPolicyPlan: 'Escritura exclusiva desde Edge Functions / service_role; lectura reservada al rol admin.',
    currentStatus: 'Contrato preparado · Sin envío automático conectado',
  },
];

function createEmptyWorkspaceDataset(): StudioWorkspaceDataset {
  return {
    profiles: [],
    clients: [],
    clientMemberships: [],
    leads: [],
    proposals: [],
    projects: [],
    projectUpdates: [],
    projectFiles: [],
    payments: [],
    categories: [],
    showcases: [],
    notificationLogs: [],
  };
}

/**
 * Repositorio de producción previo a la conexión real con Supabase.
 * No importa `demoData.ts` y devuelve estrictamente colecciones vacías para
 * garantizar que ningún dato ficticio llegue al bundle o a la UI pública.
 */
export function createProductionPendingRepository(): StudioDataRepository {
  return {
    mode: 'production-pending',
    isDemoMode: false,
    pendingPersistenceOperations: PENDING_PERSISTENCE_OPERATIONS,
    async loadWorkspaceDataset() {
      return createEmptyWorkspaceDataset();
    },
    async listProfiles() {
      return [];
    },
    async listClients() {
      return [];
    },
    async listClientMemberships() {
      return [];
    },
    async listLeads() {
      return [];
    },
    async listProposals() {
      return [];
    },
    async listProjects() {
      return [];
    },
    async listProjectUpdates() {
      return [];
    },
    async listProjectFiles() {
      return [];
    },
    async listPayments() {
      return [];
    },
    async listCategories() {
      return [];
    },
    async listShowcases() {
      return [];
    },
    async listNotificationLogs() {
      return [];
    },
  };
}

/**
 * Determina el modo de entorno de ejecución.
 * Solo desarrollo local (`isDev === true`) habilita el dataset de demostración.
 */
export function resolveStudioEnvironmentMode(isDev: boolean): StudioEnvironmentMode {
  return isDev ? 'demo-in-memory' : 'production-pending';
}

/**
 * Resuelve el ID del cliente simulado para el Portal.
 * En producción (`isDev === false`) ignora cualquier `?demoClient=` y devuelve `null`.
 */
export function resolvePortalDemoClientId(search: string, isDev: boolean): string | null {
  if (!isDev) return null;
  const params = new URLSearchParams(search || '');
  const requested = params.get('demoClient')?.trim();
  return requested || 'cli-demo-01';
}
