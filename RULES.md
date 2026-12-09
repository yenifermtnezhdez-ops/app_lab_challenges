
# Reglas de Arquitectura — App Lab Módulo 5



# Estructura de Carpetas



- Separar cada funcionalidad en: models/, services/, providers/, widgets/ y screens/.

- Prohibido ejecutar peticiones HTTP o lógica de filtrado dentro de los widgets.

- Los modelos deben representar fielmente la estructura JSON de las APIs.

- Los servicios serán responsables de las peticiones HTTP y del manejo de respuestas.



# Manejo de APIs y Estados



- Validar siempre response.statusCode.

- Capturar errores de red con try-catch.

- Toda pantalla con datos remotos debe cubrir cuatro estados: loading, success, empty y error.

- No inventar campos ni estructuras de las APIs.

- Consultar respuestas JSON reales antes de generar modelos.



# Calidad



- Priorizar constructores const cuando sea posible.

- Mantener el código organizado y reutilizable.

- Evitar duplicación de código.

- Ejecutar flutter analyze tras cada cambio.

- Corregir los errores antes de continuar con otra tarea.



# Flujo de trabajo con Agentes de IA



- Leer estas reglas antes de modificar el proyecto.

- Proponer primero la arquitectura antes de generar pantallas.

- Trabajar con tareas pequeñas y específicas.

- No modificar archivos ajenos a la tarea solicitada sin autorización.



