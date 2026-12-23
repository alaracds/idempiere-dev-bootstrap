# iDempiere Dev Bootstrap

Prepara entornos desechables para instalar y probar plugins de iDempiere. El flujo Docker restaura una base PostgreSQL, resuelve dependencias, aplica 2Packs e instala los bundles OSGi. El flujo local aplica 2Packs sobre una base PostgreSQL nueva y una distribución iDempiere configurada.

| Rama | Entorno | Versión esperada del plugin |
|---|---|---|
| [release-12](https://github.com/alaracds/idempiere-dev-bootstrap/tree/release-12) | iDempiere 12 y semilla SQL de la versión 12 | `12.0.0` |
| [release-13](https://github.com/alaracds/idempiere-dev-bootstrap/tree/release-13) | iDempiere 13 y semilla SQL de la versión 13 | `13.0.0` |

`main` contiene los scripts comunes. Elige una rama `release-*` para obtener la semilla, los requisitos y los ejemplos compatibles con tu versión.
