## Estados de la lista de tareas

TaskFlow distingue cuatro situaciones al consultar la API:

- **Carga:** al iniciar la app o al pulsar Actualizar se muestra un indicador circular mientras la petición está pendiente. Para verlo, en Chrome (F12 → Network) elige "Slow 4G" y recarga.
- **Éxito:** con internet y `userId = 2`, se muestran las tareas del usuario 2 y cada una abre su detalle.
- **Vacío:** se provoca cambiando temporalmente `userId` a `9999` en `TaskApiService` y reiniciando la app. La API responde HTTP 200 con una lista vacía y aparece "Todavía no hay tareas para mostrar." con el botón Actualizar. Después se restauró `userId = 2`.
- **Error:** se provoca poniendo la red en "Offline" (F12 → Network) y pulsando el icono de refrescar. Aparece "No se pudieron cargar las tareas." con el botón Reintentar.
- **Reintentar:** al volver a "No throttling" y pulsar Reintentar, la lista se recupera sin reiniciar la app.

Vacío y error son distintos: una lista vacía es una respuesta válida del servidor; un error significa que no se pudo obtener la información.