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

import Foundation
import OSLog

protocol TaskStore {
  func loadTasks() -> [TaskItem]
  func saveTasks(_ tasks: [TaskItem])
  func stepTask(_ task: TaskItem)
}

// MARK: - UserDefault Store
class UserDefaultStore: TaskStore {
  static let groupStore = UserDefaults(suiteName: "group.com.cleverlearn.Trask") ?? .standard

  private let userDefaults: UserDefaults
  private let tasksKey = "tasks"

  private let jsonEncoder = JSONEncoder()

  init(userDefaults: UserDefaults = groupStore) {
    self.userDefaults = userDefaults
  }

  func loadTasks() -> [TaskItem] {
    Logger.main.debug("Loading tasks...")
    let tasksData = userDefaults.data(forKey: tasksKey) ?? Data()

    guard let tasks = try? JSONDecoder().decode([TaskItem].self, from: tasksData) else { return [] }

    return tasks
  }

  func saveTasks(_ tasks: [TaskItem]) {
    do {
      let tasksData = try jsonEncoder.encode(tasks)

      Logger.main.debug("Saving \(String(data: tasksData, encoding: .utf8) ?? "N/A") to UserDefaults...")
      userDefaults.set(tasksData, forKey: tasksKey)
    } catch {
      Logger.main.error("JSON encoding failed with \(error.localizedDescription)")
    }
  }

  func stepTask(_ task: TaskItem) {
    Logger.main.debug("Stepping task \(task.name)...")
    var tasks = loadTasks()
    guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }

    tasks[index].progress()
    saveTasks(tasks)
  }
  
  func destepTask(_ task: TaskItem) {
    Logger.main.debug("Destepping task \(task.name)...")
    var tasks = loadTasks()
    guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }

    tasks[index].deprogress()
    saveTasks(tasks)
  }
  
  func completeTask(_ task: TaskItem) {
    Logger.main.debug("Completing task \(task.name)...")
    var tasks = loadTasks()
    guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
    tasks[index].checkprogress()
    saveTasks(tasks)
  }
}

// MARK: - Sample Store (read-only)
struct SampleTaskStore: TaskStore {
  let returnSampleTasks: Bool

  func loadTasks() -> [TaskItem] {
    return returnSampleTasks ? TaskItem.sampleTasks : []
  }

  func saveTasks(_ tasks: [TaskItem]) {
    // Nothing to do here
  }

  func stepTask(_ task: TaskItem) {
    // Nothing to do here
  }
}
