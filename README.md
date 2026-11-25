# TaskFlow

Aplicación desarrollada en Flutter para gestionar tareas y practicar estados de red, navegación y validación de formularios.

## Estados de la lista de tareas

TaskFlow distingue cuatro situaciones al consultar la API:

- **Carga:** al iniciar la app o al pulsar Actualizar se muestra un indicador circular mientras la petición está pendiente. Para verlo, en Chrome (F12 → Network) elige "Slow 4G" y recarga.
- **Éxito:** con internet y `userId = 2`, se muestran las tareas del usuario 2 y cada una abre su detalle.
- **Vacío:** se provoca cambiando temporalmente `userId` a `9999` en `TaskApiService` y reiniciando la app. La API responde HTTP 200 con una lista vacía y aparece "Todavía no hay tareas para mostrar." con el botón Actualizar. Después se restauró `userId = 2`.
- **Error:** se provoca poniendo la red en "Offline" (F12 → Network) y pulsando el icono de refrescar. Aparece "No se pudieron cargar las tareas." con el botón Reintentar.
- **Reintentar:** al volver a "No throttling" y pulsar Reintentar, la lista se recupera sin reiniciar la app.

Vacío y error son distintos: una lista vacía es una respuesta válida del servidor; un error significa que no se pudo obtener la información.

## Formulario de tareas (`/new`)

Desde la vista principal se puede abrir la pantalla **Nueva tarea** mediante el botón **+ Nueva tarea**, navegando a la ruta `/new`.

### Validaciones y comportamiento
- **Título obligatorio:** si el campo está vacío, bloquea el envío y pide escribir un título antes de guardar.
- **Longitud mínima:** si tiene menos de 3 caracteres, solicita ingresar al menos 3 caracteres.
- **Estado válido:** cuando cumple con las reglas del título, muestra la confirmación con el título ingresado.
- **Fecha límite opcional:** permite seleccionar una fecha mediante `showDatePicker` o dejarla sin asignar sin impedir guardar.

En esta etapa el formulario solo valida y prepara el borrador en la app; **todavía no envía ni guarda las tareas en la API**.