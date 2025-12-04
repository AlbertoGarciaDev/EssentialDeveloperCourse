//
//  FeedLocalizationTests.swift
//  EssentialFeediOSTests
//
//  Created by Alberto Garcia Paul on 24/11/23.
//

import XCTest
@testable import EssentialFeed

@MainActor
final class FeedLoacalizationTests: XCTestCase {
    
    func test_localizedStrings_haveKeysAndValuesForAllSupportedLocalizations() {
        let table = "Feed"
        let bundle = Bundle(for: FeedPresenter.self)
        assertLocalizedKeyAndValuesExist(in: bundle, table)
    }
    
}
