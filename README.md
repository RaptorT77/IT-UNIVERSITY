# 🎓 IT University AI Agent

Agente de Ventas y Asesoría Educativa para IT University México, potenciado por Inteligencia Artificial, RAG Híbrido y N8N.

## 🌟 Características

*   **Atención 24/7** vía Telegram.
*   **Personalidad Definida:** "Fernando", asesor consultivo.
*   **Memoria Conversacional:** Recuerda el nombre y contexto del usuario.
*   **RAG Híbrido:** Busca en Catálogo de Cursos (Google Sheets) y Documentos (DOCX).
*   **Captura de Leads:** Almacenamiento automático en Supabase.
*   **Información Institucional:** Respuestas precisas sobre ubicación y horarios.

## 🚀 Inicio Rápido

Consulte el **[MANUAL DE USUARIO](MANUAL_DE_USUARIO.md)** para instrucciones detalladas de instalación, arquitectura y uso.

## 📂 Estructura del Proyecto

*   `IT-UNIVERSITY_Main_Orchestrator_...json`: **Workflow Principal (Chatbot)**.
*   `IT-UNIVERSITY_Sync_Manager_...json`: **Workflow de Sincronización de Datos**.
*   `init_supabase_it_university.sql`: Esquema de Base de Datos.
*   `scripts/`: Herramientas de depuración y scripts auxiliares.
*   `docs/`: Documentación del sistema.

## 🛠️ Tecnologías

*   **Orquestación:** n8n
*   **Base de Datos:** Supabase (PostgreSQL)
*   **Vector DB:** Qdrant
*   **LLM:** OpenAI (GPT-4o)
*   **Canal:** Telegram

---
*Desarrollado para IT University México*
