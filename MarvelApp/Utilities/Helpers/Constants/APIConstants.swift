//
//  APIConstants.swift
//  MarvelApp
//
//  Created by Mohamed Hassan Nawar on 06/01/2023.
//

import Foundation

public enum APIConstants: String, CaseIterable {
    case baseUrl = "https://gateway.marvel.com/v1/public"
    case offers = "/api/v1/landing/market/offers"
    case comics = "/comics"
    case characters = "/characters"
    case stories = "/stories"
    case events = "/events"
    case series = "/series"
}
