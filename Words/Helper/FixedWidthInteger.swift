//
//  FixedWidthInteger.swift
//  Words
//
//  Created by Ty Schenk on 3/3/25.
//

import Foundation

extension FixedWidthInteger {
    var littleEndianData: Data {
        withUnsafeBytes(of: self.littleEndian) { Data($0) }
    }
}
