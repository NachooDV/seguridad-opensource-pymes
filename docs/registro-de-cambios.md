# Registro de cambios del laboratorio

Usa este archivo para documentar cada ajuste aplicado durante las fases 3 a 7. Copia el bloque de ejemplo y completa los datos reales.

## Plantilla

```markdown
## AAAA-MM-DD - host - Título breve del cambio

- Motivo:
- Comando o configuración aplicada:
- Resultado:
- Evidencia:
- Riesgo o efecto secundario:
```

## Ejemplo

```markdown
## 2026-12-20 - srv1 - Eliminación de Samba

- Motivo: puertos 139 y 445 abiertos sin necesidad (hallazgo de Nmap).
- Comando: sudo apt purge -y samba samba-common
- Resultado: puertos cerrados; hardening index de 58 a 61.
- Evidencia: evidencias/03-nmap-despues.txt
- Riesgo o efecto secundario: se pierde el servicio de archivos Samba; en el laboratorio no era necesario.
```

## Registro

<!-- Agrega aquí tus entradas -->
