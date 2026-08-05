import fs from "node:fs";
import path from "node:path";

const root = process.cwd();
const required = [
  ".tenki/template.json",
  "template/setup-build.sh",
  "template/configure-runtime.sh",
  "template/validate-build.sh",
  "docs/session-quickstart.md",
  "docs/local-docker.md",
  "scripts/local-tenki.mjs",
  "scripts/docker-build-local.sh",
  "scripts/docker-run-check.sh",
];

for (const rel of required) {
  const abs = path.join(root, rel);
  if (!fs.existsSync(abs)) {
    throw new Error(`Missing required file: ${rel}`);
  }
}

const spec = JSON.parse(fs.readFileSync(path.join(root, ".tenki/template.json"), "utf8"));

if (spec.specVersion !== "tenki.template.v1") {
  throw new Error("Unexpected template specVersion");
}

if (spec.base?.image !== "sandbox") {
  throw new Error("Template should start from Tenki sandbox base image");
}

if (!spec.context?.source?.git?.repo || !spec.context?.source?.git?.ref) {
  throw new Error("Template must use a Git repo and ref");
}

if (!Array.isArray(spec.steps) || spec.steps.length < 1) {
  throw new Error("Template must define build steps");
}

console.log("OK template structure");
