# CONFIGURACIÓN MAESTRA DEL SISTEMA (v3.7 / v3.3)

Este documento centraliza **TODAS** las variables, credenciales y configuraciones lógicas necesarias para que el sistema "IT-UNIVERSITY AI Sales" funcione.

---

## 1. Mapeo de Credenciales en n8n
**CRÍTICO:** Los workflows JSON "Golden Master" buscan credenciales con estos nombres EXACTOS. Si las nombras diferente, los nodos fallarán.

| Servicio | Nombre EXACTO de la Credencial en n8n | Tipo de Credencial | Notas |
| :--- | :--- | :--- | :--- |
| **OpenAI** | `OpenAI API imperquimia` | OpenAI API | Usada para GPT-4o y Embeddings (`text-embedding-3-small`). |
| **Telegram** | `IT-UNIVERSITY Telegram Bot` | Telegram API | Token generado por BotFather. |
| **Supabase** | `Supabase REST API` | Header Auth | Header: `apikey` |
| **Qdrant** | `Qdrant API` | Header Auth | Header: `api-key` |
| **Google Sheets** | `Google Sheets NOV01` | Google Sheets OAuth2 | Requiere autenticación OAuth en Google Cloud console. |

---

## 2. Variables de Entorno (.env)
Configuraciones necesarias para los scripts de despliegue (`production_cutover.cjs`, etc.) y operación local.

```ini
# --- SEGURIDAD ---
# API Key de tu instancia de n8n (Settings > API).
# Necesaria para ejecutar los scripts de despliegue automático.
N8N_API_KEY=tu_api_key_de_n8n_aqui

# --- INTELIGENCIA ARTIFICIAL (OPENAI) ---
# Modelo actual: gpt-4o | Embeddings: text-embedding-3-small
OPENAI_API_KEY=sk-...
OPENAI_API_KEY=REPLACE_WITH_YOUR_KEY

# --- TELEGRAM BOT ---
TELEGRAM_BOT_TOKEN=123456:ABC-DEF...

# --- SUPABASE (MEMORIA) ---
# URL del Proyecto
SUPABASE_URL=https://bzyuqzfhemyfxzftahzj.supabase.co
# Service Role Key (Para administración) o Anon Key (Para cliente público)
SUPABASE_KEY=REPLACE_WITH_YOUR_KEY

# --- QDRANT (CEREBRO VECTORIAL) ---
# Cluster URL (Puerto 6333)
QDRANT_URL=https://...
# API Key del Cluster
QDRANT_API_KEY=REPLACE_WITH_YOUR_KEY
# Nombre de la Colección (Hardcoded en Workflows v3.3)
QDRANT_COLLECTION=it-university_catalog_v1

# --- GOOGLE SHEETS (FUENTE DE DATOS) ---
# ID de la Hoja de Cálculo (Spreadsheet ID)
SHEET_ID=1JfT-bJUMqianu68Q9W1XB93wfQ4lL00_bTMAKECEdZA
# Nombre de la Pestaña
SHEET_GID=0
```

---

## 3. Configuración Lógica (Hardcoded en JSONs)
Si deseas cambiar estos valores, deberás editar los nodos dentro de n8n.

### A. Política de Ventas (System Prompt)
*   **Archivo**: `IT-UNIVERSITY_Main_Orchestrator_v3.7_STABLE_CONTEXT.json`
*   **Nodo**: `AI Sales Engineer (Brain)1`
*   **Ubicación**: Sección `content` del mensaje `system`.
*   **Regla Clave**: *"POLÍTICA DE PRECIOS (MODO SILENCIOSO): OMITIR EL PRECIO a menos que lo pidan explícitamente."*

### B. Lógica de Sincronización (ETL)
*   **Archivo**: `IT-UNIVERSITY_Sync_Manager_Full_CRUD_v3.3_FIXED.json`
*   **Nodo**: `Set Sync Marker1`
*   **Lógica**: Genera un `batchId` basado en `Date.now()`.
*   **Nodo**: `Format & Hash ID1`
*   **Hashing**: `MD5(sku + "IMPERQUIMIA_SECRET_SALT")`.
    *   *Nota*: Si cambias el SALT, todos los IDs de Qdrant cambiarán y se duplicarán los productos. **NO TOCAR EL SALT**.

### C. Base de Datos Vectorial
*   **Dimensiones**: 1536
*   **Métrica de Distancia**: Cosine
*   **Payload Schema**:
    *   `sku`, `nombre`, `categoria`, `descripcion`, `precio_lista`, `rendimiento`, `productos_auxiliares`, `batch_id`.

---

## 4. IDs de Producción Actuales
Referencias para API Calls o Debugging.

*   **Workflow Chatbot (v3.7)**: `JCKCaixrRWbvPTTe`
*   **Workflow Sync (v3.3)**: `SiSDSNPBti98hSbp`

---
*Documento generado el 25 de Enero de 2026. Versión: Final Release.*
