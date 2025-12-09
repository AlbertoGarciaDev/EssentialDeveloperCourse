//
//  HTTPClient.swift
//  EssentialFeed
//
//  Created by Alberto Garcia Paul on 07/08/23.
//

import Foundation

public protocol HTTPClient {
    func get(from url: URL) async throws -> (Data, HTTPURLResponse)
}
