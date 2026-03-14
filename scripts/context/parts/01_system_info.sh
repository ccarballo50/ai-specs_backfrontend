#!/usr/bin/env bash

echo "# CORE SAAS PLATFORM"
echo "# CORE SYSTEM CONTEXT"
echo ""

echo "Este documento describe el estado completo del CORE SAAS PLATFORM."
echo ""

echo "Este archivo es generado automáticamente mediante scripts Bash."
echo ""

echo "NO debe editarse manualmente."
echo ""

echo "---"
echo ""

echo "## REGENERACIÓN OBLIGATORIA DEL CONTEXTO"
echo ""

echo "Este documento debe regenerarse ejecutando:"
echo ""
echo "bash scripts/context/generate-core-context.sh"
echo ""

echo "Cualquier sistema IA o desarrollador debe solicitar regenerar el documento cuando ocurra alguno de los siguientes cambios:"
echo ""

echo "### Cierre de fase del proyecto"
echo "Ejemplo: FASE 8F, FASE 9, FASE 10, FASE 11"
echo ""

echo "### Cambios en la base de datos"
echo "crear tabla, modificar tabla, añadir columna, índices o constraints"
echo ""

echo "### Cambios en runtime"
echo "contenedores docker, docker-compose, Caddyfile, puertos"
echo ""

echo "### Cambios en servicios o workers"
echo "nuevo worker, scheduler, webhook o servicio"
echo ""

echo "### Cambios estructurales del repositorio"
echo "nuevas carpetas o reorganización de servicios"
echo ""

echo "Cuando ocurra alguno de estos cambios, se debe ejecutar:"
echo ""

echo "bash scripts/context/generate-core-context.sh"
echo ""

echo "---"
echo ""

echo "## SYSTEM INFORMATION"
echo ""

echo "Generated:"
date

echo ""

echo "Hostname:"
hostname

echo ""

echo "Kernel:"
uname -a

echo ""

echo "Docker version:"
docker version --format '{{.Server.Version}}' 2>/dev/null || true

echo ""

echo "---"
echo ""
