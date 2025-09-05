//
//  ExecuteOnMain.swift
//  Words
//
//  Created by Ty Schenk on 1/19/25.
//

import Foundation

func executeOnMainThread(_ execute: @escaping () -> Void) {
    if Thread.isMainThread {
        execute()
    } else {
        DispatchQueue.main.async(execute: execute)
    }
}
