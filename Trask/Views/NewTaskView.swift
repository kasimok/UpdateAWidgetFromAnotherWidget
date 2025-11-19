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

struct NewTaskView: View {
  @Environment(TaskList.self)
  private var taskList: TaskList

  @Environment(\.presentationMode)
  private var presentationMode

  @State var taskName = ""
  @State var taskTint: Tint = .blue
  @State var taskCategory: Category = .none
  @State var taskTargetCount: UInt8 = 1

  var body: some View {
    VStack {
      Text("New Task")
        .font(.title)
        .bold()

      Form {
        Section("Category") {
          Picker("Symbol", selection: $taskCategory) {
            ForEach(Category.allCases, id: \.self) { category in
              Image(systemName: category.systemImage)
            }
          }
          .pickerStyle(.palette)
        }

        Section("Details") {
          TextField("Name", text: $taskName)
          Stepper("Target count:\t\(taskTargetCount)", value: $taskTargetCount, in: 1...10)
          TintPicker("Color", selection: $taskTint)
        }

        Section {
          Button("Create Task") {
            let task = TaskItem(
              taskName,
              tint: taskTint,
              targetCount: UInt8(taskTargetCount),
              category: taskCategory)
            taskList.addTask(task)

            WidgetCenter.shared.reloadTimelines(ofKind: "TodoListWidget")

            presentationMode.wrappedValue.dismiss()
          }
          .disabled(taskName.isEmpty)
          .font(.title2)
          .tint(.orangeFF5A00)
          .frame(maxWidth: .infinity, alignment: .center)
        }
      }
    }
    .padding([.top], 32)
    .scrollDisabled(true)
    .scrollContentBackground(.hidden)
  }
}

#Preview("New Task", traits: .sizeThatFitsLayout) {
  NewTaskView()
    .environment(TaskList(taskStore: SampleTaskStore(returnSampleTasks: true)))
}
