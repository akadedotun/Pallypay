//
//  IndividualChatView.swift
//  Pallypay
//
//  Created by Ayodimeji Adedotun on 13/09/2025.
//

import SwiftUI

// MARK: - Message Model
enum MessageType {
    case text(String)
    case paymentSticker
}

struct Message: Identifiable {
    let id = UUID()
    let type: MessageType
    let isFromContact: Bool
    let timestamp: Date
    
    var text: String {
        switch type {
        case .text(let messageText):
            return messageText
        case .paymentSticker:
            return ""
        }
    }
}

struct IndividualChatView: View {
    let contactName: String
    let contactImage: String
    @Environment(\.dismiss) private var dismiss
    @State private var messageText = ""
    @State private var showingDigitInput = false
    @State private var isTyping = false
    @FocusState private var isTextFieldFocused: Bool
    @State private var messages: [Message] = [
        Message(type: .text("Hey man"), isFromContact: true, timestamp: Date()),
        Message(type: .text("I just got back"), isFromContact: true, timestamp: Date())
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            // Top Navigation Bar
            topNavigationBar
            
            // Chat Messages Area
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(messages) { message in
                            switch message.type {
                            case .text(let text):
                                messageBubble(text: text, isFromContact: message.isFromContact)
                                    .id(message.id)
                            case .paymentSticker:
                                paymentStickerMessageBubble(isFromContact: message.isFromContact)
                                    .id(message.id)
                            }
                        }
                        
                        // Typing indicator
                        if isTyping {
                            typingBubble
                                .id("typing")
                        }
                        
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                }
                .onChange(of: messages.count) {
                    if let lastMessage = messages.last {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            proxy.scrollTo(lastMessage.id, anchor: .bottom)
                        }
                    }
                }
                .onChange(of: isTyping) {
                    if isTyping {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            proxy.scrollTo("typing", anchor: .bottom)
                        }
                    }
                }
                .onChange(of: isTextFieldFocused) {
                    if isTextFieldFocused {
                        // Scroll to bottom when keyboard appears
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                if let lastMessage = messages.last {
                                    proxy.scrollTo(lastMessage.id, anchor: .bottom)
                                } else if isTyping {
                                    proxy.scrollTo("typing", anchor: .bottom)
                                }
                            }
                        }
                    }
                }
            }
            .background(Color.white)
            
            // Message Input Area
            messageInputArea
        }
        .background(Color.white)
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .onTapGesture {
            // Dismiss keyboard when tapping outside text field
            isTextFieldFocused = false
        }
        .sheet(isPresented: $showingDigitInput) {
            DigitInputView(onPaymentConfirmed: {
                sendPaymentSticker()
            })
        }
    }
    
    // MARK: - Top Navigation Bar
    private var topNavigationBar: some View {
        VStack(spacing: 0) {
            // Safe area spacer
            Spacer()
                .frame(height: 8)
            
            HStack {
                // Back Button
                Button(action: {
                    dismiss()
                }) {
                    Image(systemName: "arrow.left")
                        .font(.title2)
                        .foregroundColor(Color.accentColor)
                }
                
                // Contact Info
                HStack(spacing: 12) {
                    // Profile Picture
                    Image(contactImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 40, height: 40)
                        .clipShape(Circle())
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(contactName)
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                        
                        Text("Seen recently")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                // Action Icons
                HStack(spacing: 16) {
                    Button(action: {
                        showingDigitInput = true
                    }) {
                        Image(systemName: "creditcard.circle.fill")
                            .font(.title2)
                            .foregroundColor(Color.accentColor)
                    }
                    
                    Button(action: {
                        // Handle ellipsis action
                    }) {
                        Image(systemName: "ellipsis.circle.fill")
                            .font(.title2)
                            .foregroundColor(Color.accentColor)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
        }
        .background(Color.white)
    }
    
    // MARK: - Message Bubble
    private func messageBubble(text: String, isFromContact: Bool) -> some View {
        HStack {
            if isFromContact {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(text)
                            .font(.body)
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color.accentColor)
                            .cornerRadius(20)
                        
                        Spacer()
                    }
                }
            } else {
                VStack(alignment: .trailing, spacing: 4) {
                    HStack {
                        Spacer()
                        
                        Text(text)
                            .font(.body)
                            .foregroundColor(.black)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(20)
                    }
                }
            }
        }
    }
    
    // MARK: - Message Input Area
    private var messageInputArea: some View {
        HStack(spacing: 12) {
            // Attachment Button
            Button(action: {}) {
                Image(systemName: "paperclip")
                    .font(.title2)
                    .foregroundColor(Color.accentColor)
            }
            
            // Text Input Field
            HStack {
                TextField("Wow, Let's type something!", text: $messageText)
                    .font(.body)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .focused($isTextFieldFocused)
                    .onSubmit {
                        sendMessage()
                    }
            }
            .background(Color.gray.opacity(0.1))
            .cornerRadius(20)
            
            // Send Button
            Button(action: {
                sendMessage()
            }) {
                Image(systemName: "paperplane.fill")
                    .font(.title2)
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .background(messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.gray : Color.accentColor)
                    .clipShape(Circle())
            }
            .disabled(messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color.white)
    }
    
    // MARK: - Typing Bubble
    private var typingBubble: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    HStack(spacing: 4) {
                        ForEach(0..<3) { index in
                            Circle()
                                .fill(Color.white)
                                .frame(width: 6, height: 6)
                                .scaleEffect(isTyping ? 1.0 : 0.5)
                                .animation(
                                    .easeInOut(duration: 0.6)
                                    .repeatForever()
                                    .delay(Double(index) * 0.2),
                                    value: isTyping
                                )
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.accentColor)
                    .cornerRadius(20)
                    .opacity(isTyping ? 1.0 : 0.0)
                    .scaleEffect(isTyping ? 1.0 : 0.8)
                    .animation(.easeInOut(duration: 0.3), value: isTyping)
                    
                    Spacer()
                }
            }
        }
    }
    
    // MARK: - Payment Sticker Message Bubble
    private func paymentStickerMessageBubble(isFromContact: Bool) -> some View {
        HStack {
            if isFromContact {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Image("payment sticker")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 100, height: 100)
                        
                        Spacer()
                    }
                }
            } else {
                VStack(alignment: .trailing, spacing: 4) {
                    HStack {
                        Spacer()
                        
                        Image("payment sticker")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 100, height: 100)
                    }
                }
            }
        }
    }
    
    // MARK: - Send Message Function
    private func sendMessage() {
        guard !messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        let messageText = self.messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        let newMessage = Message(
            type: .text(messageText),
            isFromContact: false,
            timestamp: Date()
        )
        
        messages.append(newMessage)
        self.messageText = ""
        isTextFieldFocused = false
        
        // Wait 1 second before showing typing indicator
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            withAnimation(.easeInOut(duration: 0.3)) {
                isTyping = true
            }
        }
        
        // Simulate Paul's response after 3 seconds total (1s delay + 2s typing)
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            withAnimation(.easeInOut(duration: 0.3)) {
                isTyping = false
            }
            
            // Add Paul's response after typing animation disappears
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                let paulResponse = Message(
                    type: .text("send my £50"),
                    isFromContact: true,
                    timestamp: Date()
                )
                
                messages.append(paulResponse)
            }
        }
    }
    
    // MARK: - Send Payment Sticker Function
    func sendPaymentSticker() {
        let paymentStickerMessage = Message(
            type: .paymentSticker,
            isFromContact: false,
            timestamp: Date()
        )
        
        messages.append(paymentStickerMessage)
    }
}

// MARK: - Digit Input View
struct DigitInputView: View {
    @Environment(\.dismiss) private var dismiss
    let onPaymentConfirmed: () -> Void
    @State private var enteredAmount = ""
    @State private var showingPayConfirmation = false
    @State private var showingAskConfirmation = false
    @State private var isAnimatingAmount = false
    @State private var buttonScale: [String: CGFloat] = [:]
    @State private var isButtonPressed: [String: Bool] = [:]
    
    var body: some View {
        VStack(spacing: 0) {
            // Top area for amount display
            VStack {
                Spacer()
                
                // Amount display
                Text(enteredAmount.isEmpty ? "Enter amount" : "£\(enteredAmount)")
                    .font(.system(size: enteredAmount.isEmpty ? 24 : 40))
                    .fontWeight(enteredAmount.isEmpty ? .medium : .bold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .scaleEffect(isAnimatingAmount ? 1.1 : 1.0)
                    .animation(.easeInOut(duration: 0.1), value: isAnimatingAmount)
                
                Spacer()
            }
            .frame(maxHeight: .infinity)
            
            // Numeric keypad
            VStack(spacing: 20) {
                // Row 1: 1, 2, 3
                HStack(spacing: 20) {
                    keypadButton("1")
                    keypadButton("2")
                    keypadButton("3")
                }
                
                // Row 2: 4, 5, 6
                HStack(spacing: 20) {
                    keypadButton("4")
                    keypadButton("5")
                    keypadButton("6")
                }
                
                // Row 3: 7, 8, 9
                HStack(spacing: 20) {
                    keypadButton("7")
                    keypadButton("8")
                    keypadButton("9")
                }
                
                // Row 4: 0, 9, backspace
                HStack(spacing: 20) {
                    keypadButton("0")
                    keypadButton("9")
                    backspaceButton
                }
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
            
            // Action buttons
            HStack(spacing: 80) {
                // Pay button
                Button(action: {
                    showingPayConfirmation = true
                }) {
                    Text("Pay")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.accentColor.opacity(1.0))
                        .cornerRadius(25)
                }
                
                // Ask button
                Button(action: {
                    showingAskConfirmation = true
                }) {
                    Text("Ask")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.accentColor.opacity(1.0))
                        .cornerRadius(25)
                }
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
        .background(Color.accentColor)
        .ignoresSafeArea()
        .alert("Pay Confirmation", isPresented: $showingPayConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Confirm Pay") {
                // Handle pay action
                onPaymentConfirmed()
                dismiss()
            }
        } message: {
            Text("Pay £\(enteredAmount.isEmpty ? "0" : enteredAmount) to this contact?")
        }
        .alert("Ask Confirmation", isPresented: $showingAskConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Confirm Ask") {
                // Handle ask action
                dismiss()
            }
        } message: {
            Text("Ask for £\(enteredAmount.isEmpty ? "0" : enteredAmount) from this contact?")
        }
    }
    
    // MARK: - Keypad Button
    private func keypadButton(_ digit: String) -> some View {
        Button(action: {
            // Add digit with animation
            withAnimation(.easeInOut(duration: 0.1)) {
                enteredAmount += digit
                isAnimatingAmount = true
            }
            
            // Reset animation
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeInOut(duration: 0.1)) {
                    isAnimatingAmount = false
                }
            }
        }) {
            Text(digit)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(width: 100, height: 80)
                .background(Color.accentColor.opacity(0.8))
                .clipShape(Circle())
                .scaleEffect(buttonScale[digit] ?? 1.0)
                .animation(.easeInOut(duration: 0.1), value: buttonScale[digit])
        }
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            withAnimation(.easeInOut(duration: 0.1)) {
                buttonScale[digit] = pressing ? 0.9 : 1.0
                isButtonPressed[digit] = pressing
            }
        }, perform: {})
    }
    
    // MARK: - Backspace Button
    private var backspaceButton: some View {
        Button(action: {
            if !enteredAmount.isEmpty {
                // Remove digit with animation
                withAnimation(.easeInOut(duration: 0.1)) {
                    enteredAmount.removeLast()
                    isAnimatingAmount = true
                }
                
                // Reset animation
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isAnimatingAmount = false
                    }
                }
            }
        }) {
            Image(systemName: "arrow.left")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(width: 100, height: 80)
                .background(Color.accentColor.opacity(0.8))
                .clipShape(Circle())
                .scaleEffect(buttonScale["backspace"] ?? 1.0)
                .animation(.easeInOut(duration: 0.1), value: buttonScale["backspace"])
        }
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            withAnimation(.easeInOut(duration: 0.1)) {
                buttonScale["backspace"] = pressing ? 0.9 : 1.0
                isButtonPressed["backspace"] = pressing
            }
        }, perform: {})
    }
}

// MARK: - Preview
#Preview {
    IndividualChatView(contactName: "Paul Salome", contactImage: "image3")
}