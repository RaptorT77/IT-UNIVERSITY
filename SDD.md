# SDD - IT-UNIVERSITY
## Spec-Driven Development Document
**Versión**: 1.1 | **Fecha**: 2026-01-24 | **Estado**: ✅ Infraestructura Validada

---

## 1. Contexto del Proyecto
Sistema de atención automatizada vía WhatsApp para cliente con más de **800 SKUs** de productos químicos industriales. Implementación de RAG (Retrieval Augmented Generation) para consultas de productos sin alucinaciones, usando n8n como plataforma de orquestación principal.

**Cliente**: IT-UNIVERSITY (Productos químicos industriales)
**Meta**: Automatizar atención técnica y comercial 24/7 con enfoque en conversión.

---

## 2. Stack Tecnológico (Validado ✅)

| Componente | Tecnología | Estado | Endpoint/Config |
|:---|:---|:---:|:---|
| **Orquestación** | n8n (self-hosted) | 🟢 | `https://n8n.hcaa-ia.cloud` |
| **Base de Datos** | Supabase PostgreSQL | 🟢 | MCP Nativo (`qjhxwtpnmoeknhihhyke`) |
| **Vector Database** | Qdrant Cloud | 🟢 | `99f02589-...us-east4-0.gcp.cloud.qdrant.io:6333` |
| **Embeddings** | OpenAI `text-embedding-3-small` | 🟢 | 1536 dimensiones |
| **LLM** | GPT-4o-mini | 🟢 | Temperature: 0.3 |
| **Mensajería Dev** | Telegram Bot API | 🟡 | Token configurado en `.env` |
| **Mensajería Prod** | WhatsApp (Evolution API) | ⏳ | Pendiente migración |
| **IDE** | Google Antigravity + MCP | 🟢 | Skills personalizados activos |

---

## 3. Schema de Base de Datos (Desplegado ✅)

```sql
-- 5 tablas creadas via MCP apply_migration
customers (id UUID, phone, name, email, company, industry, location, lead_quality, created_at)
conversations (id UUID, customer_id FK, started_at, summary, outcome)
quotes (id UUID, quote_number SERIAL, customer_id FK, products JSONB, total, status, created_at)
appointments (id UUID, customer_id FK, scheduled_date, address, status)
interactions (id UUID, customer_id FK, interaction_type, summary, created_at)
```

> [!IMPORTANT]
> **Validación Crítica**: `quotes.products` confirmado como tipo `JSONB` ✅

---

## 4. Configuración RAG (Qdrant)

| Parámetro | Valor | Justificación |
|:---|:---|:---|
| **Colección** | `it-university_catalog_v1` | Nomenclatura versionada |
| **Dimensiones** | 1536 | Compatible con `text-embedding-3-small` |
| **Métrica** | Cosine | Óptima para embeddings normalizados |
| **Threshold Similitud** | 0.75 | Anti-alucinación (.antigravityrules) |
| **Estrategia ID** | Hash del SKU | Permite Upserts sin duplicados |

**Estructura de Metadatos por Producto**:
```json
{
  "sku": "IMP-QU-001",
  "name": "Nombre Producto",
  "category": "Categoría",
  "technical_specs": { },
  "safety_warnings": "Alertas de seguridad obligatorias",
  "complementary_products": ["SKU-A", "SKU-B"],
  "documentation_url": "URL Ficha Técnica"
}
```

---

## 5. Arquitectura del Sistema

```mermaid
flowchart TD
    subgraph Canales["Canales de Entrada"]
        TG[Telegram Bot]
        WA[WhatsApp Evolution API]
    end

    subgraph n8n["n8n Orchestrator"]
        ORCH[IT-UNIVERSITY_Main_Orchestrator_v1]
        RAG[IT-UNIVERSITY_RAG_Search]
        QUOTE[IT-UNIVERSITY_Quote_Generator]
        LOG[IT-UNIVERSITY_Interaction_Logger]
    end

    subgraph Backend["Backend Services"]
        QDRANT[(Qdrant Vector DB)]
        SUPABASE[(Supabase PostgreSQL)]
        OPENAI[OpenAI API]
    end

    TG --> ORCH
    WA --> ORCH
    ORCH --> RAG
    RAG --> QDRANT
    RAG --> OPENAI
    ORCH --> QUOTE
    QUOTE --> SUPABASE
    ORCH --> LOG
    LOG --> SUPABASE
```

---

## 6. Especificación de Workflows n8n

### 6.1 `IT-UNIVERSITY_Main_Orchestrator_v1`
| Campo | Valor |
|:---|:---|
| **Trigger** | Webhook (Telegram/WhatsApp) |
| **Función** | Router central de intenciones |
| **Sub-workflows** | RAG_Search, Quote_Generator, Interaction_Logger |
| **Memory** | Window Buffer (10 mensajes) |

### 6.2 `IT-UNIVERSITY_RAG_Search`
| Campo | Valor |
|:---|:---|
| **Input** | Query del usuario |
| **Output** | Top-K productos + metadata |
| **Fallback** | Si score < 0.75 → Escalado a humano |

### 6.3 `IT-UNIVERSITY_Quote_Generator`
| Campo | Valor |
|:---|:---|
| **Input** | Lista de SKUs + cantidades |
| **Output** | Cotización en `quotes` table |
| **Formato** | `products` como JSONB array |

### 6.4 `IT-UNIVERSITY_Interaction_Logger`
| Campo | Valor |
|:---|:---|
| **Trigger** | Cierre de conversación |
| **Output** | Log en `interactions` table |

---

## 7. Requerimientos Funcionales

| ID | Requerimiento | Prioridad | Estado |
|:---|:---|:---:|:---:|
| RF-01 | Ingestar y vectorizar catálogo de 800+ SKUs | Alta | ⏳ |
| RF-02 | Responder consultas en <3 segundos | Alta | ⏳ |
| RF-03 | 0% alucinación (threshold 0.75) | Crítica | ✅ Config |
| RF-04 | Conversaciones multi-turno | Media | ⏳ |
| RF-05 | Migración Telegram → WhatsApp sin cambios | Alta | ✅ Diseño |
| RF-06 | Trazabilidad de respuestas | Media | ⏳ |

---

## 8. Restricciones Técnicas

- ✅ Herramientas gratuitas o bajo costo (Supabase Free, Qdrant Cloud Free)
- ✅ Grado de producción para entrega a cliente
- ⏳ Alta disponibilidad (uptime >99%)
- ✅ No exponer información sensible (Service Keys en `.env`)
- ✅ Código documentado y modular

---

## 9. Nomenclatura y Convenciones

| Elemento | Convención | Ejemplo |
|:---|:---|:---|
| Workflows | `IT-UNIVERSITY_*` | `IT-UNIVERSITY_RAG_Search` |
| Variables | snake_case | `customer_phone` |
| Credenciales | `imperquimia_*` | `imperquimia_openai` |
| Tablas | snake_case plural | `customers`, `quotes` |
| Colecciones Qdrant | `imperquimia_*_v{N}` | `it-university_catalog_v1` |

---

## 10. Plan de Pruebas Anti-Alucinación

1. **Test de Producto Existente**: Query "impermeabilizante para techos" → Debe retornar SKUs reales.
2. **Test de Producto Inexistente**: Query "pintura fluorescente" (no existe) → Debe responder "No tengo esa información, te conecto con un ejecutivo".
3. **Test de Threshold**: Forzar resultado con score 0.74 → Debe activar fallback.
4. **Test de Upsert**: Actualizar precio de SKU → Vector debe actualizarse sin duplicar.

---

## 11. Credenciales y Variables de Entorno

```env
# Configuración validada en .env
OPENAI_API_KEY=REPLACE_WITH_YOUR_KEY
QDRANT_URL=https://...
QDRANT_API_KEY=REPLACE_WITH_YOUR_KEYg_v1
QDRANT_COLLECTION_NAME=it-university_catalog_v1
POSTGRES_HOST=db.qjhxwtpnmoeknhihhyke.supabase.co
N8N_BASE_URL=https://n8n.hcaa-ia.cloud
TELEGRAM_BOT_TOKEN=850...
```

---

## 12. Próximos Pasos

| Orden | Tarea | Responsable |
|:---:|:---|:---|
| 1 | Crear `IT-UNIVERSITY_Main_Orchestrator_v1` en n8n | Antigravity |
| 2 | Implementar ingesta de catálogo CSV → Qdrant | Antigravity |
| 3 | Configurar Telegram Webhook | Antigravity |
| 4 | Pruebas de integración RAG | Usuario |
| 5 | Migración a Evolution API (WhatsApp) | Fase 2 |

---

*Documento generado por Google Antigravity - Arquitecto de Soluciones HCAA*
