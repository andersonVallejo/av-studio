import test from 'node:test';
import assert from 'node:assert/strict';
import { createDemoStudioRepository } from './repositories';
import {
  PENDING_PERSISTENCE_OPERATIONS,
  createProductionPendingRepository,
  resolvePortalDemoClientId,
  resolveStudioEnvironmentMode,
} from './productionRepository';

test('resolveStudioEnvironmentMode strictly separates local dev and production', () => {
  assert.equal(resolveStudioEnvironmentMode(true), 'demo-in-memory');
  assert.equal(resolveStudioEnvironmentMode(false), 'production-pending');
});

test('createDemoStudioRepository loads in-memory demonstration records in local dev', async () => {
  const repo = createDemoStudioRepository();
  assert.equal(repo.mode, 'demo-in-memory');
  assert.equal(repo.isDemoMode, true);

  const dataset = await repo.loadWorkspaceDataset();
  assert.ok(dataset.clients.length >= 3);
  assert.ok(dataset.leads.length >= 3);
  assert.ok(dataset.proposals.length >= 2);
  assert.ok(dataset.projects.length >= 2);
  assert.ok(dataset.payments.length >= 2);
  assert.equal(dataset.categories.length, 16);
  assert.equal(dataset.showcases.length, 16);
});

test('createProductionPendingRepository returns zero fictional records in production', async () => {
  const repo = createProductionPendingRepository();
  assert.equal(repo.mode, 'production-pending');
  assert.equal(repo.isDemoMode, false);

  const dataset = await repo.loadWorkspaceDataset();
  assert.equal(dataset.profiles.length, 0);
  assert.equal(dataset.clients.length, 0);
  assert.equal((dataset.clientMemberships || []).length, 0);
  assert.equal(dataset.leads.length, 0);
  assert.equal(dataset.proposals.length, 0);
  assert.equal(dataset.projects.length, 0);
  assert.equal(dataset.projectUpdates.length, 0);
  assert.equal(dataset.projectFiles.length, 0);
  assert.equal(dataset.payments.length, 0);
  assert.equal(dataset.categories.length, 0);
  assert.equal(dataset.showcases.length, 0);
  assert.equal((dataset.notificationLogs || []).length, 0);

  assert.deepEqual(await repo.listClients(), []);
  assert.deepEqual(await repo.listLeads(), []);
  assert.deepEqual(await repo.listProposals(), []);
  assert.deepEqual(await repo.listProjects(), []);
  assert.deepEqual(await repo.listProjectUpdates('prj-demo-01'), []);
  assert.deepEqual(await repo.listProjectFiles('prj-demo-01'), []);
  assert.deepEqual(await repo.listPayments(), []);
  assert.deepEqual(await repo.listNotificationLogs(), []);
});

test('resolvePortalDemoClientId honors ?demoClient= only in local dev and ignores it in production', () => {
  assert.equal(resolvePortalDemoClientId('?demoClient=cli-demo-02', true), 'cli-demo-02');
  assert.equal(resolvePortalDemoClientId('', true), 'cli-demo-01');

  assert.equal(resolvePortalDemoClientId('?demoClient=cli-demo-01', false), null);
  assert.equal(resolvePortalDemoClientId('?demoClient=cli-demo-02', false), null);
  assert.equal(resolvePortalDemoClientId('', false), null);
});

test('PENDING_PERSISTENCE_OPERATIONS documents pending Supabase modules honestly', () => {
  const modules = new Set(PENDING_PERSISTENCE_OPERATIONS.map((op) => op.module));
  for (const required of ['leads', 'clientes', 'propuestas', 'proyectos', 'pagos', 'catalogo', 'portal'] as const) {
    assert.ok(modules.has(required), `Missing pending persistence documentation for ${required}`);
  }
  assert.ok(
    PENDING_PERSISTENCE_OPERATIONS.every((op) => op.status === 'pending-supabase-rls')
  );
});
