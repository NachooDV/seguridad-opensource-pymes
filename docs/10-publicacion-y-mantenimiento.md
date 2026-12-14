# 10. Publicación y mantenimiento

## Crear el repositorio en GitHub

1. Entra a [github.com](https://github.com) y crea un repositorio llamado `seguridad-opensource-pymes`.
2. Déjalo privado mientras completas los resultados.
3. No agregues README, licencia ni `.gitignore` desde GitHub: ya están en esta carpeta.
4. Copia la URL del repositorio.

## Subir los archivos

> **Nota:** esta carpeta ya viene con un repositorio Git inicializado, la rama `main`, un commit inicial y el tag `v0.1.0`. Si la usas tal cual, salta `git init`, `git add` y `git commit` y ve directamente a `git remote add`.

Desde la carpeta `seguridad-opensource-pymes`:

```bash
git init
git add .
git status
git diff --staged | grep -i -E "pass|clave|secret|token"   # revisa que no haya secretos
git commit -m "Versión inicial de la guía"
git branch -M main
git remote add origin https://github.com/TU_USUARIO/seguridad-opensource-pymes.git
git push -u origin main
```

Si GitHub pide autenticación, usa un token personal, una llave SSH o `gh auth login`. GitHub no acepta la contraseña de la cuenta en `git push`.

## Revisar antes de publicar

- [ ] No hay contraseñas, claves ni tokens.
- [ ] No hay configuraciones XML de pfSense.
- [ ] No hay datos personales ni capturas con información sensible.
- [ ] Los scripts pasan `bash -n`.
- [ ] Los enlaces relativos funcionan.
- [ ] El README describe el estado real del proyecto.
- [ ] Las licencias están incluidas.

## Versionado

Cuando la guía esté probada de principio a fin:

```bash
git tag -a v1.0 -m "Versión 1.0 de la guía"
git push origin v1.0
```

Actualiza [`../CHANGELOG.md`](../CHANGELOG.md) con los cambios de cada versión.

## Mantenimiento

- Revisa las versiones de pfSense, Ubuntu, Zabbix, Suricata, ClamAV, restic, Fail2ban y Lynis al menos cada seis meses.
- Actualiza los comandos y capturas cuando cambie una versión.
- Revisa los issues y las solicitudes de cambio.
- No aceptes pull requests con secretos o configuraciones reales.
- Mantén el repositorio público solo cuando los datos sensibles estén fuera.

## Cómo dar crédito

Si otra organización usa esta guía, pide que cite el proyecto con el archivo [`../CITATION.cff`](../CITATION.cff) o con el crédito indicado en [`../LICENSE-docs`](../LICENSE-docs).
