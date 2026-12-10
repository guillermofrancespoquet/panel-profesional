-- ============================================================
-- ARCHIVAR CLIENTES (sin borrar nada)
-- ============================================================
-- Columna `clientes_deportivos.archivado_en` (fecha). Un cliente archivado sale de la lista de Nutrición Deportiva, de la Cartera,
-- del dashboard y de las listas de la calculadora y del planificador, pero conserva TODO (ficha, mediciones, planes, archivos, acceso)
-- y se recupera cuando quieras. A diferencia de «Dar de baja», no toca su acceso, su revisión ni su seguimiento y no empieza
-- ningún plazo de conservación. `cliente_mi_ficha` no la incluye: el cliente no se entera.
-- Ejecutar en Supabase → SQL Editor. Es aditivo y se puede repetir sin problema.
alter table public.clientes_deportivos add column if not exists archivado_en date;
