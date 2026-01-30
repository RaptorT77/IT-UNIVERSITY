const fs = require('fs');

const file = 'IT-UNIVERSITY_Main_Orchestrator_v3.7_STABLE_CONTEXT.json';
let content = fs.readFileSync(file, 'utf8');

// Regex for the specific long JWTs (starting with eyJ)
// We replace them with 'REPLACE_WITH_SUPABASE_KEY'
const sanitized = content.replace(/eyJ[a-zA-Z0-9_\-\.]+/g, 'REPLACE_WITH_SUPABASE_KEY');

fs.writeFileSync(file, sanitized);
console.log('Sanitized ' + file);
