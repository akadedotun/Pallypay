//
//  HomeView.swift
//  Pallypay
//
//  Created by Ayodimeji Adedotun on 13/09/2025.
//

import SwiftUI

struct HomeView: View {
    @State private var showingChatModal = false
    @State private var walletBalance = "£xxxx.xx"
    @State private var showBalance = false
    @State private var showPaulTransaction = false
    
    var body: some View {
        ZStack {
            // Background
            Color.accentColor
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Top Section - Logo and Navigation
                topSection
                
                Spacer()
                    .frame(height: 40)
                
                // Wallet Balance Section
                walletBalanceSection
                
                Spacer()
                    .frame(height: 40)
                
                // Action Buttons
                actionButtonsSection
                
                Spacer()
                    .frame(height: 20)
                
                // Transaction Section
                if showPaulTransaction {
                    paulTransactionSection
                } else {
                    noTransactionsSection
                }
                
                Spacer()
            }
            
            // Draggable Modal Sheet - Overlay at bottom
            draggableModalSheet
        }
        .sheet(isPresented: $showingChatModal) {
            ChatsView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
    }
    
    // MARK: - Top Section
    private var topSection: some View {
        HStack {
            // App Logo
            Image("logo")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: 30)
            
            Spacer()
            
            // Navigation Icons
            HStack(spacing: 16) {
                Image(systemName: "wallet.pass")
                    .font(.title2)
                    .foregroundColor(.white)
                
                Image(systemName: "gearshape")
                    .font(.title2)
                    .foregroundColor(.white)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }
    
    // MARK: - Wallet Balance Section
    private var walletBalanceSection: some View {
        VStack(spacing: 16) {
            Text("Wallet balance")
                .font(.caption)
                .foregroundColor(.white.opacity(0.8))
            
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    showBalance.toggle()
                }
            }) {
                Text(showBalance ? walletBalance : "£xxxx.xx")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.white.opacity(0.1))
                    )
            }
        }
    }
    
    // MARK: - Action Buttons Section
    private var actionButtonsSection: some View {
        HStack(spacing: 20) {
            actionButton(title: "Pay", icon: "arrow.up.right", action: {
                sendPaymentToPaul()
            })
            actionButton(title: "Ask", icon: "arrow.down.left", action: {})
            actionButton(title: "Fund", icon: "arrow.down", action: {})
        }
        .padding(.horizontal, 20)
    }
    
    private func actionButton(title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.white)
                
                Text(title)
                    .font(.caption)
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.1))
            )
        }
    }
    
    // MARK: - Payment Functions
    private func sendPaymentToPaul() {
        // Simulate sending £50 to Paul
        withAnimation(.easeInOut(duration: 0.5)) {
            showPaulTransaction = true
        }
        
        // You could add additional logic here like:
        // - API call to send payment
        // - Update wallet balance
        // - Show confirmation alert
    }
    
    // MARK: - Paul Transaction Section
    private var paulTransactionSection: some View {
        HStack(spacing: 12) {
            // Transaction Icon
            Image(systemName: "arrow.up.right")
                .font(.title3)
                .foregroundColor(.white)
                .frame(width: 20, height: 20)
            
            // Amount
            Text("£50")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            // Name
            Text("Paul Salome")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.8))
            
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.1))
        )
        .padding(.horizontal, 20)
    }
    
    // MARK: - No Transactions Section
    private var noTransactionsSection: some View {
        Text("No transactions")
            .font(.subheadline)
            .foregroundColor(.white.opacity(0.6))
            .padding(.horizontal, 20)
    }
    
    // MARK: - Draggable Modal Sheet
    private var draggableModalSheet: some View {
        VStack {
            Spacer()
            
            VStack(spacing: 2) {
                // Drag indicator
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 36, height: 6)
                    .padding(.top, 8)
                
                // Fleet Section
                fleetSection
            }
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .cornerRadius(20)
            .onTapGesture {
                showingChatModal = true
            }
        }
        .ignoresSafeArea(.container, edges: .bottom)
    }
    
    // MARK: - Fleet Section
    private var fleetSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Fleets")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.black)
                
                Spacer()
                
                Image(systemName: "square.and.pencil")
                    .font(.title3)
                    .foregroundColor(.gray)
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            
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
        .padding(.bottom, 20)
        .ignoresSafeArea(.container, edges: .bottom)
    }
    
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
}



// MARK: - Preview
#Preview {
    HomeView()
}
