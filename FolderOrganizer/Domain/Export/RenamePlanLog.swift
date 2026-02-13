// Domain/Export/RenamePlanLog.swift
//
// RenamePlan の Export 用スナップショット
//

import Foundation

struct RenamePlanLog: Identifiable, Codable, Hashable {

    let id: UUID
    let originalPath: String
    let targetParentPath: String
    let originalName: String
    let editedName: String?
    let finalName: String
    let source: RenameItemSource
    let issues: [RenameIssue]

    init(
        id: UUID,
        originalPath: String,
        targetParentPath: String,
        originalName: String,
        editedName: String?,
        finalName: String,
        source: RenameItemSource,
        issues: [RenameIssue]
    ) {
        self.id = id
        self.originalPath = originalPath
        self.targetParentPath = targetParentPath
        self.originalName = originalName
        self.editedName = editedName
        self.finalName = finalName
        self.source = source
        self.issues = issues
    }
}

// MARK: - Factory

extension RenamePlanLog {

    static func from(plan: RenamePlan) -> RenamePlanLog {

        RenamePlanLog(
            id: plan.id,
            originalPath: plan.originalURL.path,
            targetParentPath: plan.targetParentURL.path,
            originalName: plan.item.original,
            editedName: plan.item.editedName,
            finalName: plan.item.finalName,
            source: plan.item.source,
            issues: Array(plan.item.issues).sorted { $0.rawValue < $1.rawValue }
        )
    }
}
