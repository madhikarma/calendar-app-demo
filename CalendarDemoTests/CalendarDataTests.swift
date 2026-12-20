//
//  CalendarDataTests.swift
//  CalendarDemoTests
//

import Foundation
import Testing
@testable import CalendarDemo

// MARK: - Helpers

private func makeCalendar(timeZone: String = "Europe/London") -> Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_GB")
    calendar.timeZone = TimeZone(identifier: timeZone)!
    calendar.firstWeekday = 2
    return calendar
}

private func month(_ year: Int, _ month: Int, in calendar: Calendar) -> Date {
    calendar.startOfDay(for: calendar.date(from: DateComponents(year: year, month: month, day: 1, hour: 12))!)
}

private struct StubError: Error {}

private struct StubRepository: CalendarRepository {
    let result: [CalendarDay]
    func days(forMonth month: Date) async throws -> [CalendarDay] { result }
}

private struct StubAPIClient: APIClient {
    let json: Data
    let expectedEndpoint: Endpoint

    func get<Response: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> Response {
        #expect(endpoint == expectedEndpoint)
        return try JSONDecoder().decode(Response.self, from: json)
    }
}

// MARK: - Repositories

struct CalendarRepositoryTests {
    // Santiago skips midnight when its clocks go forward in September.
    @Test(arguments: ["Europe/London", "America/Santiago"])
    func localPagesAreComplete(timeZone: String) async throws {
        let calendar = makeCalendar(timeZone: timeZone)
        let service = DefaultCalendarService(
            repository: LocalCalendarRepository(calendar: calendar),
            calendar: calendar
        )
        for number in 1...12 {
            let days = try await service.days(forMonth: month(2026, number, in: calendar))
            #expect(Set(days.map(\.date)).count == CalendarPageLayout.daysPerPage)
        }
    }

    /// The remote path must give the same days as the local one, including across clock changes.
    @Test(arguments: [("Europe/London", 12), ("America/Santiago", 9)])
    func remoteMatchesLocal(timeZone: String, monthNumber: Int) async throws {
        let calendar = makeCalendar(timeZone: timeZone)
        let month = month(2026, monthNumber, in: calendar)
        let local = try await LocalCalendarRepository(calendar: calendar).days(forMonth: month)
        let json = try JSONSerialization.data(withJSONObject: ["days": local.map { day -> [String: Any] in
            let parts = calendar.dateComponents([.year, .month, .day], from: day.date)
            return [
                "date": String(format: "%04d-%02d-%02d", parts.year!, parts.month!, parts.day!),
                "number": day.number,
                "isInDisplayedMonth": day.isInDisplayedMonth
            ]
        }])
        let client = StubAPIClient(json: json, expectedEndpoint: Endpoint(path: "calendar/days", queryItems: [
            URLQueryItem(name: "month", value: String(format: "2026-%02d-01", monthNumber)),
            URLQueryItem(name: "firstWeekday", value: "2")
        ]))

        let remote = try await RemoteCalendarRepository(client: client, calendar: calendar).days(forMonth: month)
        #expect(remote == local)
    }
}

// MARK: - Service

struct CalendarServiceTests {
    @Test func rejectsPagesThatDoNotFitTheGrid() async throws {
        let calendar = makeCalendar()
        let december = month(2026, 12, in: calendar)
        let january = month(2027, 1, in: calendar)
        let local = LocalCalendarRepository(calendar: calendar)
        let page = try await local.days(forMonth: december)
        var pageWithGap = page
        pageWithGap[10] = page[11]
        let wrongMonth = try await local.days(forMonth: january)

        for days in [[], Array(page.dropLast()), pageWithGap, wrongMonth] {
            let service = DefaultCalendarService(repository: StubRepository(result: days), calendar: calendar)
            await #expect(throws: CalendarServiceError.incompletePage) {
                try await service.days(forMonth: december)
            }
        }
    }
}

// MARK: - View model loading

@MainActor
private final class SpyService: CalendarService {
    var error: (any Error)?
    private(set) var requestedMonths: [Date] = []
    private let local: LocalCalendarRepository

    init(calendar: Calendar) {
        local = LocalCalendarRepository(calendar: calendar)
    }

    @MainActor
    func days(forMonth month: Date) async throws -> [CalendarDay] {
        requestedMonths.append(month)
        if let error { throw error }
        return try await local.days(forMonth: month)
    }
}

private struct SlowService: CalendarService {
    func days(forMonth month: Date) async throws -> [CalendarDay] {
        try await Task.sleep(for: .seconds(60))
        return []
    }
}

@MainActor
struct CalendarLoadingTests {
    private let calendar = makeCalendar()

    private func makeViewModel(_ service: any CalendarService) -> CalendarViewModel {
        let now = month(2026, 12, in: calendar)
        return CalendarViewModel(calendar: calendar, service: service, now: { now })
    }

    @Test func loadsVisibleMonthAndNeighboursOnce() async {
        let service = SpyService(calendar: calendar)
        let viewModel = makeViewModel(service)
        let index = viewModel.visibleMonthIndex
        #expect(viewModel.isLoadingVisibleMonth)
        #expect(viewModel.day(at: 0, inMonth: index) == nil)

        await viewModel.loadVisibleMonths()
        #expect(!viewModel.isLoadingVisibleMonth)
        for month in index - 1...index + 1 {
            #expect(viewModel.day(at: 0, inMonth: month) != nil)
        }

        viewModel.showNextMonth()
        await viewModel.loadVisibleMonths()
        #expect(service.requestedMonths.count == 4)
        #expect(Set(service.requestedMonths).count == 4)
    }

    @Test func canRetryAfterFailure() async {
        let service = SpyService(calendar: calendar)
        service.error = StubError()
        let viewModel = makeViewModel(service)
        await viewModel.loadVisibleMonths()
        #expect(viewModel.didFailToLoadVisibleMonth)
        #expect(!viewModel.isLoadingVisibleMonth)

        service.error = nil
        await viewModel.loadVisibleMonths()
        #expect(!viewModel.didFailToLoadVisibleMonth)
        #expect(viewModel.day(at: 0, inMonth: viewModel.visibleMonthIndex) != nil)
    }

    @Test func cancellationIsNotAFailure() async {
        let viewModel = makeViewModel(SlowService())
        let task = Task { await viewModel.loadVisibleMonths() }
        await Task.yield()
        task.cancel()
        await task.value
        #expect(!viewModel.didFailToLoadVisibleMonth)
        #expect(viewModel.isLoadingVisibleMonth)
    }
}

// MARK: - API client

/// Answers requests in-process, with the status code given in the URL's host, e.g. `status-404.test`.
private final class StubURLProtocol: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        let url = request.url!
        let status = Int(url.host()!.filter(\.isNumber))!
        let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        // Echoes the URL so that tests can check it.
        client?.urlProtocol(self, didLoad: try! JSONEncoder().encode(["url": url.absoluteString]))
        client?.urlProtocolDidFinishLoading(self)
    }
}

struct URLSessionAPIClientTests {
    private func makeClient(status: Int) -> URLSessionAPIClient {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return URLSessionAPIClient(
            baseURL: URL(string: "https://status-\(status).test/v1")!,
            session: URLSession(configuration: configuration)
        )
    }

    @Test func buildsURLAndDecodesResponse() async throws {
        let endpoint = Endpoint(path: "calendar/days", queryItems: [URLQueryItem(name: "month", value: "2026-12-01")])
        let response: [String: String] = try await makeClient(status: 200).get(endpoint)
        #expect(response["url"] == "https://status-200.test/v1/calendar/days?month=2026-12-01")
    }

    @Test(arguments: [404, 500])
    func throwsOnErrorStatus(status: Int) async {
        await #expect(throws: APIError.unexpectedStatus(status)) {
            let _: [String: String] = try await makeClient(status: status).get(Endpoint(path: "calendar/days"))
        }
    }
}
