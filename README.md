# Update A Widget From Another Widget

A demonstration of how to update multiple iOS widgets when one widget's App Intent is triggered, without hitting WidgetKit's refresh budget limits.

![Demo](images/image.gif)

## Overview

This project demonstrates the proper implementation of interactive iOS widgets using WidgetKit and App Intents. It showcases how to synchronize updates across different widget types when a user interacts with one widget (like tapping a button or toggle).

## The Problem

When using `WidgetCenter.shared.reloadAllTimelines()` or `reloadTimelines(ofKind:)` to refresh other widgets after an App Intent executes, those reload requests are **subject to WidgetKit's refresh budget**. This causes widgets to not update reliably, especially in release builds, as the system marks these as "low-priority tasks" and skips them.

## Project Structure

### Widgets

- **TaskStatusWidget** - Small widget showing individual task progress with interactive buttons
- **TaskListWidget** - Medium widget displaying a list of tasks with toggles

### Key Components

- **TaskIntents.swift** - Contains App Intent definitions:
  - `TaskListConfigIntent` - Configuration for TaskListWidget
  - `CompleteTaskIntent` - Marks tasks as complete
  - `ProgressTaskIntent` - Increments task progress
  - `DeprogressTaskIntent` - Decrements task progress
  
- **TaskEntity** - App Entity for task representation
- **UserDefaultStore** - Shared data persistence using App Groups
