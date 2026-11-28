import React, { Suspense, lazy } from 'react';
import { ArrowLeft, Lock, Mail, MessageSquare } from 'lucide-react';
import { STUDIO_CONTACT } from '../../assets/js/studio-logic.js';
import { createProductionPendingRepository } from '../platform/productionRepository';
import { StudioBrandMark } from '../platform/StudioBrandMark';

const DevPortalWorkspace = import.meta.env.DEV
  ? lazy(() =>
      import('./DevPortalWorkspace').then((mod) => ({
        default: mod.DevPortalWorkspace,
      }))
    )
  : null;

const PortalProductionNotice: React.FC = () => {
  const productionRepo = createProductionPendingRepository();

  return (
    <div className="min-h-screen flex flex-col bg-[#F3F0E9] text-[#171717]">
      <header className="bg-[#FAF8F4] border-b border-[rgba(23,23,23,0.13)]">
        <div className="max-w-[1040px] mx-auto px-4 sm:px-5 lg:px-8 h-[68px] flex items-center justify-between gap-4">
          <a href="./index.html" aria-label="AV·STUDIO — Ir al sitio público" className="min-w-0 shrink-0">
            <StudioBrandMark variant="dark" compact />
          </a>

          <div className="flex items-center gap-3 shrink-0">
            <a
              href="./index.html"
              className="hidden sm:inline-flex items-center gap-1.5 px-3.5 py-2 text-[0.8125rem] font-semibold border border-[rgba(23,23,23,0.22)] bg-[#FFFFFF] text-[#171717] rounded-[4px] hover:border-[#171717] transition-colors whitespace-nowrap"
            >
              <ArrowLeft className="h-3.5 w-3.5" aria-hidden="true" />
              <span>Sitio público</span>
            </a>
            <a
              href={STUDIO_CONTACT.whatsappBaseUrl}
              target="_blank"
              rel="noopener noreferrer"
              className="px-3.5 sm:px-4 py-2 text-[0.8125rem] font-semibold bg-[#171717] text-[#F3F0E9] rounded-[4px] hover:bg-[#9E4A28] transition-colors whitespace-nowrap shrink-0"
            >
              Contactar al estudio
            </a>
          </div>
        </div>
      </header>

      <main className="flex-1 max-w-[1040px] w-full mx-auto px-5 lg:px-8 py-10 lg:py-14">
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 items-start">
          <section className="lg:col-span-7 border border-[rgba(23,23,23,0.13)] bg-[#FFFFFF] rounded-[6px] p-6 sm:p-9 space-y-5">
            <div className="flex flex-wrap items-center justify-between gap-2 pb-4 border-b border-[rgba(23,23,23,0.12)]">
              <div className="inline-flex items-center gap-2 text-[0.75rem] font-semibold tracking-[0.06em] uppercase text-[#9E4A28] av-mono">
                <Lock className="h-3.5 w-3.5" aria-hidden="true" />
                <span>Portal privado de clientes · En preparación</span>
              </div>
              <span className="av-mono text-[0.75rem] text-[#5C5B57]">
                {productionRepo.mode}
              </span>
            </div>

            <h1 className="av-display text-[2rem] sm:text-[2.5rem] text-[#171717] leading-[1.12]">
              Acceso privado disponible cuando las cuentas autenticadas estén habilitadas
            </h1>

            <p className="text-[0.95rem] text-[#30302E] leading-relaxed">
              Este portal permitirá a cada cliente invitado consultar exclusivamente el progreso real de su proyecto web,
              sus etapas, actualizaciones, propuesta acordada, pagos verificados y entregables compartidos.
            </p>

            <p className="text-[0.875rem] text-[#5C5B57] leading-relaxed">
              Por seguridad y transparencia, en producción no se cargan perfiles de demostración, proyectos ficticios,
              porcentajes de avance simulados ni enlaces parametrizados de ejemplo mientras{' '}
              <strong>Supabase Auth</strong> y <strong>Row Level Security (RLS)</strong> no estén activos.
            </p>

            <div className="pt-2 flex flex-wrap items-center gap-3">
              <a
                href="./index.html"
                className="inline-flex items-center gap-2 px-5 py-2.5 text-[0.875rem] font-semibold bg-[#171717] text-[#F3F0E9] rounded-[4px] hover:bg-[#9E4A28] transition-colors"
              >
                <ArrowLeft className="h-4 w-4" aria-hidden="true" />
                <span>Volver al sitio público</span>
              </a>
            </div>
          </section>

          <aside className="lg:col-span-5 border border-[rgba(23,23,23,0.13)] bg-[#171717] text-[#F3F0E9] rounded-[6px] p-6 sm:p-7 space-y-5">
            <StudioBrandMark variant="light" showSignature compact />
            <div className="space-y-2">
              <h2 className="av-display text-[1.6rem] text-[#F3F0E9]">
                Atención directa con el estudio
              </h2>
              <p className="text-[0.875rem] text-[#B8B5AE] leading-relaxed">
                Si ya tienes un proyecto en curso o deseas iniciar tu página web con {STUDIO_CONTACT.owner} desde{' '}
                {STUDIO_CONTACT.city}, comunícate directamente por nuestros canales oficiales.
              </p>
            </div>
            <div className="space-y-3 pt-3 border-t border-[rgba(243,240,233,0.14)] text-[0.875rem]">
              <a
                href={STUDIO_CONTACT.whatsappBaseUrl}
                target="_blank"
                rel="noopener noreferrer"
                className="flex items-center gap-2.5 text-[#F3F0E9] hover:text-[#C96F4A]"
              >
                <MessageSquare className="h-4 w-4 text-[#C96F4A] shrink-0" aria-hidden="true" />
                <span>WhatsApp: {STUDIO_CONTACT.whatsappDisplay}</span>
              </a>
              <a
                href={`mailto:${STUDIO_CONTACT.email}`}
                className="flex items-center gap-2.5 text-[#F3F0E9] hover:text-[#C96F4A]"
              >
                <Mail className="h-4 w-4 text-[#C96F4A] shrink-0" aria-hidden="true" />
                <span className="break-all">{STUDIO_CONTACT.email}</span>
              </a>
            </div>
          </aside>
        </div>
      </main>

      <footer className="border-t border-[rgba(23,23,23,0.13)] bg-[#FAF8F4] py-5 px-5 lg:px-8 text-[0.8125rem] text-[#5C5B57]">
        <div className="max-w-[1040px] mx-auto flex flex-wrap items-center justify-between gap-3">
          <span>AV·STUDIO · {STUDIO_CONTACT.owner} · {STUDIO_CONTACT.slogan}</span>
          <a href="./index.html" className="font-semibold text-[#171717] hover:text-[#9E4A28]">
            Volver al sitio público →
          </a>
        </div>
      </footer>
    </div>
  );
};

export const PortalApp: React.FC = () => {
  if (!import.meta.env.DEV || !DevPortalWorkspace) {
    return <PortalProductionNotice />;
  }
  return (
    <Suspense fallback={<div className="min-h-screen bg-[#F3F0E9]" aria-busy="true" />}>
      <DevPortalWorkspace />
    </Suspense>
  );
};
