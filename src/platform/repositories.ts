import { DEMO_DATA } from './demoData';
import {
  PENDING_PERSISTENCE_OPERATIONS,
  SUPABASE_MIGRATION_BLUEPRINT,
  createProductionPendingRepository,
  type StudioDataRepository,
  type SupabaseTablePlan,
} from './productionRepository';
import type { StudioWorkspaceDataset } from './types';

export {
  PENDING_PERSISTENCE_OPERATIONS,
  SUPABASE_MIGRATION_BLUEPRINT,
  createProductionPendingRepository,
  type StudioDataRepository,
  type SupabaseTablePlan,
};

/**
 * Repositorio de demostración exclusivamente para desarrollo local (`import.meta.env.DEV`).
 * Todas las lecturas y mutaciones ocurren en memoria sobre `DEMO_DATA` sin persistencia real.
 * En producción (`vite build`) se utiliza `createProductionPendingRepository()` hasta conectar Supabase.
 */
export function createDemoStudioRepository(): StudioDataRepository {
  const cloneDataset = (): StudioWorkspaceDataset => structuredClone(DEMO_DATA);

  return {
    mode: 'demo-in-memory',
    isDemoMode: true,
    pendingPersistenceOperations: PENDING_PERSISTENCE_OPERATIONS,
    async loadWorkspaceDataset() {
      return cloneDataset();
    },
    async listProfiles() {
      return cloneDataset().profiles;
    },
    async listClients() {
      return cloneDataset().clients;
    },
    async listClientMemberships() {
      return cloneDataset().clientMemberships || [];
    },
    async listLeads() {
      return cloneDataset().leads;
    },
    async listProposals() {
      return cloneDataset().proposals;
    },
    async listProjects() {
      return cloneDataset().projects;
    },
    async listProjectUpdates(projectId: string) {
      return cloneDataset().projectUpdates.filter((u) => u.projectId === projectId);
    },
    async listProjectFiles(projectId: string) {
      return cloneDataset().projectFiles.filter((f) => f.projectId === projectId);
    },
    async listPayments() {
      return cloneDataset().payments;
    },
    async listCategories() {
      return cloneDataset().categories;
    },
    async listShowcases() {
      return cloneDataset().showcases;
    },
    async listNotificationLogs() {
      return cloneDataset().notificationLogs || [];
    },
  };
}
