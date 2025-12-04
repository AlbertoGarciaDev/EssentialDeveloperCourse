//
//  ImageCommentsLocalizationTests.swift
//  EssentialFeedTests
//
//  Created by Alberto Garcia Paul on 15/03/24.
//

import XCTest
import EssentialFeed

@MainActor
final class ImageCommentsLocalizationTests: XCTestCase {
    func test_localizedStrings_haveKeysAndValuesForAllSupportedLocalizations() {
        let table = "ImageComments"
        let bundle = Bundle(for: ImageCommentsPresenter.self)

        assertLocalizedKeyAndValuesExist(in: bundle, table)
    }
}
