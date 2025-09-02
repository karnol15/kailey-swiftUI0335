//
//  resourceModel.swift
//  APPFinalProject_CSE335
//
//  Created by hjagdeep on 4/15/25.
//

import Foundation
import SwiftUI
import SwiftData

@Model
class Resource {
    var id: UUID
    var subject: String
    var type: String
    var link: String

    init(subject: String, type: String, link: String) {
        self.id = UUID()
        self.subject = subject
        self.type = type
        self.link = link
    }
}
