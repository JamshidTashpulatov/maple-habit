//
//  ArrayExtension.swift
//  Maple Habit
//
//  Created by Nodirbek Khudoyberdiev on 23/03/26.
//

import Foundation

extension Array {
    
    func contains(_ subarray: [Element]) -> Bool where Element: Hashable {
        return Set(subarray).isSubset(of: Set(self))
    }
    
    subscript(safe index: Int) -> Element? {
        guard indices.contains(index) else {
            return nil
        }
        return self[index]
    }
    
}
