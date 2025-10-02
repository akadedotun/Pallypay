//
//  ChatsView.swift
//  Pallypay
//
//  Created by Ayodimeji Adedotun on 13/09/2025.
//

import SwiftUI

struct ChatsView: View {
    @State private var selectedTab = 1 // Chats tab is selected by default
    @State private var showingIndividualChat = false
    @State private var selectedContactName = ""
    @State private var selectedContactImage = ""
    @State private var hasReadPaulMessages = false
    @State private var paulMessageText = "Hey man, I just got back"
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                if selectedTab == 0 {
                    // Home View
                    HomeView()
                } else if selectedTab == 1 {
                    // Main Content - Chats
                    ScrollView {
                        VStack(spacing: 0) {
                            // Top Header
                            topHeader
                            
                            // Fleet Section
                            fleetSection
                            
                            // Chats Section
                            chatsSection
                        }
                    }
                    .background(Color.white)
                } else {
                    // Recycle View - Placeholder
                    Text("Recycle")
                        .font(.title)
                        .foregroundColor(Color.accentColor)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.white)
                }
                
                // Bottom Tab Navigation - Only show when not on Home tab
                if selectedTab != 0 {
                    bottomTabNavigation
                }
            }
        }
        .ignoresSafeArea(.container, edges: .bottom)
        .sheet(isPresented: $showingIndividualChat) {
            IndividualChatView(contactName: selectedContactName, contactImage: selectedContactImage)
        }
        .onChange(of: showingIndividualChat) { isPresented in
            if !isPresented && selectedContactName == "Paul Salome" {
                // User returned from Paul's chat
                hasReadPaulMessages = true
                paulMessageText = "£50 sent"
            }
        }
    }
    
    // MARK: - Top Header
    private var topHeader: some View {
        VStack(spacing: 0) {
            // Safe area spacer
            Spacer()
                .frame(height: 8)
            
            HStack {
                // App Logo
                Image("logo dark2")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(height: 30)
                
                Spacer()
                
                // Navigation Icons
                HStack(spacing: 16) {
                    Image(systemName: "wallet.pass")
                        .font(.title2)
                        .foregroundColor(Color.accentColor)
                    
                    Image(systemName: "gearshape")
                        .font(.title2)
                        .foregroundColor(Color.accentColor)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .background(Color.white)
    }
    
    // MARK: - Fleet Section
    private var fleetSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Fleets")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(Color.accentColor)
                
                Spacer()
                
               
            }
            .padding(.horizontal, 20)
            
            // Fleet Avatars
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    fleetAvatar(name: "Jane", imageName: "image1")
                    fleetAvatar(name: "Ashley", imageName: "image2")
                    fleetAvatar(name: "Paul", imageName: "image3")
                    fleetAvatar(name: "Jay", imageName: "image4")
                    fleetAvatar(name: "Kenny", imageName: "image1")
                    fleetAvatar(name: "Bo", imageName: "image2")
                }
                .padding(.horizontal, 20)
            }
        }
        .padding(.bottom, 24)
    }
    
    // MARK: - Chats Section
    private var chatsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Chats")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(Color.accentColor)
                
                Spacer()
                
                Image(systemName: "magnifyingglass")
                    .font(.title3)
                    .foregroundColor(Color.accentColor)
            }
            .padding(.horizontal, 20)
            
            // Chat List
            VStack(spacing: 0) {
                Button(action: {
                    selectedContactName = "Paul Salome"
                    selectedContactImage = "image3"
                    showingIndividualChat = true
                }) {
                    chatRow(
                        name: "Paul Salome", 
                        message: paulMessageText, 
                        unreadCount: hasReadPaulMessages ? nil : 2, 
                        imageName: "image3"
                    )
                }
                .buttonStyle(PlainButtonStyle())
                chatRow(name: "Kenny Kay", message: "Sup guy, yo around?", unreadCount: nil, imageName: "image1")
                chatRow(name: "Ashley", message: "Check your pallypay wallet", unreadCount: nil, imageName: "image2")
                chatRow(name: "Ellie", message: "Check your pallypay wallet", unreadCount: 1, imageName: "image4")
                chatRow(name: "Ana", message: "Check your pallypay wallet", unreadCount: 1, imageName: "image1")
                chatRow(name: "jane", message: "Check your pallypay wallet", unreadCount: 1, imageName: "image1")
                chatRow(name: "Adeife", message: "Check your pallypay wallet", unreadCount: 1, imageName: "image2")
            }
        }
    }
    
    // MARK: - Chat Row
    private func chatRow(name: String, message: String, unreadCount: Int?, imageName: String) -> some View {
        HStack(spacing: 12) {
            // Avatar
            Image(imageName)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 50, height: 50)
                .clipShape(Circle())
            
            // Message Info
            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.accentColor)
                
                Text(message)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .lineLimit(1)
            }
            
            Spacer()
            
            // Status Indicator
            if let unreadCount = unreadCount {
                ZStack {
                    Circle()
                        .fill(Color.accentColor)
                        .frame(width: 20, height: 20)
                    
                    Text("\(unreadCount)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
            } else {
                Image(systemName: "checkmark")
                    .font(.caption)
                    .foregroundColor(Color.accentColor)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Color.white)
    }
    
    // MARK: - Fleet Avatar
    private func fleetAvatar(name: String, imageName: String) -> some View {
        VStack(spacing: 4) {
            Image(imageName)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 50, height: 50)
                .clipShape(Circle())
            
            Text(name)
                .font(.caption)
                .foregroundColor(.black)
        }
    }
    
    // MARK: - Bottom Tab Navigation
    private var bottomTabNavigation: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                // Chats Tab
                tabButton(
                    icon: "message",
                    title: "Chats",
                    isSelected: selectedTab == 1,
                    hasNotification: true
                ) {
                    selectedTab = 1
                }
                
                Spacer()
                
                // Home Tab
                tabButton(
                    icon: "house",
                    title: "Home",
                    isSelected: selectedTab == 0,
                    hasNotification: false
                ) {
                    selectedTab = 0
                }
                
                Spacer()
                
                // Recycle Tab
                tabButton(
                    icon: "arrow.clockwise",
                    title: "Recycle",
                    isSelected: selectedTab == 2,
                    hasNotification: false
                ) {
                    selectedTab = 2
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(Color.accentColor)
            .cornerRadius(16)
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
            
            // Safe area spacer
            Spacer()
                .frame(height: 8)
        }
        .background(Color.white)
    }
    
    private func tabButton(icon: String, title: String, isSelected: Bool, hasNotification: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack {
                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundColor(isSelected ? .white : .white.opacity(0.7))
                    
                    if hasNotification && isSelected {
                        Circle()
                            .fill(.white)
                            .frame(width: 6, height: 6)
                            .offset(x: 12, y: -12)
                    }
                }
                
                Text(title)
                    .font(.caption)
                    .fontWeight(isSelected ? .semibold : .regular)
                    .foregroundColor(isSelected ? .white : .white.opacity(0.7))
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Preview
#Preview {
    ChatsView()
}
