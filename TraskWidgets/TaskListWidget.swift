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

struct TaskListProvider: AppIntentTimelineProvider {
  private var storedTasks: [TaskItem] {
    UserDefaultStore()
      .loadTasks()
  }
  
  func placeholder(in context: Context) -> TaskListEntry {
    return TaskListEntry(date: Date(), tasks: TaskItem.sampleTasks)
  }
  
  func snapshot(for configuration: TaskListConfigIntent, in context: Context) async -> TaskListEntry {
    return TaskListEntry(date: Date(), tasks: storedTasks)
  }
  
  func timeline(for configuration: TaskListConfigIntent, in context: Context) async -> Timeline<TaskListEntry> {
    let entry = TaskListEntry(date: Date(), tasks: storedTasks)
    return Timeline(entries: [entry], policy: .never)
  }
}

struct TaskListEntry: TimelineEntry {
  let date: Date
  let tasks: [TaskItem]
}

struct TaskListWidgetEntryView: View {
  var entry: TaskListProvider.Entry

  var body: some View {
    ForEach(entry.tasks.prefix(3)) { task in
      HStack {
        Label(task.descriptiveName, systemImage: task.category.systemImage)
          .padding([.vertical])
          .font(.headline)
          .strikethrough(task.isCompleted)
          .foregroundColor(task.tint.color)
          .frame(maxWidth: .infinity, alignment: .leading)
        
        Toggle(isOn: task.isCompleted, intent: CompleteTaskIntent(taskEntity: TaskEntity(task: task))) {
          Image(systemName: "checkmark")
        }
      }
    }
    .padding()
    .transition(.push(from: .bottom))
    .containerBackground(.clear, for: .widget)
  }
}

struct TaskListWidget: Widget {
  let kind: String = "TodoListWidget"
  
  var body: some WidgetConfiguration {
    AppIntentConfiguration(
      kind: kind,
      intent: TaskListConfigIntent.self,
      provider: TaskListProvider()
    ) { entry in
      TaskListWidgetEntryView(entry: entry)
    }
    .configurationDisplayName("Overall task status")
    .description("Shows the list of completed tasks")
    .supportedFamilies([.systemMedium])
  }
}


#Preview(as: .systemMedium) {
  TaskListWidget()
} timeline: {
  TaskListEntry(date: Date(), tasks: TaskItem.sampleTodos)
}

private extension TaskItem {
  static var sampleTodos: [TaskItem] {
    [
      TaskItem("Pilates", tint: .pink, category: .gym),
      TaskItem("Send report", tint: .brown, category: .work),
      TaskItem("Buy milk", tint: .purple, category: .home)
    ]
  }
}
