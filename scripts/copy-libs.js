const fs = require("fs");
const path = require("path");
const esbuild = require("esbuild");

const root = path.join(__dirname, "..");
const src = path.join(root, "node_modules", "jspdf", "dist", "jspdf.umd.min.js");
const destDir = path.join(root, "www", "lib");
const dest = path.join(destDir, "jspdf.umd.min.js");

if (!fs.existsSync(src)) {
  console.error("jspdf is not installed. Run npm install first.");
  process.exit(1);
}

fs.mkdirSync(destDir, { recursive: true });
fs.copyFileSync(src, dest);
console.log("Copied jsPDF to www/lib/jspdf.umd.min.js");

esbuild.buildSync({
  entryPoints: [path.join(__dirname, "supabase-global.js")],
  bundle: true,
  format: "iife",
  platform: "browser",
  target: ["es2020"],
  minify: true,
  legalComments: "none",
  outfile: path.join(destDir, "supabase.js"),
  define: { "process.env.NODE_ENV": '"production"' },
});
console.log("Bundled Supabase client to www/lib/supabase.js");
