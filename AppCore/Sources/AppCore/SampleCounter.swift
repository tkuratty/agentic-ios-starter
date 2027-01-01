/// A sample to replace with the app's first feature: a count that stays between zero and a limit.
public struct SampleCounter: Equatable, Sendable {
  public let limit: Int
  public private(set) var count = 0

  public init(limit: Int) {
    precondition(limit > 0)
    self.limit = limit
  }

  public var canAdd: Bool { count < limit }

  public mutating func add() {
    if canAdd { count += 1 }
  }

  public mutating func reset() {
    count = 0
  }
}
