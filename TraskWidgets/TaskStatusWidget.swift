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
import SwiftUI

struct TaskTimelineProvider: AppIntentTimelineProvider {
  func placeholder(in context: Context) -> TaskEntry {
    return TaskEntry(date: Date(), task: TaskItem("Sample Task"))
  }

  func snapshot(for configuration: ProgressTaskIntent, in context: Context) async -> TaskEntry {
    return TaskEntry(date: Date(), task: configuration.taskEntity.task)
  }

  func timeline(for configuration: ProgressTaskIntent, in context: Context) async -> Timeline<TaskEntry> {
    let entry = TaskEntry(date: Date(), task: configuration.taskEntity.task)

    return Timeline(entries: [entry], policy: .never)
  }
}

struct TaskEntry: TimelineEntry {
  let date: Date
  let task: TaskItem
}

struct StatusView: View {
  @State var task: TaskItem

  var body: some View {
    if task.isToDo {
      Text(task.isCompleted ? "DONE" : "TODO")
        .contentTransition(.interpolate)
    } else {
      HStack {
        Text(task.status.progress.formatted())
          .contentTransition(.numericText())
        Text("of \(task.status.targetCount.formatted())")
      }
    }
  }
}

struct TaskStatusWidgetEntryView: View {
  var entry: TaskTimelineProvider.Entry

  var body: some View {
    VStack {
      Label(entry.task.name, systemImage: entry.task.category.systemImage)
        .font(.subheadline)

      StatusView(task: entry.task)
      .font(.title)
      .bold()
      .frame(maxWidth: .infinity, maxHeight: .infinity)

      HStack(spacing: 10) {
        Button(intent: ProgressTaskIntent(taskEntity: TaskEntity(task: entry.task))) {
          Image(systemName: buttonImage)
            .frame(width: 20, height: 20)
        }
        .disabled(entry.task.isCompleted)
        .bold()
        .tint(.primary)
        
        Button(intent: DeprogressTaskIntent(taskEntity: TaskEntity(task: entry.task))) {
          Image(systemName: "minus")
            .frame(width: 20, height: 20)
        }
        .disabled(!entry.task.canMinus)
        .bold()
        .tint(.primary)
      }
    }
    .containerBackground(entry.task.tint.color, for: .widget)
  }

  private var buttonImage: String {
    entry.task.isToDo || entry.task.isCompleted ? "checkmark" : "plus"
  }
}

struct TaskStatusWidget: Widget {
  let kind: String = "TaskStatusWidget"

  var body: some WidgetConfiguration {
    AppIntentConfiguration(
      kind: kind,
      intent: ProgressTaskIntent.self,
      provider: TaskTimelineProvider()
    ) { entry in
      TaskStatusWidgetEntryView(entry: entry)
    }
    .configurationDisplayName("Task Status")
    .description("Shows the status of a task")
    .supportedFamilies([.systemSmall])
  }
}

#Preview(as: .systemSmall) {
  TaskStatusWidget()
} timeline: {
  TaskEntry(date: .now, task: TaskItem("Daily Water Cups", targetCount: 6, category: .health))
  TaskEntry(date: .now, task: TaskItem("Pilates", targetCount: 1, category: .gym))
}
