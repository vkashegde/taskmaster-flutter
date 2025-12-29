## TaskMaster

TaskMaster is a neon-themed Flutter todo app where users can create, edit, delete, and complete tasks.  
State is persisted locally on the device, and an Insights tab shows completion statistics and a simple bar chart of tasks completed per day.

### Features

- **Task management**: create, edit, delete, and mark tasks as done/undone.
- **Tabbed home**:
  - **New**: all uncompleted tasks.
  - **Done**: completed tasks.
  - **Insights**: total/done/new counters, completion rate, and a completed-per-day graph.
- **Local persistence**: tasks survive app restarts using `hydrated_bloc`.
- **Neon dark UI**: modern, neon-styled theme with reusable color/size/string constants.
- **Responsive**: on web, the main content is centered and constrained to a max width of 500px.

### Tech Stack

- **Framework**: Flutter
- **State management**: `flutter_bloc` with **Cubits**
- **Persistence**: `hydrated_bloc`
- **Immutable models**: `freezed` + `json_serializable`
- **Charts**: custom, lightweight bar chart for Insights

### Architecture Overview

The app follows a simple, layered structure:

- **Presentation layer (`lib/ui`)**
  - `task_home_page.dart`: shell screen with app bar, neon segmented TabBar, and three tabs (New, Done, Insights).
  - `widgets/`: reusable UI components like `TaskTile` and `EmptyState`.
  - `insights/insights_tab.dart`: Insights tab UI and small chart primitives.
- **State layer (`lib/cubit`)**
  - `task_cubit.dart`: `HydratedCubit<TaskState>` exposing CRUD APIs, derived lists (`newTasks`, `doneTasks`), counters, and per-day aggregation for Insights.
  - `task_state.dart`: simple value object holding the list of tasks.
- **Domain/model layer (`lib/models`)**
  - `task.dart`: Freezed `Task` model with JSON support and helper factory (`Task.create`) plus convenience getters.
- **Configuration and constants (`lib/constants`)**
  - `colors.dart`: neon palette and shared color values.
  - `strings.dart`: all user-facing strings (titles, button labels, empty-state messages, insights labels).
  - `size_constants.dart`: layout numbers (radii, paddings, heights, icon sizes) to keep spacing consistent.

### Data Flow

1. UI widgets dispatch actions via `TaskCubit` (e.g. `addTask`, `toggleDone`, `deleteTask`).
2. `TaskCubit` mutates `TaskState` immutably and persists it through `hydrated_bloc`.
3. Widgets subscribe with `BlocBuilder<TaskCubit, TaskState>` and rebuild when state changes.
4. Insights read derived values (`completedPerDay`, counts) from the Cubit to render stats and charts.

### Running the App

```bash
flutter pub get
flutter run
```

For web (with centered, max-width layout):

```bash
flutter run -d chrome
```
