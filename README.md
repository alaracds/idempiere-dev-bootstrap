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
bin/inicializar ../mi-plugin ITSD-123 id12_itsd_123 /ruta/idempiere SYSTEM \
  mi.bundle/META-INF/2Pack_1.0.0.zip \
  mi.bundle/META-INF/2Pack_1.0.1.zip
```

`SYSTEM` es el valor de búsqueda del cliente en iDempiere. Usa el valor del cliente al que corresponda cada ejecución. Las rutas relativas de los ZIP se resuelven desde el clon del plugin. El orden de los argumentos determina el orden de instalación.

Por defecto el script conecta a `localhost:5432` y usa `postgres` como base de mantenimiento. Puedes fijar `PGHOST`, `PGPORT` y `PGMAINTENANCE_DB`.

El script sincroniza `master` por avance rápido, crea la rama del ticket, crea una base desde `template0`, restaura el SQL y ejecuta el cargador oficial por cada 2Pack. Si falla la restauración o la instalación, conserva la rama y la base para diagnóstico. Para volver a ejecutar el flujo completo, usa una rama y base nuevas.

La auditoría de traducciones corresponde a la segunda etapa del flujo.

## Entorno de ticket con Docker

Usa Docker Engine y Docker Compose v2. Desde la rama del inicializador para iDempiere 12, ejecuta:

```bash
git switch release-12
bin/inicializar-docker ../plugins/com.cdsoftware.finreport ITSD-123 18443
```

El primer argumento es la raíz del repositorio del plugin. También puedes usar su nombre si está en `../plugins`. El puerto predeterminado es `8443` y el cuarto argumento permite indicar el valor de cliente, que por defecto es `SYSTEM`.

El inicializador lee `Require-Bundle` del commit que va a probar y carga primero los 2Packs de los bundles obligatorios externos, incluidas sus dependencias transitivas. Busca los módulos por `Bundle-SymbolicName` en los repositorios junto al plugin principal, incluso si el repositorio tiene otro nombre o varios módulos. Puedes indicar otra ruta como plugin previo. El inicializador identifica los bundles incluidos en la imagen de iDempiere y carga los 2Packs de los módulos externos requeridos. Por defecto también instala los JAR externos en OSGi. Si PackIn detecta una dependencia ausente, el inicializador muestra el error, sale con un código distinto de cero y detiene el arranque de iDempiere. Para probar una composición elegida de antemano, puedes indicar plugins previos después del cliente. Para cada dependencia se usa la rama de release exacta de la plantilla.

Por defecto el script intenta actualizar las referencias de `origin`. Si falla la sincronización de un repositorio, pregunta si quieres continuar con sus ramas locales. Enter cancela. Para una ejecución sin terminal, elige `--local` si quieres omitir el remoto. Comprueba que exista la rama con la versión exacta de la plantilla, por ejemplo `12.0.0`, que esté incorporada en `master` y que el `Bundle-Version` de ambos commits coincida. Crea la rama del ticket desde el commit de `master` en un worktree aparte. Los cambios sin commit del clon original quedan fuera de la prueba. Usa `--sync` para exigir que la sincronización tenga éxito o `--local` para usar directamente las ramas locales. En ambos casos se valida la compatibilidad de versión antes de arrancar Docker.

PostgreSQL importa la plantilla SQL en un volumen propio. La imagen oficial configura iDempiere y ejecuta PackIn para los ZIP versionados en `META-INF` antes de iniciar la aplicación. Si hay varios, se cargan en orden de versión. Durante el arranque se muestran en directo los logs de PostgreSQL y de iDempiere, incluida la salida de PackIn. Si PackIn falla, el comando informa el error y conserva el entorno y los logs. El entorno prepara los metadatos del plugin. Para probar las funciones Java, inicia el entorno con los bundles compilados.

Abre la URL que imprime el script al quedar disponible iDempiere. Desde el directorio del entorno puedes consultar `docker compose logs`, detenerlo con `docker compose stop` y levantarlo de nuevo con `docker compose up -d`. La base vive en Docker y la interfaz HTTPS solo se publica en el equipo local.

[Imagen oficial de iDempiere](https://github.com/idempiere/idempiere-docker)

### Instalar el plugin Java

El inicializador usa el JAR compatible más reciente por fecha de modificación en `target` de cada módulo, incluido el plugin principal. Puedes indicar un directorio de artefactos con `--bundles` o usar `--packs-only` para validar únicamente el diccionario. Si el JAR contiene 2Packs, estos deben coincidir con los de la revisión seleccionada. Tras aplicar los paquetes, el inicializador instala los JAR y verifica su estado en Equinox.

Para levantar Docker desde la rama activa del clon:

```bash
bin/inicializar-docker --current --local ../plugins/com.cdsoftware.credentialmanager master 18481
```

`--current` toma el commit local de la rama indicada. Conserva el clon y la rama al destruir el entorno. Los cambios de código pueden probarse mediante el JAR compilado, siempre que sus 2Packs coincidan con los del commit seleccionado.

### Consultar o detener un entorno

Desde la raíz del inicializador, indica el plugin y la rama del ticket.

```bash
bin/inicializar-docker --status ../plugins/com.cdsoftware.finreport ITSD-123
bin/inicializar-docker --stop ../plugins/com.cdsoftware.finreport ITSD-123
```

`--status` muestra los contenedores activos y detenidos. `--stop` detiene los servicios y conserva el volumen de PostgreSQL.

### Destruir un entorno

El comando muestra qué se eliminará y pide confirmación en la terminal. Escribe `s` para continuar. Pulsa Enter para cancelar. Usa `--confirm` para autorizar la destrucción en una ejecución sin interacción.

```bash
bin/inicializar-docker --destroy ../plugins/com.cdsoftware.finreport ITSD-123
bin/inicializar-docker --destroy ../plugins/com.cdsoftware.finreport ITSD-123 --confirm
```

La destrucción elimina los contenedores, la red, el volumen PostgreSQL y el directorio del entorno. Comprueba que Docker no registre recursos restantes del proyecto. Conserva las imágenes compartidas. Para un entorno creado con una rama de prueba, también elimina esa rama si Git puede hacerlo de forma segura. Usa `--keep-branch` para conservarla. Las ramas utilizadas con `--current` siempre se conservan.

Si el worktree de prueba contiene cambios o archivos locales, el comando se detiene. Para ramas con commits pendientes, usa `--keep-branch` para retirar Docker y conservar el trabajo. La opción `--delete-branch` sigue disponible para ramas de entornos ya retirados.
