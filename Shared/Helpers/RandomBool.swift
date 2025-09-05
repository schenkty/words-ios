//
//  RandomBool.swift
//  Words
//
//  Created by Ty Schenk on 1/27/25.
//

struct RandomBool {
    static func randomBool(upTo maxProbability: Double) -> Bool {
        let probability = Double.random(in: 0...maxProbability)
        return Double.random(in: 0...1) < probability
    }
}
