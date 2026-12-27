#if File
    internal import Path

    extension Path.Canonical {

        internal static func conventionalStart(of units: Swift.Span<UInt16>) -> Int? {
            let backslash: UInt16 = 0x5C
            guard units.count >= 7,
                units[0] == backslash,
                units[1] == backslash,
                units[2] == 0x3F,
                units[3] == backslash
            else { return nil }

            if isLetter(units[4]), units[5] == 0x3A, units[6] == backslash {
                return units.count < 4 + 260 && isPortable(units, from: 7) ? 4 : nil
            }
            if units.count > 8,
                uppercased(units[4]) == 0x55,
                uppercased(units[5]) == 0x4E,
                uppercased(units[6]) == 0x43,
                units[7] == backslash,
                units[8] != backslash
            {
                return units.count < 6 + 260 && isPortable(units, from: 8) ? 6 : nil
            }
            return nil
        }

        private static func isPortable(_ units: Swift.Span<UInt16>, from first: Int) -> Bool {
            var component: [UInt16] = []
            component.reserveCapacity(units.count)
            for index in units.indices where index >= first {
                let unit = units[index]
                switch unit {
                case 0x2F:
                    return false

                case 0x5C:
                    guard isPortable(component) else { return false }
                    component.removeAll(keepingCapacity: true)

                default:
                    component.append(unit)
                }
            }
            return isPortable(component)
        }

        private static func isLetter(_ unit: UInt16) -> Bool {
            (0x41...0x5A).contains(unit) || (0x61...0x7A).contains(unit)
        }

        private static func uppercased(_ unit: UInt16) -> UInt16 {
            (0x61...0x7A).contains(unit) ? unit - 0x20 : unit
        }

        private static func isPortable(_ component: [UInt16]) -> Bool {
            guard let last = component.last else { return true }
            guard last != 0x2E, last != 0x20 else { return false }
            var base = component.prefix { $0 != 0x2E }.map(uppercased)
            while base.last == 0x20 { _ = base.popLast() }
            return !reserved(base)
        }

        private static func reserved(_ base: [UInt16]) -> Bool {
            let names = ["CON", "PRN", "AUX", "NUL", "CONIN$", "CONOUT$"]
            if names.contains(where: { Array($0.utf16) == base }) { return true }
            guard base.count == 4 else { return false }
            let stem = Array(base.prefix(3))
            guard stem == Array("COM".utf16) || stem == Array("LPT".utf16) else { return false }
            let digit = base[3]
            return (0x31...0x39).contains(digit) || digit == 0xB9 || digit == 0xB2 || digit == 0xB3
        }
    }
#endif
