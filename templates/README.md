# Semilla PostgreSQL

SQL extraído del archivo `Adempiere_pg.dmp` en `org.adempiere.server-feature/data/seed/Adempiere_pg.jar` del entorno local `release-12` de iDempiere.

Para restaurar en PostgreSQL 15 se retiró la declaración contradictoria del conmutador de `+(interval, numeric)` y, si estaba presente, la directiva obsoleta `default_with_oids`.

La semilla incluye `es_CO` como idioma del sistema. `es_PA` figura en el diccionario con `IsSystemLanguage = N`.
