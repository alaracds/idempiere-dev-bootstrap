# Inicialización de entornos iDempiere

Prepara una rama para un ticket y una base PostgreSQL de desarrollo con los 2Packs indicados.

| Rama | Contenido |
|---|---|
| `main` | Script común |
| `release-12` | Script y semilla SQL de iDempiere 12 |
| `release-13` | Script y semilla SQL de iDempiere 13 |

## Requisitos

- Bash, Git, `psql`, `createdb` y `unzip`.
- PostgreSQL local con el rol `adempiere` habilitado para crear bases y la extensión `uuid-ossp` disponible. Configura la autenticación mediante `.pgpass` u otro mecanismo de PostgreSQL.
- Una distribución iDempiere de la misma versión que la rama seleccionada, configurada para la base nueva del ticket. Usa una distribución de desarrollo dedicada a este flujo. El script comprueba host, puerto, usuario y base en `idempiereEnv.properties`.
- Un clon limpio del plugin, con `master` local y acceso a `origin/master`.

## Uso

Selecciona la rama de la versión y ejecuta el script.

```bash
git switch release-12
bin/inicializar ../mi-plugin ITSD-123 id12_itsd_123 /ruta/idempiere System \
  mi.bundle/META-INF/2Pack_1.0.0.zip \
  mi.bundle/META-INF/2Pack_1.0.1.zip
```

`System` es el valor de búsqueda del cliente en iDempiere. Usa el valor del cliente al que corresponda cada ejecución. Las rutas relativas de los ZIP se resuelven desde el clon del plugin. El orden de los argumentos determina el orden de instalación.

Por defecto el script conecta a `localhost:5432` y usa `postgres` como base de mantenimiento. Puedes fijar `PGHOST`, `PGPORT` y `PGMAINTENANCE_DB`.

El script sincroniza `master` por avance rápido, crea la rama del ticket, crea una base desde `template0`, restaura el SQL y ejecuta el cargador oficial por cada 2Pack. Si falla la restauración o la instalación, conserva la rama y la base para diagnóstico. Para volver a ejecutar el flujo completo, usa una rama y base nuevas.

La auditoría de traducciones corresponde a la segunda etapa del flujo.
