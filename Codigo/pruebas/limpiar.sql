SELECT 'CLIENTES' AS tabla, COUNT(*) AS filas FROM CLIENTES
UNION ALL SELECT 'PROVEEDORES', COUNT(*) FROM PROVEEDORES
UNION ALL SELECT 'UBICACIONES', COUNT(*) FROM UBICACIONES
UNION ALL SELECT 'PRODUCTOS', COUNT(*) FROM PRODUCTOS
UNION ALL SELECT 'ROPA', COUNT(*) FROM ROPA
UNION ALL SELECT 'CALZADO', COUNT(*) FROM CALZADO
UNION ALL SELECT 'ACCESORIOS', COUNT(*) FROM ACCESORIOS
UNION ALL SELECT 'COMPRAS', COUNT(*) FROM COMPRAS
UNION ALL SELECT 'DETALLESDECOMPRAS', COUNT(*) FROM DETALLESDECOMPRAS
UNION ALL SELECT 'VENTAS', COUNT(*) FROM VENTAS
UNION ALL SELECT 'DETALLESDEVENTAS', COUNT(*) FROM DETALLESDEVENTAS
UNION ALL SELECT 'FACTURAS', COUNT(*) FROM FACTURAS
UNION ALL SELECT 'FACTURASVENTA', COUNT(*) FROM FACTURASVENTA
UNION ALL SELECT 'FACTURASCOMPRA', COUNT(*) FROM FACTURASCOMPRA
ORDER BY tabla;

/*Orden de eje
\i XSeguridad.sql
\i XComponentes.sql
\i XIndicesVistas.sql
\i XDisparadores.sql
\i XTablas.sql
\i Tablas.sql
\i Dominios.sql
\i Atributos.sql
\i Primarias.sql
\i Unicas.sql
\i Foraneas.sql
\i PoblarOK.sql
\i Imagenes.sql
\i Descripciones.sql
\i Tuplas.sql
\i Acciones.sql
\i Disparadores.sql
\i Indices.sql
\i Vistas.sql
\i Componentes.sql
\i Actores.sql
\i Seguridad.sql
*/


/*para limpiar
\i XSeguridad.sql
\i XComponentes.sql
\i XIndicesVistas.sql
\i XDisparadores.sql
\i XTablas.sql
*/

--para crear y probar 
/*\i Tablas.sql              -- 0
\i Dominios.sql            -- 0
\i Atributos.sql           -- 0
\i Primarias.sql           -- 0
\i Unicas.sql              -- 0
\i Foraneas.sql            -- 0
\i Tuplas.sql              -- 0
\i Acciones.sql            -- 0
\i PoblarOK.sql            -- 0
\i Imagenes.sql            -- 0
\i Descripciones.sql       -- 0
\i PoblarNoOK.sql          -- 48
\i TuplasOk.sql            -- 0
\i TuplasNoOK.sql          -- 10
\i AccionesOk.sql          -- 3 (las pruebas de RESTRICT)
-- para saber que se limpio 
-- SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'public';
\i Disparadores.sql        -- 0
\i DisparadoresOk.sql      -- 0
\i DisparadoresNoOk.sql    -- 48
\i Indices.sql             -- 0
\i Vistas.sql              -- 0
\i IndicesVistasOK.sql     -- 0
\i Consultas.sql           -- 0


\i Componentes.sql         -- 0
\i ComponentesOK.sql       -- 0 (salen los "Prueba N OK")
\i ComponentesNoOK.sql     -- 7
\i Actores.sql             -- 0
\i Seguridad.sql           -- 0
\i SeguridadOK.sql         -- 0
\i SeguridadNoOK.sql       -- 10 (todos "permission denied")

\i HistoriaCamilo_LR.sql   -- 6
\i HistoriaAndrea_JG.sql   -- 1
*/