/// Copyright (c) 2023 Kodeco Inc.
///
/// Permission is hereby granted, free of charge, to any person obtaining a copy
/// of this software and associated documentation files (the "Software"), to deal
/// in the Software without restriction, including without limitation the rights
/// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
/// copies of the Software, and to permit persons to whom the Software is
/// furnished to do so, subject to the following conditions:
///
/// The above copyright notice and this permission notice shall be included in
/// all copies or substantial portions of the Software.
///
/// Notwithstanding the foregoing, you may not use, copy, modify, merge, publish,
/// distribute, sublicense, create a derivative work, and/or sell copies of the
/// Software in any work that is designed, intended, or marketed for pedagogical or
/// instructional purposes related to programming, coding, application development,
/// or information technology.  Permission for such use, copying, modification,
/// merger, publication, distribution, sublicensing, creation of derivative works,
/// or sale is expressly withheld.
///
/// This project and source code may use libraries or frameworks that are
/// released under various Open-Source licenses. Use of those libraries and
/// frameworks are governed by their own individual licenses.
///
/// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
/// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
/// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
/// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
/// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
/// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
/// THE SOFTWARE.

import WidgetKit
import AppIntents
import OSLog

let logger = Logger(subsystem: "Trask-Widget", category: "TaskIntent")

/// Simple configuration intent for TaskListWidget
struct TaskListConfigIntent: WidgetConfigurationIntent {
  static var title: LocalizedStringResource = "Task List"
  static var description = IntentDescription("Shows your task list.")
}

/// checkdone a task (progress)
struct CompleteTaskIntent: WidgetConfigurationIntent {
  static var title: LocalizedStringResource = "Complete a Task"
  static var description = IntentDescription("Select the task to complete.")

  init() {}

  init(taskEntity: TaskEntity) {
    self.taskEntity = taskEntity
  }

  @Parameter(title: "Task")
  var taskEntity: TaskEntity

  func perform() async throws -> some IntentResult {
    logger.debug("CompleteTaskIntent perform() called for task: \(self.taskEntity.task.name)")
    UserDefaultStore().completeTask(taskEntity.task)
    WidgetCenter.shared.reloadAllTimelines()
    return .result()
  }
}


/// Progress a task (progress + 1)
struct ProgressTaskIntent: WidgetConfigurationIntent {
  static var title: LocalizedStringResource = "Progress Task"
  static var description = IntentDescription("Select the task to progress.")

  init() {}

  init(taskEntity: TaskEntity) {
    self.taskEntity = taskEntity
  }

  @Parameter(title: "Task")
  var taskEntity: TaskEntity

  func perform() async throws -> some IntentResult {
    logger.debug("ProgressTaskIntent perform() called for task: \(self.taskEntity.task.name)")
    UserDefaultStore().stepTask(taskEntity.task)
    WidgetCenter.shared.reloadAllTimelines()
    return .result()
  }
}

///  Deprogress a task(progress - 1)
struct DeprogressTaskIntent: WidgetConfigurationIntent {
  static var title: LocalizedStringResource = "Deprogress Task"
  static var description = IntentDescription("Select the task to deprogress.")

  init() {}

  init(taskEntity: TaskEntity) {
    self.taskEntity = taskEntity
  }

  @Parameter(title: "Task")
  var taskEntity: TaskEntity

  func perform() async throws -> some IntentResult {
    logger.debug("DeprogressTaskIntent perform() called for task: \(self.taskEntity.task.name)")
    UserDefaultStore().destepTask(taskEntity.task)
    WidgetCenter.shared.reloadAllTimelines()
    return .result()
  }
}

struct TaskQuery: EntityQuery {
  private var storedTasks: [TaskEntity] {
    UserDefaultStore().loadTasks().map { TaskEntity(task: $0) }
  }

  func entities(for identifiers: [TaskEntity.ID]) async throws -> [TaskEntity] {
    return storedTasks.filter { identifiers.contains($0.id) }
  }

  func suggestedEntities() async throws -> [TaskEntity] {
    return storedTasks
  }

  func defaultResult() async -> TaskEntity? {
    try? await suggestedEntities().first ?? TaskEntity(task: TaskItem("Sample Task"))
  }
}

/// A custom type or app-specific concept to system experiences like Siri and the Shortcuts app.
struct TaskEntity: AppEntity {
  var task: TaskItem
  var id: String { task.id }

  static var typeDisplayRepresentation: TypeDisplayRepresentation = "Task"
  static var defaultQuery = TaskQuery()

  var displayRepresentation: DisplayRepresentation {
    DisplayRepresentation(title: "\(task.name)")
  }
}
