# AV·STUDIO — Plataforma Comercial de Diseño y Desarrollo Web

**Eslogan:** Ideas que toman forma.  
**Responsable:** Anderson Vallejo  
**Ubicación:** Ecuador (referencia comercial en Cuenca, Azuay)  
**WhatsApp:** +593 979 290 747 (`https://wa.me/593979290747`)  
**Correo:** `andersonvallejo021@gmail.com`

---

## Stack Tecnológico

AV·STUDIO combina un sitio editorial público ligero y 16 demostraciones estáticas independientes con una plataforma web compilada mediante Vite para los módulos internos en preparación:

- **HTML5**, **CSS3** (`assets/css/main.css`, `components.css`, `responsive.css`) y **JavaScript (ES Modules)** para la portada comercial (`index.html`), política de privacidad (`politica-privacidad.html`) y las 16 demostraciones independientes (`/demos/*`).
- **React 19**, **TypeScript** y **Tailwind CSS v4** para los espacios `admin.html` y `portal.html`.
- **Vite 8** como empaquetador multipunto de entrada (`vite build` con rutas relativas `base: './'`).
- **GitHub Pages** (`.github/workflows/deploy-pages.yml`) y **Cloudflare Workers** (`wrangler.jsonc`) para publicación de la carpeta compilada `dist/`.

---

## Estructura del Proyecto

```text
AV-STUDIO/
├── index.html                  # Portada comercial pública (sin modificaciones en esta fase)
├── politica-privacidad.html    # Política de privacidad
├── admin.html                  # Entrada al panel administrativo (en preparación en producción)
├── portal.html                 # Entrada al portal privado de clientes (en preparación en producción)
├── vite.config.ts              # Configuración multipunto de compilación Vite
├── wrangler.jsonc              # Configuración de activos estáticos para Cloudflare Workers
├── .github/workflows/
│   └── deploy-pages.yml        # Compilación y despliegue en GitHub Pages desde dist/
├── assets/
│   ├── css/                    # Estilos editoriales globales y responsive
│   ├── js/                     # Lógica pública, navegación, contacto y pruebas unitarias (.mjs)
│   ├── images/                 # Activos visuales del sitio público
│   └── icons/
├── public/assets/aistudio/     # Imagen principal de la portada
├── demos/                      # 16 demostraciones interactivas independientes + pruebas
└── src/
    ├── platform/               # Tipos de dominio, repositorios (dev vs producción) y utilidades
    ├── admin/                  # Módulos del panel administrativo
    └── portal/                 # Interfaz del portal de clientes
```

---

## Separación entre Desarrollo Local y Producción (`admin.html` y `portal.html`)

Antes de conectar la base de datos y autenticación definitivas, existe una separación estricta de entornos:

1. **Desarrollo local (`npm run dev` / `import.meta.env.DEV === true`):**
   - `admin.html` y `portal.html` utilizan `createDemoStudioRepository()` y los datos ficticios de `src/platform/demoData.ts` exclusivamente en memoria para probar módulos, filtros, cálculos y vistas.
   - Ninguna acción de formulario o cambio de estado en desarrollo local escribe en servidor ni persiste entre recargas.
   - `portal.html` permite simular clientes mediante el selector superior o el parámetro `?demoClient=<id>`.

2. **Producción (`npm run build` / GitHub Pages / Cloudflare Workers / `import.meta.env.PROD === true`):**
   - **Aviso importante:** **`admin.html` y `portal.html` aún NO cuentan con autenticación activa ni persistencia real en base de datos.**
   - Se utiliza `createProductionPendingRepository()`, que devuelve colecciones vacías y evita incluir el dataset de demostración en los bundles compilados de producción.
   - No se muestran clientes, solicitudes, propuestas, proyectos, porcentajes de avance, pagos ni notificaciones ficticias.
   - El selector «Simular vista por cliente» y el parámetro `?demoClient=` están completamente deshabilitados en producción.
   - Ambas páginas muestran un estado editorial informativo indicando que el acceso privado y la operación real se habilitarán cuando **Supabase Auth**, **PostgreSQL con Row Level Security (RLS)** y **Supabase Storage** queden integrados.

---

## Comandos Principales

```bash
npm ci              # Instalar dependencias exactas desde package-lock.json
npm run dev         # Servidor de desarrollo local en puerto 3000
npm run lint        # Verificación de tipos TypeScript (tsc --noEmit)
npm test            # Pruebas unitarias (assets/js, demos y src/platform)
npm run build       # Compilación de producción en ./dist
npm run preview     # Vista previa local de la compilación ./dist
```
