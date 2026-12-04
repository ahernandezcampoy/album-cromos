# Arquitectura Técnica - MisCromos

Aplicación web progresiva y responsiva para el control y seguimiento de colecciones de cromos a nivel familiar.

## 1. Stack Tecnológico

* **Frontend:** Vue 3 (Composition API) + Vite.
* **Estilos:** Tailwind CSS v4 (integrado vía `@tailwindcss/vite`, sin `tailwind.config.js`).
* **Backend / Base de Datos (BaaS):** Supabase (PostgreSQL + API REST autogenerada mediante `@supabase/supabase-js`).
* **Control de Versiones:** Git + GitHub (`ahernandezcampoy/album-cromos`).
* **Despliegue / Hosting:** Vercel (despliegue continuo automático en cada `git push` a `main`).

---

## 2. Estructura del Proyecto

```text
album-cromos/
├── index.html                      # Título de pestaña dinámico ("MisCromos")
├── vite.config.js                  # Plugins de Vue y Tailwind v4
├── .env.local                      # Credenciales locales de Supabase (ignorado por Git)
└── src/
    ├── main.js                     # Punto de entrada de Vue
    ├── style.css                   # Directivas globales (@import "tailwindcss";)
    ├── supabase.js                 # Instancia cliente de conexión con Supabase
    ├── App.vue                     # Layout principal, barra de navegación y enrutamiento por estado ('list', 'album', 'form')
    └── components/
        ├── CollectionList.vue      # Catálogo inicial de álbumes con portadas clicables y porcentaje de progreso
        ├── CollectionForm.vue      # Formulario unificado de creación y edición de colecciones y grupos especiales
        └── AlbumGrid.vue           # Vista de álbum: cabecera, filtros, bloques separados (regulares/especiales), marcado optimista, exportación de faltas y scroll-to-top 