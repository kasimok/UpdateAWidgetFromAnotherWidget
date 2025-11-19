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

struct TodoListProvider: TimelineProvider {
  private var storedTodos: [TaskItem] {
    UserDefaultStore()
      .loadTasks()
      .filter(\.isToDo)
  }
  
  func placeholder(in context: Context) -> TodoListEntry {
    return TodoListEntry(date: Date(), todos: TaskItem.sampleTasks)
  }
  
  func getSnapshot(in context: Context, completion: @escaping (TodoListEntry) -> Void) {
    completion(TodoListEntry(date: Date(), todos: storedTodos))
  }
  
  func getTimeline(in context: Context, completion: @escaping (Timeline<TodoListEntry>) -> Void) {
    let entry = TodoListEntry(date: Date(), todos: storedTodos)
    
    completion(Timeline(entries: [entry], policy: .never))
  }
}

struct TodoListEntry: TimelineEntry {
  let date: Date
  let todos: [TaskItem]
}

struct TodoListWidgetEntryView: View {
  var entry: TodoListProvider.Entry
  
  @Environment(\.widgetFamily)
  var widgetFamily
  
  var body: some View {
    ForEach(entry.todos.prefix(3)) { todo in
      HStack {
        Label(todo.name, systemImage: todo.category.systemImage)
          .padding([.vertical])
          .font(.headline)
          .strikethrough(todo.isCompleted)
          .foregroundColor(todo.tint.color)
          .frame(maxWidth: .infinity, alignment: .leading)
        
        Toggle(isOn: todo.isCompleted, intent: TaskIntent(taskEntity: TaskEntity(task: todo))) {
          Image(systemName: "checkmark")
        }
      }
    }
    .padding()
    .transition(.push(from: .bottom))
    .containerBackground(.clear, for: .widget)
  }
}

struct TodoListWidget: Widget {
  let kind: String = "TodoListWidget"
  
  var body: some WidgetConfiguration {
    StaticConfiguration(
      kind: kind,
      provider: TodoListProvider()
    ) { entry in
      TodoListWidgetEntryView(entry: entry)
    }
    .configurationDisplayName("Overall task status")
    .description("Shows the list of completed tasks")
    .supportedFamilies([.systemMedium])
  }
}

#Preview(as: .systemMedium) {
  TodoListWidget()
} timeline: {
  TodoListEntry(date: Date(), todos: TaskItem.sampleTodos)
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
