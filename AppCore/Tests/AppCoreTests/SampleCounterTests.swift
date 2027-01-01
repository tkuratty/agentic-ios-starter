import AppCore
import Testing

struct SampleCounterTests {
  @Test func stopsAtTheLimit() {
    var counter = SampleCounter(limit: 2)
    counter.add()
    #expect(counter.count == 1)
    #expect(counter.canAdd)
    counter.add()
    counter.add()
    #expect(counter.count == 2)
    #expect(!counter.canAdd)
  }

  @Test func resetsToZero() {
    var counter = SampleCounter(limit: 3)
    counter.add()
    counter.reset()
    #expect(counter == SampleCounter(limit: 3))
  }
}
