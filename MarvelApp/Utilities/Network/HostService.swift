//
//  HostService.swift
//  FootballCompetitions
//
//  Created by Mohamed Hassan Nawar on 05/01/2023.
//

import UIKit

struct HostService {
    static func getBaseURL() -> String {
        return "https://gateway.marvel.com/v1/public"
    }
    static var headers: [String: String] { [:] }
    
    static var extraParameters: [String: AnyObject] {
        ["hash": "b50f65495419aca4c025403d7ef70a0e",
         "apikey": "7d94e84bcd551a305b50d27409313edf",
         "ts": 0
        ] as [String: AnyObject]
    }
}
