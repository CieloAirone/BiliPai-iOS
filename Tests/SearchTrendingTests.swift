import XCTest
@testable import BiliPai

final class SearchTrendingTests: XCTestCase {
    func testParsesHotSearchListAndNormalizesIcons() {
        let data = JSON(["trending": ["list": [
            ["keyword": "测试热搜", "show_name": "测试热搜", "icon": "http://i0.hdslb.com/a.png", "heat_score": 123],
            ["keyword": "第二条", "icon": "//i0.hdslb.com/b.png"],
            ["keyword": "   "],
            ["keyword": "测试热搜", "show_name": "重复"]
        ]]])

        let items = SearchTrending.parse(data)

        XCTAssertEqual(items.map(\.keyword), ["测试热搜", "第二条"])
        XCTAssertEqual(items[0].showName, "测试热搜")
        XCTAssertEqual(items[0].icon, "https://i0.hdslb.com/a.png")
        XCTAssertEqual(items[0].heat, 123)
        XCTAssertEqual(items[1].showName, "第二条")
        XCTAssertEqual(items[1].icon, "https://i0.hdslb.com/b.png")
        XCTAssertEqual(items[1].heat, 0)
    }

    func testEmptyOrMalformedHotSearchResponseReturnsEmptyList() {
        XCTAssertTrue(SearchTrending.parse(JSON()).isEmpty)
        XCTAssertTrue(SearchTrending.parse(JSON(["trending": ["list": "not-an-array"]])).isEmpty)
    }
}
