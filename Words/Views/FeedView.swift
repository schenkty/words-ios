//
//  FeedView.swift
//  Words
//
//  Created by Ty Schenk on 9/5/25.
//  Copyright © 2025 Ty Schenk. All rights reserved.
//

import SwiftUI
import Foundation

// MARK: - Feed
struct FeedView: View {
    @EnvironmentObject var store: WordsStore
    @State var posts: [Post]
    @State private var isLoading = false
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(posts) { post in
                    NavigationLink(value: post) {
                        PostRow(post: post)
                    }
                }
                if isLoading { ProgressView().frame(maxWidth: .infinity) }
                else { loadMoreCell }
            }
            .navigationTitle("Words")
            .navigationDestination(for: Post.self) { PostDetail(post: $0) }
            .refreshable { await reload() }
        }
        .onChange(of: store.posts) { _, _ in posts = store.feedPosts() }
    }
    
    private var loadMoreCell: some View {
        HStack { Spacer(); Text("Load more").onTapGesture { Task { await loadMore() } }; Spacer() }
    }
    
    private func reload() async {
        posts = store.feedPosts()
    }
    private func loadMore() async {
        isLoading = true
        await store.addMockPage()
        posts = store.feedPosts()
        isLoading = false
    }
}
