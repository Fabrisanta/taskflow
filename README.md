# TaskFlow

Aplicación desarrollada en Flutter para gestionar tareas y practicar estados de red, navegación y validación de formularios.

## Estados de la lista de tareas

TaskFlow distingue cuatro situaciones al consultar la API:

- **Carga:** al iniciar la app o al pulsar Actualizar se muestra un indicador circular mientras la petición está pendiente. Para verlo, en Chrome (F12 → Network) elige "Slow 4G" y recarga.
- **Éxito:** con internet y `userId = 2`, se muestran las tareas del usuario 2 y cada una abre su detalle.
- **Vacío:** se provoca cambiando temporalmente `userId` a `9999` en `TaskApiService` y reiniciando la app. La API responde HTTP 200 con una lista vacía y aparece "Todavía no hay tareas para mostrar." con el botón Actualizar. Después se restauró `userId = 2`.
- **Error:** se provoca apagando la conexión y pulsando el icono de refrescar. Aparece el mensaje del error con el botón Reintentar (ver la sección "Manejo de errores").
- **Reintentar:** al recuperar la conexión y pulsar Reintentar, la lista se recupera sin reiniciar la app.

Vacío y error son distintos: una lista vacía es una respuesta válida del servidor; un error significa que no se pudo obtener la información.

## Formulario de tareas (`/new`)

Desde la vista principal se puede abrir la pantalla **Nueva tarea** mediante el botón **+ Nueva tarea**, navegando a la ruta `/new`.

### Validaciones y comportamiento
- **Título obligatorio:** si el campo está vacío, bloquea el envío y pide escribir un título antes de guardar.
- **Longitud mínima:** si tiene menos de 3 caracteres, solicita ingresar al menos 3 caracteres.
- **Estado válido:** cuando cumple con las reglas del título, el formulario devuelve el borrador a la lista.
- **Fecha límite opcional:** permite seleccionar una fecha mediante `showDatePicker` o dejarla sin asignar sin impedir guardar.

Las operaciones de crear, editar y eliminar se envían a JSONPlaceholder, una API de práctica que simula los cambios pero no los guarda de forma permanente.

## Manejo de errores

TaskFlow traduce los errores de Dio a mensajes comprensibles mediante `TaskFailure`, definida en `lib/core/task_failure.dart`. La traducción se hace en `RemoteTaskRepository` y el ViewModel muestra el mensaje con el botón Reintentar.

- **Espera agotada:** "El servidor tardó demasiado." (límite de 10 segundos).
- **Sin conexión:** "Revisa tu conexión a internet."
- **Respuesta HTTP de error:** "La API respondió con HTTP 404." (con el código recibido).
- **Datos inesperados:** "La API devolvió datos inesperados."

Cómo se provocó cada caso:

- Apagando el Wi-Fi y pulsando el icono de actualizar, lo que produjo el error de espera agotada.
- Cambiando temporalmente la ruta `/todos` por `/ruta-inexistente` en `getTasks`, lo que produjo el error HTTP 404. Después se restauró la ruta.

Al volver a encender el Wi-Fi y pulsar Reintentar, la lista se recupera sin reiniciar la app.

Para evitar envíos repetidos, el ViewModel usa la bandera `isSaving` en crear, editar y eliminar: si ya hay un guardado en curso, ignora el segundo toque.

## Preferencias de usuario

TaskFlow guarda el nombre del usuario con `shared_preferences`, mediante la clase `UserPreferences` (`lib/core/user_preferences.dart`), y lo muestra en la pantalla de Configuración (`/settings`), a la que se llega con el icono de engranaje de la lista.

- Si todavía no hay nada guardado, el nombre inicial es "Estudiante".
- Al pulsar Guardar, el nombre se guarda con la clave `user_name` y aparece el aviso "Nombre guardado".
- Al cerrar y volver a abrir la app, la pantalla de Configuración muestra el nombre guardado.

Es una **preferencia local del dispositivo**, no una sesión autenticada: no hay inicio de sesión ni cuenta de usuario, y no se guardan contraseñas ni tokens.