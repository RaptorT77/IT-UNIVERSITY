# Business Logic & Core Strategies

## 1. ETL Synchronization Strategy (Snapshot & Sweep)
**Workflow**: `IT-UNIVERSITY_Sync_Manager_Full_CRUD_v3.3_FIXED.json`

To ensure the Qdrant vector database exactly matches the Google Sheet without accruing "ghost" products (items deleted from Sheets but remaining in DB), we use a **Batch ID Watermarking** strategy.

### The Process
1.  **Batch ID Generation**: At the start of every run (4:00 AM), a unique `batchId` (timestamp) is generated.
2.  **Upsert with Watermark**: Every product read from Google Sheets is upserted into Qdrant. Crucially, the payload includes the current `batch_id`.
3.  **Deterministic IDs**: We generate the Qdrant Point ID by hashing the SKU (`MD5(sku + SALT)`). This ensures efficient updates: if a product already exists, it is overwritten, preventing duplicates.
4.  **Ghost Deletion**: After all valid products are processed, the "Delete Ghosts" node runs. It executes a delete-by-query operation:
    *   *Query*: `delete points where batch_id != current_batch_id`.
    *   *Result*: Any product that was NOT in the current sheet run (and thus didn't get the new batch ID) is permanently removed.

---

## 2. Sales Agent Intelligence
**Workflow**: `IT-UNIVERSITY_Main_Orchestrator_v3.7_STABLE_CONTEXT.json`

### A. Contextual Query Rewriting
Users often speak in fragments. If a user asks *"How much is it?"*, a raw vector search for "How much is it?" is useless.
*   **Solution**: The "Contextualize Query" node uses GPT-4o-mini to read the chat history and the current user message.
*   **Transformation**:
    *   *History*: "User asked about Impermex."
    *   *Current*: "What is the yield?"
    *   *Rewritten*: "Yield of Impermex waterproofing"
*   **Benefit**: This ensures the RAG search retrieves relevant manual pages even for follow-up questions.

### B. "Silent Pricing" Policy
The System Prompt enforces a strict **Consultative Selling Protocol**:
*   **Rule**: NEVER volunteer price information in the first instance.
*   **Logic**: Focus on technical fit and solution value first.
*   **Exception**: Only provide pricing if the user *explicitly* asks for it (e.g., "quote", "price", "cost").
*   **Implementation**: This logic is hardcoded in the `AI Sales Engineer` system prompt instructions.

### C. Conversational Memory
*   **Storage**: Supabase `interactions` table.
*   **Mechanism**:
    *   Every user message is logged (`interaction_type: user_message`).
    *   Every AI response is logged (`interaction_type: ai_response`).
    *   Before answering, the bot fetches the last 10-12 interactions to maintain thread continuity.
