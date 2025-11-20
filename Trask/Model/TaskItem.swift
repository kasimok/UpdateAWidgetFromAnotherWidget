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
import SwiftUI

struct TaskItem: Identifiable, Codable {
  struct Status: Codable {
    var progress: UInt8 = 0
    let targetCount: UInt8

    init(progress: UInt8 = 0, targetCount: UInt8 = 1) {
      self.progress = progress
      self.targetCount = targetCount
    }
    
  }

  // To avoid collisions, consider using a better type here, e.g. UUID
  var id: String { "\(name)" }

  let name: String
  
  var descriptiveName: String {
    return "\(name) - \(status.description)"
  }
  
  let tint: Tint
  var status: Status
  let category: Category

  var isCompleted: Bool { status.progress == status.targetCount }
  var canMinus: Bool { status.progress > 0 }
  var isToDo: Bool { status.targetCount == 1 }

  mutating func progress() {
    guard !isCompleted else { return }

    status.progress += 1
  }
  
  mutating func deprogress() {
    guard canMinus else { return }
    status.progress -= 1
  }
  
  mutating func checkprogress() {
    status.progress = status.targetCount
  }
}

// MARK: - Helpers
extension TaskItem {
  init(
    _ name: String,
    tint: Tint = .blue,
    targetCount: UInt8 = 1,
    category: Category = .home
  ) {
    self.name = name
    self.tint = tint
    self.status = Status(targetCount: targetCount)
    self.category = category
  }

  static var sampleTasks: [TaskItem] {
    [
      TaskItem("Daily glasses of water", tint: .blue, targetCount: 6, category: .health),
      TaskItem("Pilates", tint: .green, category: .gym),
      TaskItem(name: "Espresso cups", tint: .brown, status: .init(progress: 1, targetCount: 3), category: .coffee)
    ]
  }
}

extension TaskItem.Status: CustomStringConvertible {
  var description: String { "\(progress) of \(targetCount)" }
}
