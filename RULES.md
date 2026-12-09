
# Architecture Rules — App Lab Module 5

## Folder Structure

- Separate responsibilities into `models/`, `services/`, `providers/`, `widgets/`, and `screens/`.
- Do not perform HTTP requests or filtering logic inside widgets.
- Models must accurately represent the JSON structures returned by APIs.
- Services are responsible for HTTP requests and response handling.

## API and State Management

- Always validate `response.statusCode`.
- Handle network errors using `try-catch`.
- Every screen that displays remote data must handle four states: loading, success, empty, and error.
- Do not invent API fields or data structures.
- Inspect actual JSON responses before creating models.

## Code Quality

- Prefer `const` constructors whenever possible.
- Keep code organized and reusable.
- Avoid code duplication.
- Run `flutter analyze` after every change.
- Fix errors before moving on to another task.

## AI Agent Workflow

- Read these rules before modifying the project.
- Propose the architecture before generating screens.
- Work in small, specific tasks.
- Do not modify files outside the requested task without authorization.
