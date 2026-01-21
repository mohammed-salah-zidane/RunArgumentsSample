//
//  DataService.swift
//  RunArgumentSampleR
//
//  Created by Mohamed Salah on 21/01/2026.
//

import Foundation

struct User: Codable, Identifiable {
    let id: Int
    let name: String
    let email: String
}

struct Post: Codable, Identifiable {
    let id: Int
    let userId: Int
    let title: String
    let body: String
}

protocol DataServiceProtocol {
    func fetchUsers() async throws -> [User]
    func fetchPosts() async throws -> [Post]
}

final class NetworkDataService: DataServiceProtocol {

    private let session: URLSession
    private let baseURL: String

    init(session: URLSession = .shared, baseURL: String? = nil) {
        self.session = session
        self.baseURL = baseURL ?? AppConfiguration.shared.apiBaseURL
    }

    func fetchUsers() async throws -> [User] {
        guard let url = URL(string: "\(baseURL)/users") else {
            throw URLError(.badURL)
        }

        AppConfiguration.shared.log("Fetching users: \(url)")
        let (data, _) = try await session.data(from: url)
        return try JSONDecoder().decode([User].self, from: data)
    }

    func fetchPosts() async throws -> [Post] {
        guard let url = URL(string: "\(baseURL)/posts") else {
            throw URLError(.badURL)
        }

        AppConfiguration.shared.log("Fetching posts: \(url)")
        let (data, _) = try await session.data(from: url)
        return try JSONDecoder().decode([Post].self, from: data)
    }
}

final class MockDataService: DataServiceProtocol {

    func fetchUsers() async throws -> [User] {
        AppConfiguration.shared.log("Using mock user data")
        try? await Task.sleep(nanoseconds: 500_000_000)

        return [
            User(id: 1, name: "John Doe", email: "john@example.com"),
            User(id: 2, name: "Jane Smith", email: "jane@example.com"),
            User(id: 3, name: "Bob Johnson", email: "bob@example.com")
        ]
    }

    func fetchPosts() async throws -> [Post] {
        AppConfiguration.shared.log("Using mock post data")
        try? await Task.sleep(nanoseconds: 500_000_000)

        return [
            Post(id: 1, userId: 1, title: "First Post", body: "Sample content for testing"),
            Post(id: 2, userId: 1, title: "Second Post", body: "Another test post"),
            Post(id: 3, userId: 2, title: "Jane's Post", body: "More sample data")
        ]
    }
}

final class DataServiceFactory {

    static func makeDataService() -> DataServiceProtocol {
        if AppConfiguration.shared.useMockData {
            AppConfiguration.shared.log("Using mock data service")
            return MockDataService()
        } else {
            AppConfiguration.shared.log("Using network data service")
            return NetworkDataService()
        }
    }
}
