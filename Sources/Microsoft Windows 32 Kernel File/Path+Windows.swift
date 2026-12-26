#if File && os(Windows)
    public import String

    extension Path.`Protocol` where Self: ~Copyable {

        @inlinable
        public init(_ string: Swift::String) throws(Path.Error) {
            let units = try Path.Unique(validating: string)
            let verbatim =
                unsafe units.count >= 4
                && units.view.pointer[0] == 0x5C && units.view.pointer[1] == 0x5C
                && units.view.pointer[2] == 0x3F && units.view.pointer[3] == 0x5C
            let count = units.count
            let source = unsafe units.view.pointer
            unsafe self.init(count: Cardinal(UInt(count))) { base in
                for index in (0..<count) {
                    let unit = unsafe source[index]
                    unsafe base[index] =
                        !verbatim && unit == Microsoft.Windows32.Component.alternateSeparator
                        ? Microsoft.Windows32.Component.separator : unit
                }
            }
        }
    }

    extension Path.`Protocol` where Self: ~Copyable {

        @inlinable
        public var isAbsolute: Bool {
            if view.count >= 2, _isSeparator(at: 0), _isSeparator(at: 1) {
                return true
            }
            return view.count >= 3 && _isDrive && _isSeparator(at: 2)
        }

        @inlinable
        public var isRelative: Bool { !isAbsolute }

        @inlinable
        public var isRoot: Bool {
            if view.count >= 2, _isSeparator(at: 0), _isSeparator(at: 1) {
                var separators = 0
                var index = 2
                while index < view.count {
                    if _isSeparator(at: index) {
                        separators += 1
                        if separators > 1 { return false }
                    }
                    index += 1
                }
                return true
            }
            return view.count == 3 && _isDrive && _isSeparator(at: 2)
        }

        @inlinable
        public var endsWithSeparator: Bool {
            guard let last = view.span.indices.last else { return false }
            return _isSeparator(at: last)
        }
    }

    extension Path.`Protocol` where Self: ~Copyable {

        @inlinable
        public var parent: Self? {
            guard let separator = _lastSeparator(before: view.count) else { return nil }
            if separator == 0 { return view.count == 1 ? nil : prefix(1) }
            if separator == 2 && _isDrive {
                if view.count == 3 { return nil }
                return prefix(3)
            }
            return prefix(Cardinal(UInt(separator)))
        }

        @inlinable
        public var lastComponent: Microsoft.Windows32.Component? {
            let end = _lastNonSeparator(before: view.count)
            guard end > 0 else { return nil }
            let start = _lastSeparator(before: end).map { $0 + 1 } ?? 0
            let span = unsafe Swift::Span<Path.Char>(_unsafeStart: view.pointer + start, count: end - start)
            return Microsoft.Windows32.Component(unchecked: span)
        }

        @inlinable
        public borrowing func appending(_ component: Microsoft.Windows32.Component) -> Self {
            Self.joining(
                view,
                separator: endsWithSeparator ? nil : Microsoft.Windows32.Component.separator,
                component.view
            )
        }

        @inlinable
        public borrowing func appending(_ string: Swift::String) throws(Microsoft.Windows32.Component.Error) -> Self {
            appending(try Microsoft.Windows32.Component(string))
        }

        @inlinable
        public borrowing func appending<Other: Path.`Protocol` & ~Copyable>(_ other: borrowing Other) -> Self {
            if other.isAbsolute {
                return Self(copying: other.view)
            }
            return Self.joining(
                view,
                separator: endsWithSeparator ? nil : Microsoft.Windows32.Component.separator,
                other.view
            )
        }
    }

    extension Path.`Protocol` where Self: ~Copyable {

        @inlinable
        public var components: Microsoft.Windows32.Components {
            Microsoft.Windows32.Components(Path(copying: view))
        }

        @inlinable
        public borrowing func hasPrefix<Other: Path.`Protocol` & ~Copyable>(_ other: borrowing Other) -> Bool {
            guard isAbsolute == other.isAbsolute else { return false }
            var mine = components.makeIterator()
            var theirs = other.components.makeIterator()
            while let component = theirs.next() {
                guard let own = mine.next(), own == component else { return false }
            }
            return true
        }

        @inlinable
        public borrowing func relative<Other: Path.`Protocol` & ~Copyable>(to base: borrowing Other) -> Self? {
            guard isAbsolute == base.isAbsolute else { return nil }
            let own = components
            var index = own.startIndex
            var theirs = base.components.makeIterator()
            while let component = theirs.next() {
                guard index != own.endIndex, own[index] == component else { return nil }
                index = own.index(after: index)
            }
            guard index != own.endIndex else {
                let dot: [Path.Char] = [0x2E]
                return Self(dot.span)
            }
            let path = own.path
            let start = index
            let count = path._lastNonSeparator(before: path.count) - start
            return unsafe Self(count: Cardinal(UInt(count))) { base in
                unsafe base.initialize(from: path.view.pointer + start, count: count)
            }
        }
    }

    extension Path.`Protocol` {

        @inlinable
        public static func / (lhs: Self, rhs: Microsoft.Windows32.Component) -> Self {
            lhs.appending(rhs)
        }

        @_disfavoredOverload
        @inlinable
        public static func / (lhs: Self, rhs: Self) -> Self {
            lhs.appending(rhs)
        }
    }

    extension Path.`Protocol` where Self: ~Copyable {

        @inlinable
        package var _isDrive: Bool {
            guard view.count >= 2 else { return false }
            let letter = unsafe view.pointer[0]
            let isLetter = (letter >= 0x41 && letter <= 0x5A) || (letter >= 0x61 && letter <= 0x7A)
            return unsafe isLetter && view.pointer[1] == 0x3A
        }

        @inlinable
        package borrowing func _isSeparator(at index: Int) -> Bool {
            let unit = unsafe view.pointer[index]
            return unit == Microsoft.Windows32.Component.separator || unit == Microsoft.Windows32.Component.alternateSeparator
        }

        @inlinable
        package borrowing func _firstSeparator(from start: Int) -> Int? {
            var index = start
            while index < view.count {
                if _isSeparator(at: index) { return index }
                index += 1
            }
            return nil
        }

        @inlinable
        package borrowing func _firstNonSeparator(from start: Int) -> Int {
            var index = start
            while index < view.count {
                if !_isSeparator(at: index) { return index }
                index += 1
            }
            return view.count
        }

        @inlinable
        package borrowing func _lastSeparator(before end: Int) -> Int? {
            var index = end - 1
            while index >= 0 {
                if _isSeparator(at: index) { return index }
                index -= 1
            }
            return nil
        }

        @inlinable
        package borrowing func _lastNonSeparator(before end: Int) -> Int {
            var index = end - 1
            while index >= 0 {
                if !_isSeparator(at: index) { return index + 1 }
                index -= 1
            }
            return 0
        }
    }

#endif
