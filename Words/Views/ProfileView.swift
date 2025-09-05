//
//  ProfileView.swift
//  Words
//
//  Created by Ty Schenk on 9/5/25.
//  Copyright © 2025 Ty Schenk. All rights reserved.
//

import SwiftUI

// MARK: - Profile
struct ProfileView: View {
    @EnvironmentObject var store: WordsStore
    let author: Author
    
    var body: some View {
        NavigationStack {
            List {
                header
                Section("Posts") {
                    ForEach(store.posts(for: author.id)) { post in
                        NavigationLink(value: post) { PostRow(post: post) }
                    }
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { EditButton() }
            .navigationDestination(for: Post.self) { PostDetail(post: $0) }
        }
    }
    
    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(author.displayName).font(.title3).bold()
                    Text("@\(author.username)").foregroundStyle(.secondary)
                }
                Spacer()
                Menu {
                    Button("Edit Profile", systemImage: "pencil") {}
                } label: { Image(systemName: "ellipsis").imageScale(.large) }
            }
            if !author.bio.isEmpty { Text(author.bio) }
            HStack(spacing: 16) {
                Text("\(store.posts(for: author.id).count) posts").font(.footnote).foregroundStyle(.secondary)
                Text("\(store.following.count) following").font(.footnote).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    ProfileView()
}
