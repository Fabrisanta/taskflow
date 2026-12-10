
# TaskFlow

TaskFlow es una aplicación desarrollada con Flutter para gestionar tareas. Su propósito es practicar el consumo de servicios web, la navegación entre pantallas, la validación de formularios y el manejo de diferentes estados de una aplicación.

## Requisitos

Para ejecutar el proyecto se necesita:

- Flutter SDK.
- Android SDK.
- Visual Studio Code o Android Studio.
- Un emulador, teléfono Android o navegador compatible.

## Instalación y ejecución

Clonar o descargar el repositorio y abrir la carpeta del proyecto.

Ejecutar los siguientes comandos desde la terminal:

```bash
flutter pub get
flutter run
```

Para ejecutar la aplicación en Chrome, seleccionar el navegador como dispositivo cuando Flutter lo solicite.

## Arquitectura

El proyecto utiliza una organización por capas para separar las responsabilidades:

- **View:** muestra las pantallas y los elementos de la interfaz.
- **ViewModel:** administra el estado y las acciones de la aplicación.
- **Repository:** se encarga de obtener y administrar los datos.
- **TaskApiService:** realiza las solicitudes HTTP al servicio externo.
- **API:** proporciona los datos de las tareas.

El flujo general es:

`View → ViewModel → Repository → TaskApiService → API`

### Organización del proyecto

La carpeta `lib` contiene los archivos principales:

- `app/`: configuración principal de la aplicación.
- `core/`: temas, preferencias y manejo de errores.
- `features/tasks/data/`: servicios y repositorios de tareas.
- `features/tasks/domain/`: modelo de datos de las tareas.
- `features/tasks/presentation/`: pantallas y ViewModel.

## Estados de la lista de tareas

La pantalla principal contempla diferentes estados:

- **Carga:** muestra que se están obteniendo las tareas.
- **Éxito:** presenta las tareas obtenidas desde la API utilizando el usuario 2.
- **Vacío:** permite comprobar una lista sin resultados utilizando el usuario 9999.
- **Error:** informa cuando ocurre un problema de conexión o consulta.
- **Reintentar:** permite realizar nuevamente la solicitud cuando ocurre un error.

## Formulario de tareas

El formulario permite crear y editar tareas desde la ruta `/new` y las pantallas correspondientes.

Las validaciones incluyen:

- El título es obligatorio.
- El título debe tener al menos 3 caracteres.
- El estado de la tarea debe ser válido.
- La fecha límite es opcional.

## Manejo de errores

La aplicación utiliza `TaskFailure`, ubicado en `lib/core/task_failure.dart`, para representar los errores que pueden ocurrir durante las solicitudes.

El repositorio remoto transforma los errores de Dio en mensajes comprensibles para el usuario.

Se contemplan situaciones como:

- Tiempo de espera agotado.
- Falta de conexión.
- Errores HTTP.
- Datos inesperados.

Cuando ocurre un error durante el guardado, la aplicación informa el resultado de la operación mediante el estado `isSaving` y los mensajes correspondientes.

## Preferencias de usuario

TaskFlow utiliza `shared_preferences` para guardar preferencias localmente.

La configuración se encuentra en:

- `lib/core/user_preferences.dart`
- `lib/core/settings_screen.dart`

El usuario puede modificar su nombre desde la pantalla de configuración. El nombre predeterminado es "Estudiante" y se guarda utilizando la clave `user_name`.

## API y limitaciones

La aplicación utiliza JSONPlaceholder como servicio externo:

**URL base:**

`https://jsonplaceholder.typicode.com`

Se utilizan operaciones HTTP para trabajar con las tareas:

- **GET:** consultar las tareas.
- **POST:** crear una tarea.
- **PATCH:** actualizar una tarea.
- **DELETE:** eliminar una tarea.

**Limitación importante:**

JSONPlaceholder es una API de prueba. Por esta razón, las operaciones de creación, edición y eliminación simulan los cambios, pero no los guardan permanentemente en el servidor. Al volver a consultar los datos, pueden aparecer los valores originales.

## Pruebas y análisis de calidad

Para comprobar el funcionamiento y la calidad del proyecto se utilizan los siguientes comandos:

```bash
dart format lib test
flutter analyze
flutter test
```

- `dart format`: organiza el formato del código.
- `flutter analyze`: identifica posibles problemas en el código.
- `flutter test`: ejecuta las pruebas automatizadas del proyecto.

## Capturas de pantalla

Se pueden incluir evidencias del funcionamiento de TaskFlow:

- Pantalla principal con la lista de tareas.
- Pantalla de detalle de una tarea.
- Formulario para crear o editar tareas.
- Manejo de errores y opción de reintentar.
- Pantalla de preferencias del usuario.
