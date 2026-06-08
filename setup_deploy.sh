#!/usr/bin/env bash

# Exit immediately if a command exits with a non-zero status
set -e

echo "=== 1. INICIALIZACIÓN DE REPOSITORIO GIT ==="
git init
git checkout -b main

echo "=== 2. PROVISIÓN DE PROYECTO EN VERCEL ==="
vercel project add myzra-landing --non-interactive

echo "=== 3. VINCULACIÓN LOCAL DEL PROYECTO (LINK) ==="
vercel link --yes --project myzra-landing

echo "=== 4. EXTRACCIÓN DE PARÁMETROS DE DESPLIEGUE ==="
# Extracción robusta de credenciales mediante Node.js
VERCEL_TOKEN=$(node -e '
try {
  const auth = require(process.env.HOME + "/Library/Application Support/com.vercel.cli/auth.json");
  console.log(auth.token);
} catch (e) {
  console.error("No se pudo leer el token de Vercel:", e.message);
  process.exit(1);
}
')

VERCEL_ORG_ID=$(node -e '
try {
  const project = require("./.vercel/project.json");
  console.log(project.orgId);
} catch (e) {
  console.error("No se pudo leer el orgId:", e.message);
  process.exit(1);
}
')

VERCEL_PROJECT_ID=$(node -e '
try {
  const project = require("./.vercel/project.json");
  console.log(project.projectId);
} catch (e) {
  console.error("No se pudo leer el projectId:", e.message);
  process.exit(1);
}
')

echo "Vercel Token, Org ID y Project ID extraídos correctamente."

echo "=== 5. CREACIÓN DEL REPOSITORIO EN GITHUB ==="
gh repo create myzra-landing --public --source=. --remote=origin

echo "=== 6. CONFIGURACIÓN DE SECRETS EN GITHUB ==="
echo "Estableciendo VERCEL_TOKEN..."
gh secret set VERCEL_TOKEN --body "$VERCEL_TOKEN"
echo "Estableciendo VERCEL_ORG_ID..."
gh secret set VERCEL_ORG_ID --body "$VERCEL_ORG_ID"
echo "Estableciendo VERCEL_PROJECT_ID..."
gh secret set VERCEL_PROJECT_ID --body "$VERCEL_PROJECT_ID"

echo "=== 7. DESPLIEGUE INICIAL (GIT PUSH) ==="
git add .
git commit -m "feat: initial zero touch deployment"
git push -u origin main

echo "=== PROCESO COMPLETADO EXITOSAMENTE ==="
