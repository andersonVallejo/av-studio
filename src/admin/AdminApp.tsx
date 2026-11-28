import React, { Suspense, lazy } from 'react';
import { ArrowLeft, Lock } from 'lucide-react';
import { STUDIO_CONTACT } from '../../assets/js/studio-logic.js';
import {
  PENDING_PERSISTENCE_OPERATIONS,
  createProductionPendingRepository,
} from '../platform/productionRepository';
import { StudioBrandMark } from '../platform/StudioBrandMark';

const DevAdminWorkspace = import.meta.env.DEV
  ? lazy(() =>
      import('./DevAdminWorkspace').then((mod) => ({
        default: mod.DevAdminWorkspace,
      }))
    )
  : null;

const AdminProductionNotice: React.FC = () => {
  const productionRepo = createProductionPendingRepository();

  return (
    <div className="min-h-screen flex flex-col bg-[#F3F0E9] text-[#171717]">
      <header className="bg-[#FAF8F4] border-b border-[rgba(23,23,23,0.13)]">
        <div className="max-w-[1040px] mx-auto px-5 lg:px-8 h-[72px] flex items-center justify-between gap-4">
          <a href="./index.html" aria-label="AV·STUDIO — Volver al sitio público" className="min-w-0 shrink-0">
            <StudioBrandMark variant="dark" compact />
          </a>

          <div className="flex items-center gap-3 shrink-0">
            <a
              href="./portal.html"
              className="hidden sm:inline-flex items-center px-3.5 py-2 text-[0.8125rem] font-semibold border border-[rgba(23,23,23,0.22)] bg-[#FFFFFF] text-[#171717] rounded-[4px] hover:border-[#171717] transition-colors whitespace-nowrap"
            >
              Portal de clientes
            </a>
            <a
              href="./index.html"
              className="inline-flex items-center gap-1.5 px-3.5 py-2 text-[0.8125rem] font-semibold bg-[#171717] text-[#F3F0E9] rounded-[4px] hover:bg-[#9E4A28] transition-colors whitespace-nowrap"
            >
              <ArrowLeft className="h-3.5 w-3.5" aria-hidden="true" />
              <span>Sitio público</span>
            </a>
          </div>
        </div>
      </header>

      <main className="flex-1 max-w-[1040px] w-full mx-auto px-5 lg:px-8 py-10 lg:py-14 space-y-8">
        <section className="border border-[rgba(23,23,23,0.13)] bg-[#FFFFFF] rounded-[6px] p-6 sm:p-10 space-y-6">
          <div className="flex flex-wrap items-center justify-between gap-3 pb-5 border-b border-[rgba(23,23,23,0.12)]">
            <div className="inline-flex items-center gap-2 text-[0.75rem] font-semibold tracking-[0.06em] uppercase text-[#9E4A28] av-mono">
              <Lock className="h-3.5 w-3.5" aria-hidden="true" />
              <span>Área administrativa · En preparación</span>
            </div>
            <span className="av-mono text-[0.75rem] text-[#5C5B57]">
              Modo: {productionRepo.mode}
            </span>
          </div>

          <div className="space-y-4 max-w-[68ch]">
            <h1 className="av-display text-[2.1rem] sm:text-[2.75rem] text-[#171717] leading-[1.1]">
              Panel administrativo en preparación para operación real
            </h1>
            <p className="text-[0.96875rem] text-[#30302E] leading-relaxed">
              Este entorno pertenece a la administración interna de <strong>AV·STUDIO · {STUDIO_CONTACT.owner}</strong>.
              En producción no se muestran clientes, solicitudes, presupuestos, proyectos, pagos, porcentajes ni notificaciones ficticias.
            </p>
            <p className="text-[0.9375rem] text-[#5C5B57] leading-relaxed">
              El acceso operativo y la gestión de registros permanecen deshabilitados hasta completar la conexión oficial con{' '}
              <strong>Supabase Auth</strong>, políticas <strong>Row Level Security (RLS)</strong>, base de datos PostgreSQL y almacenamiento privado.
            </p>
          </div>

          <div className="border border-[rgba(23,23,23,0.13)] bg-[#FAF8F4] rounded-[4px] p-5 space-y-3">
            <h2 className="text-[0.8125rem] font-semibold uppercase tracking-[0.05em] text-[#171717]">
              Capacidades pendientes de autenticación y persistencia real ({PENDING_PERSISTENCE_OPERATIONS.length})
            </h2>
            <ul className="grid grid-cols-1 md:grid-cols-2 gap-x-6 gap-y-2 text-[0.8125rem] text-[#30302E]">
              {PENDING_PERSISTENCE_OPERATIONS.map((item) => (
                <li key={`${item.module}-${item.operation}`} className="flex items-start gap-2">
                  <span className="av-mono text-[#9E4A28] font-semibold shrink-0">·</span>
                  <span>
                    <strong className="text-[#171717]">{item.operation}</strong>{' '}
                    <span className="text-[#5C5B57]">({item.table})</span>
                  </span>
                </li>
              ))}
            </ul>
          </div>

          <div className="flex flex-wrap items-center gap-3 pt-2">
            <a
              href="./index.html"
              className="inline-flex items-center gap-2 px-5 py-2.5 text-[0.875rem] font-semibold bg-[#171717] text-[#F3F0E9] rounded-[4px] hover:bg-[#9E4A28] transition-colors"
            >
              <ArrowLeft className="h-4 w-4" aria-hidden="true" />
              <span>Volver al sitio público AV·STUDIO</span>
            </a>
            <a
              href="./portal.html"
              className="inline-flex items-center gap-2 px-4 py-2.5 text-[0.875rem] font-semibold border border-[rgba(23,23,23,0.22)] bg-[#FAF8F4] text-[#171717] rounded-[4px] hover:border-[#171717] transition-colors"
            >
              <span>Ver estado del Portal de Clientes</span>
            </a>
          </div>
        </section>
      </main>

      <footer className="border-t border-[rgba(23,23,23,0.13)] bg-[#FAF8F4] py-5 px-5 lg:px-8 text-[0.8125rem] text-[#5C5B57]">
        <div className="max-w-[1040px] mx-auto flex flex-wrap items-center justify-between gap-3">
          <span>AV·STUDIO · {STUDIO_CONTACT.owner} · {STUDIO_CONTACT.slogan}</span>
          <a href="./index.html" className="font-semibold text-[#171717] hover:text-[#9E4A28]">
            Ir a inicio →
          </a>
        </div>
      </footer>
    </div>
  );
};

export const AdminApp: React.FC = () => {
  if (!import.meta.env.DEV || !DevAdminWorkspace) {
    return <AdminProductionNotice />;
  }
  return (
    <Suspense fallback={<div className="min-h-screen bg-[#F3F0E9]" aria-busy="true" />}>
      <DevAdminWorkspace />
    </Suspense>
  );
};
