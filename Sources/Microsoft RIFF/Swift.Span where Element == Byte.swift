internal import Byte

extension Swift.Span where Element == Byte {
    @_lifetime(copy self)
    func part(from start: Int = 0, count: Int = .max) -> Self {
        extracting(droppingFirst: start).extracting(first: count)
    }
}
