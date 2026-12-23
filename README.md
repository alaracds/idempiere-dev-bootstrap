# iDempiere Dev Bootstrap para iDempiere 13

Crea un entorno de desarrollo o de prueba para plugins `13.0.0`. Docker inicia iDempiere y PostgreSQL, carga los 2Packs de los módulos seleccionados e instala sus bundles OSGi. También puedes usar PostgreSQL local para validar solo PackIn.

## Arranque rápido con Docker

Necesitas Bash, Git, Docker Engine con Compose v2 y `unzip`. Selecciona la rama del inicializador correspondiente a la versión de iDempiere.

```bash
git switch release-13
# Validar los 2Packs de la rama activa del plugin.
bin/inicializar-docker --local --current --packs-only ../mi-plugin validacion 8443

# Levantar el plugin Java con JAR ya compilados.
bin/inicializar-docker --local --current --bundles /ruta/jars ../mi-plugin desarrollo 8444
```

Usa el directorio raíz del repositorio del plugin como argumento. Tras el arranque, abre la URL HTTPS que imprime el script. Compose publica el servicio en loopback y guarda la base en un volumen del proyecto. `SYSTEM` es el cliente de PackIn predeterminado. Puedes indicar otro valor de búsqueda después del puerto.

Si el formulario de login permanece deshabilitado con una imagen 13 anterior a IDEMPIERE-7084, publica el puerto HTTPS como `8443`. Ese problema afecta el reenvío interno de eventos WebSocket cuando el puerto publicado difiere del puerto del contenedor. En ese caso, detén el entorno que ocupe `8443` antes de levantar otro en ese puerto. [Corrección en iDempiere](https://github.com/idempiere/idempiere/pull/3339)

### Arrancar iDempiere sin plugins

Usa este modo para comprobar la instalación base o reproducir un problema de la plataforma.

```bash
bin/inicializar-docker --core-only diagnostico 8443
bin/inicializar-docker --core-only --status diagnostico
bin/inicializar-docker --core-only --stop diagnostico
bin/inicializar-docker --core-only --destroy diagnostico
```

El modo usa la semilla de iDempiere 13 y PostgreSQL. Omite los repositorios de plugins, PackIn y la instalación de JAR externos.

## Elegir la revisión y el contenido del entorno

| Opción | Comportamiento |
|---|---|
| `PLUGIN RAMA_TICKET` | Crea una rama de ticket nueva y un worktree desde el `master` seleccionado. Exige que ese `master` incluya la rama `13.0.0`. |
| `--current PLUGIN [NOMBRE_ENTORNO]` | Usa el commit de la rama activa del plugin. Puedes asignar un nombre distinto al entorno para crear varios despliegues desde esa rama. |
| `--local` | Usa las ramas Git locales. Docker y Maven pueden descargar imágenes o dependencias que falten. |
| `--sync` | Exige que la sincronización con `origin` tenga éxito. En el modo automático el script ofrece usar las ramas locales si falla el remoto en una terminal interactiva. |
| `--packs-only` | Aplica los 2Packs del plugin y sus dependencias. Omite la compilación y la instalación de JAR. |
| `--bundles DIRECTORIO` | Usa los JAR suministrados desde ese directorio. Incluye un artefacto compatible por cada bundle externo requerido. |
| `--jar ARCHIVO` | Selecciona el JAR principal. Puedes combinarlo con `--bundles` para suministrar las dependencias. |

La selección de código y 2Packs se basa en los commits. Haz commit de los cambios que deban entrar en la compilación automática. Para los módulos externos el inicializador usa el release exacto de la plantilla, lee `Require-Bundle` del manifiesto y busca `Bundle-SymbolicName` en los repositorios vecinos. Puedes indicar repositorios adicionales después del cliente. Las dependencias obligatorias se procesan primero, incluidas las transitivas. Los bundles de plataforma los aporta la imagen.

## Compilar e instalar los bundles

Si omites `--packs-only`, el flujo incluye los bundles Java. Sin artefactos explícitos, el inicializador utiliza el compilador de la plataforma Tycho para preparar el plugin y sus dependencias externas. Requiere Maven 3.9 o posterior, un JDK compatible y el repositorio p2 compilado de iDempiere.

Indica las rutas explícitamente si los checkouts están separados. Ambos deben corresponder a iDempiere 13.

```bash
IDEMPIERE_REPOSITORY=/ruta/idempiere13/sources/idempiere \
IDEMPIERE_TARGET_PLATFORM_DIR=/ruta/idempiere13/utilidades/idempiere-target-platform-plugin \
bin/inicializar-docker --local --current ../mi-plugin compilacion 8443
```

La caché `.build-cache/` permite reutilizar los JAR de la misma cadena de compilación. Cuando un JAR incluye 2Packs, deben coincidir con los ZIP de la revisión seleccionada. El inicializador aplica los paquetes, registra los bundles y comprueba su estado en Equinox. Si falla PackIn, el comando muestra el paquete, su origen y el error, y conserva el entorno para diagnóstico.

## Operar y retirar un entorno Docker

Indica el mismo plugin y nombre de entorno que usaste al crearlo.

```bash
bin/inicializar-docker --status ../mi-plugin desarrollo
bin/inicializar-docker --stop ../mi-plugin desarrollo
bin/inicializar-docker --destroy ../mi-plugin desarrollo
```

- `--status` muestra los servicios activos y detenidos.
- `--stop` detiene los contenedores y conserva PostgreSQL. Para reanudar, ejecuta `docker compose up -d --wait` desde la carpeta que imprimió el inicializador. En esa carpeta, `docker compose logs --follow` muestra los logs.
- `--destroy` pide confirmación y elimina los contenedores, la red, el volumen PostgreSQL y los archivos del entorno. Conserva las imágenes compartidas. Si el inicializador creó una rama de ticket, intenta borrarla con la protección de Git. Usa `--keep-branch` si quieres conservarla. La rama de un entorno creado con `--current` se conserva automáticamente.
- `--delete-branch PLUGIN RAMA` borra una rama local de prueba cuyo entorno ya fue retirado. Los comandos de eliminación admiten `--confirm` para ejecuciones sin interacción.

## TLS de PostgreSQL en Docker

Los entornos Docker usan `sslmode=verify-full` entre iDempiere y PostgreSQL. El bootstrap genera un certificado por entorno. PostgreSQL guarda la clave privada en su propio volumen e iDempiere monta el certificado de confianza en solo lectura.

### Actualizar un entorno existente

Antes de recrear los servicios, revisa los cambios de Compose. Conserva el nombre del proyecto, su archivo `.env`, el volumen PostgreSQL y los montajes personalizados. Para un entorno con el Compose estándar:

```bash
# Desde la raíz del bootstrap de la misma versión que el entorno
bootstrap=$PWD
cd .environments/mi-plugin-desarrollo
cp -p compose.yaml compose.yaml.antes-de-tls
install -m 755 "$bootstrap/docker/postgres-tls.sh" ./postgres-tls.sh
cp "$bootstrap/docker/compose.yaml" ./compose.yaml
docker compose config --quiet
docker compose up -d --wait
```

Si el entorno tiene un Compose personalizado, incorpora los cambios TLS a ese archivo y conserva sus montajes y opciones. Evita `down --volumes` durante la actualización porque elimina la base. Para comprobar la conexión activa de iDempiere, consulta `pg_stat_ssl`:

```bash
docker compose exec -T postgres psql -X -U postgres -d postgres -c "
SELECT s.ssl, s.version, count(*)
FROM pg_stat_activity a JOIN pg_stat_ssl s USING (pid)
WHERE a.application_name = 'iDempiere'
GROUP BY s.ssl, s.version"
```

## Aplicar 2Packs en PostgreSQL local

Necesitas una distribución iDempiere 13 configurada y PostgreSQL local con `uuid-ossp` y un rol `adempiere` que pueda crear bases. Configura la autenticación con el mecanismo habitual de PostgreSQL y verifica que `idempiereEnv.properties` indique la nueva base, el host, el puerto y el usuario correctos.

```bash
bin/inicializar ../mi-plugin ITSD-123 id_prueba /ruta/idempiere SYSTEM \
  mi.bundle/META-INF/2Pack_1.0.0.zip
```

El script sincroniza `master` por avance rápido, crea la rama local, restaura la semilla y aplica los ZIP en el orden indicado. Resuelve rutas relativas desde el repositorio del plugin. Puedes configurar `PGHOST`, `PGPORT` y `PGMAINTENANCE_DB`. Usa una base nueva por ejecución.

[Semilla PostgreSQL](templates/README.md) · [Código del inicializador Docker](bin/inicializar-docker)
