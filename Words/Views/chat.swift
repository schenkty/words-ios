//
//  chat.swift
//  Words
//
//  Created by Ty Schenk on 9/5/25.
//  Copyright © 2025 Ty Schenk. All rights reserved.
//

import SwiftUI
import Foundation

// MARK: - Models
struct Author: Identifiable, Hashable, Codable {
    let id: UUID
    var username: String
    var displayName: String
    var bio: String
    var avatarURL: URL?
}

struct Post: Identifiable, Hashable, Codable {
    let id: UUID
    let authorID: UUID
    var title: String
    var body: String
    var createdAt: Date
    var wordCount: Int { body.split{ $0 == " " || $0 == "\n" }.count }
}

// MARK: - Data Store (Observable)
@MainActor
final class WordsStore: ObservableObject {
    @Published private(set) var authors: [UUID: Author] = [:]
    @Published private(set) var posts: [Post] = []
    @Published var following: Set<UUID> = [] // authorIDs the current user follows
    
    // Simulate a current user
    @Published var currentUser: Author
    
    init() {
        // Seed mock data
        let me = Author(id: UUID(), username: "tschonk", displayName: "Ty Schenk", bio: "Builder of little worlds in text.", avatarURL: nil)
        let a1 = Author(id: UUID(), username: "river", displayName: "River", bio: "Writes about systems.", avatarURL: nil)
        let a2 = Author(id: UUID(), username: "moss", displayName: "Moss", bio: "Short thoughts, long walks.", avatarURL: nil)
        self.currentUser = me
        [me, a1, a2].forEach { authors[$0.id] = $0 }
        self.following = [a1.id]
        self.posts = [
            Post(id: UUID(), authorID: me.id, title: "World of Ultimate Transparency", body: sample1, createdAt: .now.addingTimeInterval(-3600*18)),
            Post(id: UUID(), authorID: a1.id, title: "Welcome to Words", body: sample2, createdAt: .now.addingTimeInterval(-3600*30)),
            Post(id: UUID(), authorID: me.id, title: "Terms of Service", body: sample3, createdAt: .now.addingTimeInterval(-3600*40)),
            Post(id: UUID(), authorID: a2.id, title: "Notes on Simplicity", body: "Simplicity is a feature. Remove until it sings.", createdAt: .now.addingTimeInterval(-3600*60))
        ]
    }
    
    func author(for id: UUID) -> Author? { authors[id] }
    
    func feedPosts() -> [Post] {
        posts.sorted { $0.createdAt > $1.createdAt }
    }
    
    func followingPosts() -> [Post] {
        posts.filter { following.contains($0.authorID) }.sorted { $0.createdAt > $1.createdAt }
    }
    
    func posts(for authorID: UUID) -> [Post] {
        posts.filter { $0.authorID == authorID }.sorted { $0.createdAt > $1.createdAt }
    }
    
    func toggleFollow(_ authorID: UUID) {
        if authorID == currentUser.id { return }
        if following.contains(authorID) { following.remove(authorID) } else { following.insert(authorID) }
    }
    
    func addMockPage() async { // simulate pagination/network
        try? await Task.sleep(nanoseconds: 800_000_000)
        let new = Post(id: UUID(), authorID: authors.keys.randomElement()!, title: "More words", body: "Another page of the feed.", createdAt: .now)
        posts.append(new)
    }
}

// MARK: - App
@main
struct WordsApp: App {
    @StateObject var store = WordsStore()
    
    var body: some Scene {
        WindowGroup {
            RootTabs()
                .environmentObject(store)
        }
    }
}

// MARK: - Following
struct FollowingView: View {
    @EnvironmentObject var store: WordsStore
    @State var posts: [Post]
    
    var body: some View {
        NavigationStack {
            if posts.isEmpty {
                ContentUnavailableView("No posts yet", systemImage: "person.2.slash", description: Text("Follow people to see their posts here."))
            } else {
                List(posts) { post in
                    NavigationLink(value: post) { PostRow(post: post) }
                }
            }
//            .navigationTitle("Following")
//            .navigationDestination(for: Post.self) { PostDetail(post: $0) }
        }
        .onChange(of: store.posts) { _, _ in posts = store.followingPosts() }
        .onChange(of: store.following) { _, _ in posts = store.followingPosts() }
    }
}

// MARK: - Post Cell & Detail
struct PostRow: View {
    @EnvironmentObject var store: WordsStore
    let post: Post
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(store.author(for: post.authorID)?.displayName ?? "Unknown").bold()
                    Text("· \(post.createdAt, style: .relative)" ).foregroundStyle(.secondary)
                }
                Text(post.title).font(.headline)
                Text(post.body.prefix(140) + (post.body.count > 140 ? "…" : ""))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(3)
            }
        }
        .padding(.vertical, 6)
    }
}

struct PostDetail: View {
    @EnvironmentObject var store: WordsStore
    let post: Post
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    VStack(alignment: .leading) {
                        Text(store.author(for: post.authorID)?.displayName ?? "Unknown").bold()
                        Text("@\(store.author(for: post.authorID)?.username ?? "user") · \(post.createdAt.formatted(date: .abbreviated, time: .shortened))")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                Text(post.title).font(.title2).bold().padding(.top, 4)
                Text(post.body).font(.body)
                
                Divider().padding(.vertical, 8)
                HStack {
                    Label("\(post.wordCount) words", systemImage: "character.textbox")
                    Spacer()
                    Button(action: {}) { Label("Share", systemImage: "square.and.arrow.up") }
                }
                .font(.footnote)
                .foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationTitle("Post")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Samples
let sample1 = """
Lately, I’ve been captivated by a thought that’s hard to shake: what if we’re living in a simulation? It’s a question that feels crazy at first, but the more you think about it, the more it reshapes your sense of meaning.
"""

let sample2 = """
In a world where the digital noise often drowns out the meaningful, Words is an experiment—a return to simplicity.
"""

let sample3 = """
Welcome to words.forum! By accessing or using our platform, you agree to comply with and be bound by the following Terms of Service.
"""
