package socialnudge

import (
	"context"
	"encoding/json"
	"fmt"
	"log"
	"net/http"

	firebase "firebase.google.com/go"
	"firebase.google.com/go/messaging"
)

type TransferRequest struct {
	SenderID    string `json:"senderId"`
	RecipientID string `json:"recipientId"`
	Filename    string `json:"filename"`
}

var app *firebase.App
var fcmClient *messaging.Client

func init() {
	ctx := context.Background()
	var err error
	app, err = firebase.NewApp(ctx, nil)
	if err != nil {
		log.Fatalf("error initializing app: %v\n", err)
	}

	fcmClient, err = app.Messaging(ctx)
	if err != nil {
		log.Fatalf("error getting Messaging client: %v\n", err)
	}
}

// SocialNudge handles the transfer request, checks friendship, and sends an FCM.
func SocialNudge(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
		return
	}

	var req TransferRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		http.Error(w, err.Error(), http.StatusBadRequest)
		return
	}

	ctx := r.Context()
	client, err := app.Firestore(ctx)
	if err != nil {
		http.Error(w, "Failed to connect to Firestore", http.StatusInternalServerError)
		log.Printf("Firestore init error: %v", err)
		return
	}
	defer client.Close()

	// 1. Verify Friendship
	// Check if an accepted friendship exists between sender and recipient
	// Using a query to find a document with matching senderId and recipientId
	friendships := client.Collection("friendships").
		Where("senderId", "==", req.SenderID).
		Where("recipientId", "==", req.RecipientID).
		Where("status", "==", "accepted").
		Limit(1).
		Documents(ctx)

	_, err = friendships.Next()
	if err != nil {
		http.Error(w, "Friendship not verified or does not exist", http.StatusForbidden)
		log.Printf("Friendship check failed for %s -> %s: %v", req.SenderID, req.RecipientID, err)
		return
	}

	// 2. Get Recipient FCM Token
	userDoc, err := client.Collection("users").Doc(req.RecipientID).Get(ctx)
	if err != nil {
		http.Error(w, "User not found", http.StatusNotFound)
		return
	}

	fcmToken, ok := userDoc.Data()["fcmToken"].(string)
	if !ok || fcmToken == "" {
		http.Error(w, "Recipient has no FCM token", http.StatusBadRequest)
		return
	}

	// 3. Send FCM Message
	message := &messaging.Message{
		Token: fcmToken,
		Data: map[string]string{
			"type":     "transfer_request",
			"senderId": req.SenderID,
			"filename": req.Filename,
		},
		Notification: &messaging.Notification{
			Title: "Incoming File Request",
			Body:  fmt.Sprintf("%s wants to send you %s", req.SenderID, req.Filename),
		},
		Android: &messaging.AndroidConfig{
			Priority: "high", // Wake up device
		},
	}

	_, err = fcmClient.Send(ctx, message)
	if err != nil {
		http.Error(w, fmt.Sprintf("Failed to send FCM: %v", err), http.StatusInternalServerError)
		return
	}

	w.WriteHeader(http.StatusOK)
	fmt.Fprintf(w, "Social Nudge sent successfully")
}
