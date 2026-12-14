# Cómo contribuir

Este es un proyecto académico abierto. Si quieres proponer una mejora, corregir un error o agregar una variante para otra organización, sigue estas pautas.

## Antes de empezar

- Revisa los issues abiertos para no duplicar trabajo.
- Para cambios importantes, abre un issue con la propuesta y el contexto.
- No incluyas contraseñas, claves, direcciones IP públicas, datos personales ni configuraciones reales de una organización.

## Flujo de trabajo

1. Haz un fork del repositorio.
2. Crea una rama descriptiva: `git checkout -b docs/mejora-pfsense`.
3. Realiza cambios pequeños y enfocados.
4. Verifica que los scripts sean válidos: `bash -n scripts/*.sh`.
5. Revisa que no haya secretos: `git diff --staged | grep -i -E "pass|clave|secret|token"`.
6. Haz commit con un mensaje claro y en español.
7. Abre un pull request explicando qué cambia y cómo se probó.

## Estilo

- Documentación en Markdown, con títulos claros y ejemplos copiables.
- Scripts en Bash con `set -euo pipefail`, comentarios y mensajes de error útiles.
- No usar `sudo` dentro de los scripts salvo que sea necesario; documentar los requisitos.
- Mantener la compatibilidad con Ubuntu Server 24.04 LTS y pfSense CE 2.8.x.
- Respetar la licencia MIT para el código y CC BY 4.0 para la documentación.

## Seguridad

No publiques vulnerabilidades explotables en un issue público. Lee [`SECURITY.md`](SECURITY.md) para el procedimiento de reporte.
