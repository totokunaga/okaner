//
//  Item.swift
//  Okaner
//
//  Created by Tomoya Tokunaga (Woven by Toyota, Inc.)/朋也 徳永 on 2025/09/15.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
