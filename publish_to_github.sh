#!/bin/bash
# Script para publicar DevStack Tasks en GitHub
# Ejecutar después de crear el repositorio en GitHub

echo "🚀 PUBLICANDO DEVSTACK TASKS EN GITHUB"
echo "======================================"

# Solicitar URL del repositorio
echo ""
echo "📝 Ingresa la URL de tu repositorio GitHub:"
echo "Ejemplo: https://github.com/statick88/devstack_tasks.git"
read -p "URL: " REPO_URL

if [ -z "$REPO_URL" ]; then
    echo "❌ Error: URL del repositorio requerida"
    exit 1
fi

echo ""
echo "🔗 Configurando remote origin..."
git remote add origin "$REPO_URL"

echo ""
echo "📤 Subiendo código a GitHub..."
git push -u origin main

echo ""
echo "✅ ¡PUBLICACIÓN COMPLETADA!"
echo ""
echo "🎯 PRÓXIMOS PASOS:"
echo "1. Ve a tu repositorio en GitHub"
echo "2. Crea un Release (Releases > Create new release)"
echo "3. Tag: v1.0.0"
echo "4. Título: DevStack Tasks v1.0.0 - Initial Release 🚀"
echo "5. Descripción: Copia el contenido de RELEASE_NOTES.md"
echo "6. Adjunta: releases/app-release.apk y releases/app-release.aab"
echo ""
echo "🌟 ¡TU APLICACIÓN ESTÁ LISTA PARA EL MUNDO!"