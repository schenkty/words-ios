//
//  RootTabs.swift
//  Words
//
//  Created by Ty Schenk on 9/5/25.
//  Copyright © 2025 Ty Schenk. All rights reserved.
//

import SwiftUI

struct RootTabs: View {
    @EnvironmentObject var store: WordsStore
    
    var body: some View {
        TabView {
            FeedView(posts: store.feedPosts())
                .tabItem { Text("Feed") }
            FollowingView(posts: store.followingPosts())
                .tabItem { Text("Following") }
            ProfileView(author: store.currentUser)
                .tabItem { Text("Profile") }
        }
    }
}

#Preview {
    RootTabs()
}
