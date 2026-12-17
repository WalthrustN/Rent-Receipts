const fs = require("fs");
const path = require("path");

const url = process.env.SUPABASE_URL || "";
const anonKey = process.env.SUPABASE_ANON_KEY || "";
const body =
  "window.RENT_RECEIPTS_SUPABASE = " +
  JSON.stringify({ url: url, anonKey: anonKey }, null, 2) +
  ";\n";

fs.writeFileSync(path.join(__dirname, "..", "www", "config.js"), body);

if (!url || !anonKey) {
  console.log("No SUPABASE_URL or SUPABASE_ANON_KEY. This copy keeps receipts on each device.");
} else {
  console.log("Supabase project configured for this copy.");
}
