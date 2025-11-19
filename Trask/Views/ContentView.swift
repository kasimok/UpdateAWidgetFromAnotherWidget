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

import SwiftUI
import WidgetKit

struct ContentView: View {
  @State var taskList: TaskList

  @State private var isPresentingAddTask = false

  private var shouldPresentContentUnavailable: Bool { taskList.tasks.isEmpty }

  var body: some View {
    VStack {
      Text("Trask")
        .frame(maxWidth: .infinity)
        .foregroundColor(.white)
        .font(.largeTitle)
        .bold()
        .padding(50)
        .background(.orangeFF5A00)

      List($taskList.tasks) { $task in
        TaskRowView(task: $task)
          .swipeActions {
            Button(role: .destructive) {
              taskList.deleteTask(task)
              WidgetCenter.shared.reloadTimelines(ofKind: "TodoListWidget")
            } label: {
              Label("Delete", systemImage: "trash")
            }
            .tint(.red)
          }
      }
      .listStyle(.plain)
      .overlay {
        if shouldPresentContentUnavailable {
          ContentUnavailableView {
            Label("No task found", systemImage: "list.bullet.rectangle.portrait")
          } description: {
            Text("Press New Task to add a task.")
          }
        }
      }

      Button("New Task") {
        isPresentingAddTask.toggle()
      }
      .font(.title2)
      .bold()
      .tint(.orangeFF5A00)
      .padding(32)
      .sheet(isPresented: $isPresentingAddTask) {
        NewTaskView()
          .presentationBackground(.thinMaterial)
          .presentationDragIndicator(.visible)
      }
    }
    .environment(taskList)
  }
}

#Preview {
  ContentView(taskList: TaskList(taskStore: SampleTaskStore(returnSampleTasks: false)))
}
