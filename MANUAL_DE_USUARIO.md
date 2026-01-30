# 📘 Manual de Usuario - Agente AI IT University

Este manual detalla la implementación, arquitectura y uso del Agente de Inteligencia Artificial para IT University.

---

## 🏗️ Arquitectura del Sistema

El sistema opera bajo una arquitectura **Hybrid RAG (Retrieval-Augmented Generation)**, combinando datos estructurados (Catálogo de Cursos) y no estructurados (Documentos DOCX) para alimentar a un modelo GPT-4o vía Telegram.

### Componentes Principales

1.  **N8N (Orquestador):** El cerebro del sistema. Gestiona el flujo de mensajes, conecta con APIs y ejecuta la lógica de negocio.
2.  **Supabase (PostgreSQL):** Base de datos relacional. Almacena:
    *   `customers`: Prospectos y leads capturados.
    *   `interactions`: Historial completo de chats para contexto (Memoria).
    *   `products`: Catálogo de cursos sincronizado.
3.  **Qdrant (Vector Database):** Base de datos vectorial. Permite a la IA buscar semánticamente en:
    *   Catálogo de Cursos (Búsqueda por similitud de temas).
    *   Documentos DOCX (Temarios, preguntas frecuentes, metodologías).
4.  **Telegram:** Interfaz de usuario final.
5.  **Google Sheets:** Fuente de verdad para el Catálogo de Cursos (Precios, Fechas, Detalles).

---

## 🤖 Flujos de Trabajo (Workflows)

### 1. 🧠 Main Orchestrator (`IT-UNIVERSITY_Main_Orchestrator_v3.7_STABLE_CONTEXT.json`)
Este es el flujo principal que interactúa con el cliente.
*   **Trigger:** Mensaje de Telegram.
*   **Proceso:**
    1.  **Identificación:** Busca o crea el usuario en Supabase (`customers`).
    2.  **Historial:** Recupera las últimas 10 interacciones para dar contexto a la IA (evita que olvide el nombre).
    3.  **RAG (Búsqueda):** Convierte la pregunta del usuario en un vector y busca en Qdrant información relevante (Cursos o Docs).
    4.  **Decisión (AI Agent):** Un modelo GPT-4o, configurado con el persona "Fernando", analiza el historial + contexto RAG y genera una respuesta.
    5.  **Respuesta:** Envía el mensaje por Telegram.

### 2. 🔄 Sync Manager (`IT-UNIVERSITY_Sync_Manager_Full_CRUD_v3.3_FIXED.json`)
Encargado de mantener la información actualizada.
*   **Trigger:** Webhook o Ejecución Manual.
*   **Proceso:**
    1.  Lee el **Google Sheet** "Base de Datos Cursos".
    2.  Actualiza **Supabase** (Tabla `products`).
    3.  Genera Embeddings y actualiza **Qdrant** (Colección `it_university`).
    4.  Elimina cursos obsoletos (Manejo de "Fantasmas").

---

## 🗄️ Base de Datos y Leads

### Esquema de Base de Datos (Supabase)

El sistema utiliza principalmente dos tablas para la gestión de clientes (Leads):

#### Tabla: `customers` (Leads)
Aquí se registran automáticamente los usuarios que interactúan con el bot.

| Columna | Tipo | Descripción |
| :--- | :--- | :--- |
| `id` | uuid | Identificador único. |
| `telegram_chat_id` | bigint | ID de chat de Telegram (clave única). |
| `first_name` | text | Nombre capturado de Telegram o proporcionado. |
| `last_name` | text | Apellido (si está disponible). |
| `phone` | text | Teléfono (si se captura). |
| `email` | text | Correo electrónico (si se captura). |
| `created_at` | timestamp | Fecha de primer contacto. |

#### Tabla: `interactions` (Historial)
Guarda cada mensaje para que la IA tenga "memoria".

| Columna | Tipo | Descripción |
| :--- | :--- | :--- |
| `customer_id` | uuid | Relación con la tabla `customers`. |
| `role` | text | 'user' (Cliente) o 'assistant' (IA). |
| `content` | text | El mensaje enviado/recibido. |

### Exportación de Leads
Para obtener la lista de leads:
1.  Vaya a su panel de **Supabase**.
2.  Abra el **Table Editor**.
3.  Seleccione la tabla `customers`.
4.  Haga clic en **"CSV / Export"** para descargar la base de datos de prospectos.

---

## 📂 Estructura de Archivos

*   **`IT-UNIVERSITY_Main_Orchestrator_...json`**: **IMPORTANTE**. El archivo del bot. Importar en N8N si se necesita restaurar.
*   **`IT-UNIVERSITY_Sync_Manager_...json`**: El archivo de sincronización de catálogo.
*   **`init_supabase_it_university.sql`**: Script SQL para crear las tablas desde cero.
*   **`scripts/`**: Carpeta con utilidades técnicas:
    *   `extract_catalog.py`: Script de respaldo para carga masiva inicial.
    *   `monitor_telegram_interaction.cjs`: Script para ver logs en tiempo real.
    *   `debug_history.cjs`: Herramienta para verificar si la IA "recuerda" conversaciones.

---

## 🚀 Guía de Implementación Rápida

### 1. Requisitos Previos
*   Instancia de N8N (Self-hosted o Cloud).
*   Cuenta de Supabase (URL y Key).
*   Instancia de Qdrant.
*   API Key de OpenAI.
*   Bot Token de Telegram.

### 2. Configuración de Entorno (.env)
Asegúrese de tener un archivo `.env` o credenciales en N8N con:
```bash
SUPABASE_URL=...
SUPABASE_KEY=...
OPENAI_API_KEY=...
QDRANT_URL=...
QDRANT_API_KEY=...
TELEGRAM_BOT_TOKEN=...
```

### 3. Carga de Base de Datos
Ejecute el contenido de `init_supabase_it_university.sql` en el SQL Editor de Supabase para crear las tablas.

### 4. Importación de Workflows
1.  En N8N, cree un nuevo workflow.
2.  "Import from File" -> Seleccione `IT-UNIVERSITY_Main_Orchestrator_v3.7_STABLE_CONTEXT.json`.
3.  Active el Workflow.
4.  Repita para el `Sync Manager`.

### 5. Verificación
Escriba "Hola" al bot en Telegram. Debería responder como "Fernando".

---

## 💡 Ejemplos de Uso

**Caso 1: Consulta de Curso**
> **Usuario:** "Hola, me interesa Ciberseguridad"
> **Agente:** "¡Hola! Soy Fernando... Claro que sí. En Ciberseguridad tenemos el curso 'CompTIA Security+'. ¿Buscas certificarte para tu trabajo actual?"
> *(El agente usa el contexto RAG para encontrar el curso y sigue el script de ventas)*

**Caso 2: Pregunta Institucional**
> **Usuario:** "¿Dónde están ubicados?"
> **Agente:** "Nos ubicamos en Explanada Puebla, Dirección: Privada Alejandra 512..."
> *(El agente usa la información inyectada en su Prompt del Sistema)*

**Caso 3: Memoria**
> **Usuario:** "Me llamo Tony"
> **Agente:** "Un gusto Tony..."
> *(5 minutos después)*
> **Usuario:** "¿Qué precio tiene?"
> **Agente:** "Claro Tony, el precio de lista es..."
> *(El agente recuerda el nombre gracias a la inyección de historial)*
