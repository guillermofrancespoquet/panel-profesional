# SQL de Supabase

Todos se ejecutan a mano en Supabase → SQL Editor → New query → Run. Son seguros de repetir **salvo lo indicado** (ver «Ojo»).

## Orden de ejecución en una base nueva

1. `supabase_antropometria.sql`
2. `supabase_sudoracion.sql` y `supabase_plan_competicion.sql`
3. `supabase_seguridad_1_tokens.sql`
4. `supabase_seguridad_2_cerrar.sql` (solo cuando se cumplan las condiciones de su cabecera; **va antes del siguiente**: si `supabase_clientes_acceso.sql` ya está ejecutado, se niega a ejecutarse, porque dejaría las tablas abiertas a los clientes)
5. `supabase_clientes_acceso.sql` (cambiar antes `TU_CORREO@EJEMPLO.COM` por el correo del profesional)
6. Cadena de `cliente_mi_ficha`, **en este orden**: `supabase_formularios.sql` → `supabase_revision_hora.sql` → `supabase_seguimiento.sql` → `supabase_nota_cliente.sql`
7. El resto, en cualquier orden, respetando los requisitos:
   - `supabase_plan_compartir.sql` (necesita `supabase_plan_competicion.sql`)
   - `supabase_sudoracion_compartir.sql` (necesita `supabase_sudoracion.sql`)
   - `supabase_bioimpedancia.sql`
   - `supabase_registro_cliente.sql`
   - `supabase_diario_comidas.sql` (necesita `supabase_registro_cliente.sql`)
   - `supabase_suplementacion.sql`
   - `supabase_citas_hecha.sql`
   - `supabase_menu_semanal.sql` (menú semanal: catálogo de alimentos, menús, publicar)
   - `supabase_biblioteca_platos.sql` (ya opcional desde nov 2026: la lista de comidas es `comidas_banco`; esta tabla solo sirve para pasar los platos antiguos con «Pasarlos a mis comidas»)
   - `supabase_banco_recetas.sql` (plan nutricional: banco compartido de recetas y comidas guardadas; requiere solo `supabase_clientes_acceso.sql`)
   - `supabase_objetivos.sql` (objetivos del cliente con seguimiento, opcional, y peso reciente para reajustar las kcal del plan; requiere `supabase_clientes_acceso.sql`, `supabase_seguimiento.sql`, `supabase_bioimpedancia.sql` y `supabase_registro_cliente.sql`)
   - `supabase_analiticas.sql` (analíticas de laboratorio por deportista, solo para el profesional; requiere solo `supabase_clientes_acceso.sql`; sin él la ficha avisa de que falta)
   - `supabase_objetivos_2.sql` (hasta **dos** objetivos activos por cliente y objetivo por Σ de 6 pliegues; **después** de `supabase_objetivos.sql`; sin él todo sigue igual con un solo objetivo)
   - `supabase_notificaciones.sql` (avisos al móvil del cliente: seguimiento semanal; requiere `supabase_seguimiento.sql`; **además hay que crear la Edge Function y programarla**, ver «Avisos al móvil» más abajo)
   - `supabase_plan_pendiente.sql` (recordatorio «Plan por preparar» tras una consulta; una columna, opcional)
   - `supabase_sin_revision.sql` (marca «Sin revisión prevista» para que la Cartera no pida fecha; una columna, opcional)
   - `supabase_archivar_clientes.sql` (columna `archivado_en`: archivar clientes sin borrar nada; salen de las listas y de la Cartera y se recuperan cuando quieras)
   - `supabase_analiticas_compartir.sql` (analíticas visibles para el cliente con un mensaje opcional: columnas `analiticas.visible_cliente` y `nota_cliente` y `cliente_mis_analiticas()`; requiere `supabase_analiticas.sql`; nunca da las notas privadas ni el archivo)
   - `supabase_ficha_inicial.sql` (ficha inicial propia, sustituye a los dos Google Forms; requiere `supabase_formularios.sql` y `supabase_clientes_acceso.sql`; aditivo: una tabla y dos funciones, sin tocar `cliente_mi_ficha`)
   - `supabase_avisos_profesional.sql` (Novedades del dashboard y avisos genéricos al móvil del profesional: tablas `avisos_profesional` y `push_profesional`, disparadores en seguimientos, pesos, comidas, fotos, ficha inicial y consentimientos; requiere `supabase_proteccion_datos.sql`; **además hay que desplegar la Edge Function `avisos-profesional` y programar `pg_cron`**, ver «Avisos de novedades» más abajo)
   - `supabase_reacciones_comidas.sql` (el cliente marca comidas del plan: «me gusta / no me gusta / no puedo»; tabla `reacciones_comidas`, `cliente_reaccionar_comida` y `cliente_mis_reacciones`; **antes** que `supabase_avisos_profesional.sql` si se quiere el aviso de «no me gusta» —el disparador de reacciones se crea en este archivo—; opcional)
   - `supabase_seguimiento_extra.sql` (pregunta propia opcional de 0 a 10 en el seguimiento semanal de un cliente: columna `clientes_deportivos.seguimiento_extra`, tabla `seguimientos_extra`, `cliente_mi_pregunta` y `cliente_guardar_extra`; sin pregunta escrita el cliente no ve nada nuevo; opcional)
   - `supabase_calendario_google.sql` (columna `citas.google_event_id` para el Calendario de Google; opcional, va con la Edge Function `calendario-google`, ver «Calendario de Google» más abajo)
8. `supabase_seguridad_3_endurecer.sql`, **el último** (endurecimiento tras la revisión de seguridad del 26 oct 2026: rutas de archivos, límites, direcciones de avisos, privilegios; sustituye tres funciones por su versión endurecida, que ya llevan también sus archivos originales). Después, `supabase_diagnostico_seguridad.sql` (solo lectura): todo debe salir «OK».
9. `supabase_proteccion_datos.sql` (protección de datos: consentimientos, baja del cliente y registro de eliminaciones; **después del paso 8**, no cambia sus funciones; ver «Protección de datos» más abajo)

## Ojo

- Cada archivo de la cadena del punto 6 **sustituye** a la función `cliente_mi_ficha` del anterior. Volver a ejecutar uno anterior después de uno posterior deshace los campos que añadió el posterior (por ejemplo, ejecutar `supabase_formularios.sql` tras `supabase_nota_cliente.sql` quitaría la nota). Si hay que repetir uno, ejecutar otra vez los siguientes en orden.
- En la base real de producción ya están ejecutados todos, salvo los que se vayan añadiendo (se avisa en cada PR).

## No es SQL

- `supabase_funcion_invitar_cliente.ts` es la Edge Function `invitar-cliente`: se pega en Supabase → Edge Functions → Via Editor.
- `supabase_funcion_eliminar_cuenta_cliente.ts` es la Edge Function `eliminar-cuenta-cliente` (ver «Protección de datos» más abajo).
- `supabase_funcion_calendario_google.ts` es la Edge Function `calendario-google` (ver «Calendario de Google» más abajo).

## Avisos al móvil (notificaciones del seguimiento semanal)

Pasos, una sola vez y en este orden (hasta el paso 5 el cliente no ve nada nuevo):

1. Ejecutar `supabase_notificaciones.sql`.
2. **Generar las claves VAPID** (las crea tu navegador; la privada no sale de ahí). En cualquier pestaña, consola de desarrollador, pega esto:
   ```js
   (async()=>{const k=await crypto.subtle.generateKey({name:'ECDSA',namedCurve:'P-256'},true,['sign','verify']);
   const b=a=>btoa(String.fromCharCode(...new Uint8Array(a))).replace(/\+/g,'-').replace(/\//g,'_').replace(/=+$/,'');
   console.log('PUBLICA:',b(await crypto.subtle.exportKey('raw',k.publicKey)));
   console.log('PRIVADA_JWK:',JSON.stringify(await crypto.subtle.exportKey('jwk',k.privateKey)));})()
   ```
   La **pública** se pega en la constante `VAPID_PUBLICA` de `cliente.html` (no es secreta). La **privada** (JWK) solo va a los secretos de Supabase; no la pegues en chats ni en el repo.
3. Supabase → Edge Functions → nueva función `avisos-seguimiento` → «Via Editor» → pegar `supabase_funcion_avisos_seguimiento.ts` → **desactivar «Verify JWT»** → Deploy.
4. Edge Functions → Secrets: `AVISOS_SECRET` (una clave larga cualquiera), `VAPID_PRIVADA_JWK` (el JSON de la privada), `VAPID_PUBLICA` (la pública) y `VAPID_CONTACTO` (`mailto:tu@correo`).
5. Database → Extensions: activar `pg_cron` y `pg_net`; después ejecutar en el SQL Editor el bloque «PROGRAMACIÓN» del final de `supabase_notificaciones.sql` (con tu `AVISOS_SECRET`).
6. Prueba: con un cliente de pruebas con el seguimiento activo y el aviso activado, llamar a la función con `?forzar=1` (salta la comprobación de lunes) y la cabecera `x-cron-secret`; debe llegar el aviso al móvil.

## Protección de datos (consentimiento, baja y eliminación de clientes)

1. Ejecuta `supabase_proteccion_datos.sql` (después de `supabase_seguridad_3_endurecer.sql`). Es seguro repetirlo. Luego ejecuta `supabase_diagnostico_seguridad.sql`: debe seguir todo «OK».
2. Instala la Edge Function `eliminar-cuenta-cliente` (Supabase → Edge Functions → «Deploy a new function» → «Via Editor» → nombre `eliminar-cuenta-cliente` → pega `supabase_funcion_eliminar_cuenta_cliente.ts` → «Deploy function», con «Verify JWT» activado; no necesita secretos). Sin ella, al eliminar a un cliente el panel te dice el correo de su cuenta para que la borres a mano en Authentication → Users.
3. En el panel → Ajustes → **Protección de datos**: rellena tu nombre o razón social, NIF, dirección y un correo de contacto, y los años de conservación (mínimo 5; art. 17 de la Ley 41/2002). **Antes de activar, revisa los dos textos con un profesional del derecho** («Ver y editar los textos»; lo que traen es un borrador). Al guardar con nombre y contacto, el consentimiento queda activado: cada cliente lo verá al entrar en su área.
4. Clientes sin acceso al área (o que firmaron en papel): en la ficha → Archivos → Datos y privacidad → «Registrar aceptación en papel».

Qué se hace con la conservación: **dar de baja** al cliente (ficha → Archivos → Datos y privacidad) fija la fecha de alta del proceso asistencial; el panel te dice hasta cuándo conservarlo. **Eliminar** antes de esa fecha es posible (escribiendo ELIMINAR y con un motivo), pero queda anotado como «antes del plazo» en el registro y en el justificante.

## Ficha inicial (sustituye al Cuestionario inicial y a la Anamnesis de Google)

1. Ejecuta `supabase_ficha_inicial.sql`. Es seguro repetirlo. Luego `supabase_diagnostico_seguridad.sql`: debe seguir todo «OK».
2. No hay nada más que instalar. En cuanto se publique el código, los clientes ven «Ficha inicial» en Formularios y los dos de Google desaparecen.
3. **Clientes que ya contestaron los de Google:** si tienen marcados los dos como hechos, la ficha les sale como «Hecho» y no se les pide de nuevo. Si solo tienen uno hecho, la ficha les queda pendiente (se les pide completa). Para evitarlo, márcalos como hechos en su ficha → Seguimiento → «Formularios del cliente».
4. Tú ves lo que contestan en la ficha del deportista → Seguimiento → **Ficha inicial** (alertas, hoja completa, imprimir en PDF, pasar sexo, fecha de nacimiento y estatura al perfil de antropometría, y **reabrirla** si el cliente tiene que corregir algo).
5. **Conexiones:** el planificador avisa si la ficha menciona alergias o alimentos que evitar (botón «Añadir a excluidos») y la hoja de la ficha permite «Usar como objetivo del cliente». Nada se aplica solo.
6. Si cambias preguntas hay que tocar tres sitios: la lista blanca de `cliente_guardar_ficha_inicial`, `FI_PASOS` en `cliente.html` y `FI_HOJA` en `panel-profesional.html`.

## Calendario de Google (citas y revisiones → tu Google Calendar)

Qué hace: cuando creas, mueves o borras una cita o revisión en el panel, aparece, se mueve o se borra sola en tu Google Calendar. Título siempre «REVISIÓN - ANA» (primer nombre, en mayúsculas), color Tomate, 60 min (sin hora: todo el día). No lleva notas, importes ni datos de salud. Va solo del panel a Google.

Cómo funciona por dentro: una **cuenta de servicio** de Google (un «usuario robot» sin buzón) a la que compartes tu calendario con permiso para editar eventos. Su clave vive solo como secreto de Supabase. No hay pantalla de permisos de Google ni caducidad de sesión.

Pasos (una sola vez, ~15 min):

1. **Google Cloud** (console.cloud.google.com), con tu cuenta de Google:
   - Crear un proyecto nuevo (por ejemplo «NutriLogos Panel»).
   - «APIs y servicios» → «Biblioteca» → buscar **Google Calendar API** → «Habilitar».
   - «APIs y servicios» → «Credenciales» → «Crear credenciales» → «Cuenta de servicio» → ponle nombre (por ejemplo `panel-calendario`) → crear (no hace falta darle ningún rol).
   - Abre la cuenta de servicio creada → pestaña «Claves» → «Agregar clave» → «Crear clave nueva» → **JSON**. Se descarga un archivo: **guárdalo en un sitio privado y no lo compartas ni lo subas a ningún sitio** (da acceso a editar ese calendario).
   - Apunta el correo de la cuenta de servicio (acaba en `…iam.gserviceaccount.com`).
2. **Google Calendar** (calendar.google.com, en ordenador): junto a tu calendario → ⋮ → «Configuración y uso compartido» → «Compartir con determinadas personas o grupos» → «Añadir personas» → pega el correo de la cuenta de servicio → permiso **«Hacer cambios en eventos»** → Enviar. Más abajo, en «Integrar el calendario», copia el **ID del calendario** (para el calendario principal es tu propio correo de Google).
3. **Supabase** → Edge Functions → «Secrets» (o «Manage secrets») → crear dos:
   - `GOOGLE_SA_JSON` = el contenido **completo** del archivo JSON (ábrelo con un editor de texto, copia todo y pégalo).
   - `GOOGLE_CALENDAR_ID` = el ID del calendario del paso anterior.
4. **Supabase** → Edge Functions → «Deploy a new function» → «Via Editor» → nombre `calendario-google` → pega TODO `supabase_funcion_calendario_google.ts` → «Deploy function». Déjala con «Verify JWT» **activado**.
5. **SQL Editor** → ejecuta `supabase_calendario_google.sql` (una columna).
6. En el panel: Ajustes → «Calendario de Google» → «Probar conexión» (debe decir «Conectado con el calendario …») → «Enviar las próximas citas» para meter las que ya tienes.

Si algo falla, «Probar conexión» dice qué: calendario no compartido (paso 2), API no activada o permiso insuficiente (pasos 1 y 2), clave no válida (paso 3) o función no instalada (paso 4). Para dejar de enviar citas a Google basta con borrar el secreto `GOOGLE_SA_JSON`. Los eventos ya creados se quedan en tu calendario.

## Avisos de novedades (móvil del profesional)

Qué hace: cuando un cliente envía el seguimiento, anota un peso, sube una foto o comida, envía la ficha inicial o retira un consentimiento, aparece en la **campanita** del dashboard y, si lo activas, te llega **un aviso genérico al móvil** («Tienes novedades», sin nombres ni datos). Varias novedades seguidas son un solo aviso (espera 1 minuto sin más) y respeta las horas de silencio (22:00–8:00 por defecto).

Pasos (una vez):

1. Ejecuta `supabase_avisos_profesional.sql` (y, si los quieres, `supabase_reacciones_comidas.sql` y `supabase_seguimiento_extra.sql`).
2. Supabase → Edge Functions → nueva función `avisos-profesional` → Via Editor → pega `supabase_funcion_avisos_profesional.ts` → **desactiva «Verify JWT»** → Deploy. **No hay secretos nuevos**: usa los de `avisos-seguimiento` (`AVISOS_SECRET`, `VAPID_PRIVADA_JWK`, `VAPID_PUBLICA`, `VAPID_CONTACTO`).
3. Programa la tarea de `pg_cron` que va comentada al final de `supabase_avisos_profesional.sql` (con tu `AVISOS_SECRET`; no la escribas en chats). Solo llama a la función si hay algo que avisar.
4. En el panel: Ajustes → «Avisos de novedades» → «Activar avisos en este dispositivo» y elige de qué quieres que avise. En iPhone el panel debe estar **instalado en la pantalla de inicio** (iOS ≥ 16.4). «Probar aviso» manda uno al momento.

## Convención

Un archivo nuevo por cambio de esquema, aquí en `sql/`, con su cabecera (qué hace, qué requiere, marcha atrás) y una línea nueva en este orden.
